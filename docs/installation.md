---
layout: page
title: Reif installation
---
# Reif installation
This page describes the process of compilation and installation of Reif.
The installation includes AutoProof, AutoFix and all the other projects
of the Reif project.

Command examples are mainly written in `sh` style. Be aware if you are on Windows.

## Installing dependencies

There are several tools needed to compile and run Reif.

### The usual build essentials
Installation instructions depend on commonly used tools:
* `git`

### EiffelStudio
To compile Reif you need *EiffelStudio 24.05*. Download the release
from the [releases page](https://account.eiffel.com/downloads) and follow
the [EiffelStudio installation instructions](https://www.eiffel.org/doc/eiffelstudio/Software_Installation_for_EiffelStudio).

Take note of the `ISE_EIFFEL` environment variable. Next steps of
the installation use this variable.

### Boogie and Z3

Install the [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) and
install Boogie 3.5.8 as a local tool in EiffelStudio's tool directory:

```bash
dotnet tool install Boogie --version 3.5.8 --tool-path "$ISE_EIFFEL/studio/tools/boogie"
"$ISE_EIFFEL/studio/tools/boogie/boogie" /version
```

On Windows, use the equivalent path and run `boogie.exe`. If that directory
contains a manually installed Boogie, move the old installation aside before
installing the tool. If it already contains a .NET tool installation, use
`dotnet tool update` with the same version and path.

Install [Z3 4.11.2](https://github.com/Z3Prover/z3/releases/tag/z3-4.11.2) and
make sure `z3 -version` reports that version on your `PATH`. This is the
[version used by Boogie 3.5.8's upstream CI](https://github.com/boogie-org/boogie/blob/v3.5.8/.github/workflows/test.yml).
Keep the verifier and AutoProof support files from the same Reif checkout.
The bundled theory and generated Boogie use the same Eiffel type predicates.

## Compiling Reif
After installing the dependencies you are ready to compile Reif.

### Getting the Reif source code
The full source code of Reif is available in
[the Reif repository](https://github.com/CI-CSE/reif).

Note that the default branch name is `research`,
not `master` (which is the normal EiffelStudio code).

To download the code using git:
```bash
git clone git@github.com:CI-CSE/reif.git
```

### Setting environment variables
Several tools in Reif depend on the `$AP` environment variable. It must
be set to the `research/extension/autoproof` folder in the Reif source code.

```bash
# Run from the Reif checkout.
export EIFFEL_SRC="$PWD/Src"
export ISE_LIBRARY="$EIFFEL_SRC"
export GOBO="$EIFFEL_SRC/contrib/library/gobo"
export AP="$PWD/research/extension/autoproof"
```

### Installation of AutoProof support files
Make a symbolic link from `$ISE_EIFFEL/studio/tools/autoproof` to the `$AP` folder.
```bash
ln -s "$AP" "$ISE_EIFFEL/studio/tools/autoproof"
```

Symbolic link makes it easier to update files when working with different
versions of the Reif source code. If you do not plan to switch versions
using git, you can simply copy the `$AP` folder
with a new path `$ISE_EIFFEL/studio/tools/autoproof`.

### Compiling platform-dependent libraries
Reif contains some libraries (inherited from EiffelStudio)
which must be compiled manually. The compilation scripts for Linux and
Windows are in the `research` folder.

* If you are on Linux, run `research/compile_c.sh`
* If you are on Windows, run `research/compile_c.bat`

### Compiling Reif
The main Reif project file is `research/extension/autoproof/autoproof.ecf`.
It contains two targets. Choose the target depending on your needs:
* `bench` is the main Reif version which includes the graphical interface.
* `batch` is the smaller version which includes only the command-line interface.

You can open the project file in EiffelStudio or simply compile it
using the command line version.

For example, we can compile the release (finalized) version with GUI:
```bash
ec -config "$AP/autoproof.ecf" -target bench -finalize -c_compile -batch
```

### Running Reif
Run the compiled executable which was produced in the previous step.

To quickly test autoproof verification, you can try to verify an example class:
```bash
EIFGENs/bench/F_code/autoproof -config "$AP/library/base/base-scoop-safe.ecf" \
  -autoproof "$AP/library/base/base2/dispenser/v_linked_queue.e"
```

You should see the verification output.

### Running the AutoProof tests locally

On Linux, from the checkout with the dependencies and environment above, build
the batch target and run the test suite:

```bash
ec -config "$AP/autoproof.ecf" -target batch -freeze -c_compile -batch
bash research/test_autoproof.sh
```

If the batch target was built with `-project_path`, pass the same directory to
`test_autoproof.sh`. The runner stops on the first failed check and prints the
temporary directory where it saves logs. The full library proof can take
several hours.

### Keeping generated projects separate

EiffelStudio stores each target's compiler state in `EIFGENs/<target>` under
the project path. Set `-project_path` to an existing directory dedicated to
the checkout or toolchain you are building with, and use that same path for
subsequent commands against the project. When reusing a path after changing
toolchains or switching worktrees, rebuild that target with `-clean`. The
fixture runner supports the same setup through `--project-path` and `--clean`.
