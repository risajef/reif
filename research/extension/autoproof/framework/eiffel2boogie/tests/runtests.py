#!/usr/bin/env python3

import argparse
import difflib
import os
from pathlib import Path
import re
import signal
import subprocess


def execute(command, output_path, timeout):
    print("EXECUTE", *command, flush=True)
    with output_path.open("w") as output:
        with subprocess.Popen(
            command, stdin=subprocess.DEVNULL, stdout=output,
            stderr=subprocess.STDOUT, start_new_session=os.name != "nt",
        ) as process:
            try:
                return process.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                if os.name == "nt":
                    subprocess.run(
                        ["taskkill", "/f", "/t", "/pid", str(process.pid)],
                        stdout=output, stderr=subprocess.STDOUT, check=False,
                    )
                    process.kill()
                else:
                    try:
                        os.killpg(process.pid, signal.SIGKILL)
                    except ProcessLookupError:
                        pass
                return None


def discover(directory, inherited_args=()):
    for path in sorted(directory.glob("*args.txt")):
        inherited_args += tuple(path.read_text().split())
    if (directory / "output.txt").is_file():
        yield directory, inherited_args
    else:
        for child in sorted(directory.iterdir()):
            if child.is_dir() and not child.is_symlink() and child.name != "EIFGENs":
                yield from discover(child, inherited_args)


def remove_counterexamples(text):
    result = []
    error_re = re.compile(r"(Line: \d+. |Postcondition \w+ may be violated\. Disable)")
    eqs_re = re.compile("^(=+|-+)$") # full line of '=' or full line of '-'
    lines = text.split('\n')
    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        result.append(line)
        if i < len(lines) and error_re.match(line):
            while i < len(lines) and not eqs_re.match(lines[i]):
                i += 1

    return '\n'.join(result)


def order_diagnostics(text):
    # Solver failure order can vary within a routine. Keep routine order and every diagnostic.
    separator = "\n--------------------------------------\n"
    diagnostic = r"(?:Line: \d+\. |Postcondition \w+ may be violated\. Disable)[^\n]*"
    group = rf"^{diagnostic}(?:{separator}{diagnostic})+"
    return re.sub(group, lambda match: separator.join(sorted(match[0].split(separator))),
                  text, flags=re.MULTILINE)


def run_test(directory, options, compiler, args):
    classes = [src.stem.upper() for src in sorted(directory.glob("*.e"))]
    if not classes:
        raise ValueError("fixture contains no Eiffel classes")
    output_path = Path("autoproof_output.txt")
    status = execute(
        compiler + ["-boogie", "-noprinttime", *options, *classes],
        output_path, args.test_timeout,
    )
    full_output = output_path.read_text(errors="replace")
    _, marker, proof_output = full_output.partition("System Recompiled.\n")
    if status is None or status != 0 or not marker:
        detail = "timed out" if status is None else f"exit {status}, compiled marker present={bool(marker)}"
        print(f"{directory.name}: {detail}\n{full_output}")
        return "timeout" if status is None else "error"
    if re.search(r"^(?:Boogie:|Inconclusive result)", proof_output, re.MULTILINE):
        print(f"{directory.name}: solver did not complete verification\n{full_output}")
        return "error"
    proof_output = order_diagnostics(remove_counterexamples(proof_output.strip()))
    expected_path = directory / "output.txt"
    if args.store:
        expected_path.write_text(proof_output)
    expected = order_diagnostics(expected_path.read_text().strip())
    if proof_output == expected:
        print(f"{directory.name}: successful")
        return "passed"
    print(f"{directory.name}: output mismatch\n{full_output}")
    for line in difflib.unified_diff(expected.splitlines(), proof_output.splitlines(),
                                     fromfile=str(expected_path), tofile=str(output_path), lineterm=""):
        print(line)
    return "failed"


def main():
    test_root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description="Compare AutoProof fixture output")
    parser.add_argument("--clean", "-c", action="store_true")
    parser.add_argument("--store", "-s", action="store_true")
    parser.add_argument("--finalized", "-f", action="store_true")
    parser.add_argument("--dir", "-d", type=Path, default=test_root)
    parser.add_argument("--ec", type=Path, help="Path to the ec executable to use")
    parser.add_argument("--ecf", type=Path, default=test_root / "tests.ecf")
    parser.add_argument("--project-path", type=Path, default=Path.cwd())
    parser.add_argument("--test-timeout", default=30, type=int)
    parser.add_argument("tests", nargs=argparse.REMAINDER)
    args = parser.parse_args()

    try:
        executable = args.ec
        if executable is None:
            mode = "F_code" if args.finalized else "W_code"
            name = "ec.exe" if os.name == "nt" else "ec"
            executable = Path(os.environ["EIFFEL_SRC"]) / "Eiffel" / "Ace" / "EIFGENs" / "bench" / mode / name
        if not args.ecf.is_file():
            raise ValueError(f"ECF file does not exist: {args.ecf}")
        fixtures = list(discover(args.dir.resolve()))
        if args.tests:
            selected = []
            for name in args.tests:
                matches = [fixture for fixture in fixtures if fixture[0].name == name]
                if len(matches) != 1:
                    raise ValueError(f"expected exactly one fixture named {name!r}, found {len(matches)}")
                selected.extend(matches)
            fixtures = selected
        if not fixtures:
            raise ValueError(f"no fixtures found in {args.dir}")

        compiler = [str(executable.resolve()), "-config", str(args.ecf.resolve()),
                    "-target", "tests", "-project_path", str(args.project_path.resolve())]
        if args.clean:
            log_path = Path("log.txt")
            status = execute(compiler + ["-clean", "-batch"], log_path, args.test_timeout)
            log = log_path.read_text(errors="replace")
            if status != 0 or "System Recompiled." not in log:
                raise ValueError(f"clean compilation failed (status {status})\n{log}")
    except (KeyError, OSError, ValueError) as error:
        print(error)
        return 3

    results = {category: [] for category in ("passed", "failed", "error", "timeout")}
    for directory, options in fixtures:
        try:
            category = run_test(directory, options, compiler, args)
        except (OSError, ValueError) as error:
            print(f"{directory.name}: {error}")
            category = "error"
        results[category].append(directory.name)
    for category, names in results.items():
        print(f"{category}: {len(names)}")
        print(", ".join(names))
    if results["error"] or results["timeout"]:
        return 3
    if results["failed"]:
        return 2 if results["passed"] else 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
