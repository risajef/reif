#!/usr/bin/env bash
set -euo pipefail

if (( $# > 1 )); then
    echo "Usage: bash research/test_autoproof.sh [batch-project-directory]" >&2
    exit 2
fi

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
batch_project=$(cd -- "${1:-$repo}" && pwd)
export AP="$repo/research/extension/autoproof"
export EIFFEL_SRC="$repo/Src" ISE_LIBRARY="$repo/Src"
export GOBO="$EIFFEL_SRC/contrib/library/gobo"
compiler="$batch_project/EIFGENs/batch/W_code/ecb"
boogie="${ISE_EIFFEL:?Set ISE_EIFFEL}/studio/tools/boogie/boogie"
tests="$AP/framework/eiffel2boogie/tests"

if [[ ! -x $compiler || ! -x $boogie ]]; then
    printf 'Build the batch target and install Boogie before running the tests.\nExpected executables:\n%s\n%s\n' "$compiler" "$boogie" >&2
    exit 2
fi
for tool in ec z3 python3 timeout; do
    if ! command -v "$tool" >/dev/null; then
        printf 'Required tool not found: %s\n' "$tool" >&2
        exit 2
    fi
done

logs=$(mktemp -d "${TMPDIR:-/tmp}/reif-autoproof-tests.XXXXXX")
printf 'Test output directory: %s\n' "$logs"
cd "$logs"

echo 'Running MML contracts'
mkdir -p runtime_mml
example="$tests/runtime_mml"
ec -config "$example/runtime_mml.ecf" -project_path "$PWD/runtime_mml" -freeze -c_compile -batch
runtime="$PWD/runtime_mml/EIFGENs/runtime_mml/W_code/runtime_mml"
"$runtime"
if "$runtime" --bad > runtime-mml-rejected.log 2>&1; then
    echo "An incorrect MML postcondition was accepted"
    exit 1
fi
grep -F 'model_update' runtime-mml-rejected.log
grep -F 'Postcondition violated.' runtime-mml-rejected.log

echo 'Running V_STRING tests'
mkdir -p runtime_v_string
example="$tests/runtime_v_string"
ec -config "$example/runtime_v_string.ecf" -project_path "$PWD/runtime_v_string" -freeze -c_compile -batch
"$PWD/runtime_v_string/EIFGENs/runtime_v_string/W_code/runtime_v_string"

echo 'Checking Boogie theory and counterexamples'
# Boogie may exit successfully when assertions fail, so check each outcome.
"$boogie" /trace /typeEncoding:p /timeLimit:20 /errorLimit:0 /mv:theory.model \
  "$AP/base_theory.bpl" "$AP/agents.bpl" "$AP/arrays.bpl" "$AP/special.bpl" "$AP/tuples.bpl" \
  "$AP/library/base/mml/"*.bpl \
  "$tests/sequence_axioms.bpl" "$tests/type_axioms.bpl" "$tests/arithmetic_axioms.bpl" "$tests/equality_axioms.bpl" \
  "$tests/precondition_axioms.bpl" "$tests/renamed_postcondition_axioms.bpl" |& tee theory.log
python3 - <<'PYTHON'
import re
from pathlib import Path

log = Path("theory.log").read_text()
expected = {
    "empty_removal_probe": "error",
    "singleton_removal_probe": "error",
    "valid_removal_length": "verified",
    "nested_prefix_preserves_items": "verified",
    "type_partial_order": "verified",
    "inheritance_and_attachment": "verified",
    "reverse_conformance_probe": "error",
    "signed_truncating_arithmetic": "verified",
    "rejected_euclidean_remainder": "error",
    "equality_accepts_distinct_values": "verified",
    "equality_rejects_identity_only": "error",
    "inherited_precondition_admits_both_paths": "verified",
    "require_else_path_is_reachable": "error",
    "renamed_override_strengthens_parent_call": "verified",
    "same_spelling_does_not_supply_the_postcondition": "error",
}
pattern = r"^Verifying (\w+) \.\.\.[^\S\n]*\n(?:\[TRACE\][^\n]*\n)*\s*\[[^\n]+\]\s+(\w+)\s*$"
outcomes = dict(re.findall(pattern, log, re.M))
if outcomes != expected or not re.search(r"^Boogie program verifier finished with 8 verified, 7 errors$", log, re.M):
    raise SystemExit(f"Unexpected theory proof outcomes: {outcomes}")
model = Path("theory.model").read_text().splitlines()
if model.count("*** MODEL") != 7 or model.count("*** END_MODEL") != 7:
    raise SystemExit("Boogie did not emit seven complete counterexample models")
PYTHON

echo 'Precompiling test libraries'
(
    cd "$AP/test/precomp"
    for config in test_precomp.ecf test_precomp-safe.ecf; do
        "$compiler" -batch -config "$config" -precompile -c_compile
    done
)

echo 'Comparing AutoProof aliases and settings'
mkdir aliases
(
    cd aliases
    config="$tests/tests.ecf"
    "$compiler" -batch -config "$config" -verify -printtime printtime:false -verify PROOF_SPLIT.proved_check > verify.log 2>&1
    "$compiler" -batch -config "$config" -autoproof printtime:true -noprinttime PROOF_SPLIT.proved_check > autoproof.log 2>&1
    for command in verify autoproof; do
        sed -n '/^======================================$/,$p' "$command.log" > "$command.proof"
        grep -Fxq 'Successfully verified.' "$command.proof"
        "$compiler" -batch -config "$config" "-$command" -forked 1 -noprinttime V_STRING.count V_STRING.plus > "$command.mixed" 2>&1
        grep -Fxq 'V_STRING.plus' "$command.mixed"
        grep -Fxq 'Successfully verified.' "$command.mixed"
        status=0
        "$compiler" -batch -config "$config" "-$command" -forked 1 -noprinttime V_STRING.count > "$command.skipped" 2>&1 || status=$?
        test "$status" -ne 0
        grep -Fxq 'Error code: APVF' "$command.skipped"
        status=0
        "$compiler" -batch -config "$config" "-$command" printtime:false PROOF_SPLIT.unproved_check > "$command.failed" 2>&1 || status=$?
        test "$status" -ne 0
        grep -Fxq 'Error code: APVF' "$command.failed"
        printf '%s\n' "$status" > "$command.status"
    done
    diff -u verify.proof autoproof.proof
    diff -u verify.status autoproof.status
    "$compiler" -batch -config "$config" -verify -forked 1 -noprinttime MML_MAP > mml-map-forked.log 2>&1
    grep -Fxq 'MML_MAP.lemma_sequence_image_bag' mml-map-forked.log
    grep -Fxq 'Successfully verified.' mml-map-forked.log
)

echo 'Running AutoTest'
mkdir -p "$batch_project/EIFGENs/batch/Testing/execution/ap_test_examples_executions"
timeout --kill-after=5s 600s ec -config "$AP/autoproof.ecf" -project_path "$batch_project" \
    -target batch -batch -tests |& tee autotest.log
grep -Eq '^[[:space:]]*[0-9]+ tests total \([1-9][0-9]* executed, 0 failing, 0 unresolved\)[[:space:]]*$' autotest.log

echo 'Running verification fixtures'
mkdir fixtures
(
    cd fixtures
    python3 "$tests/runtests.py" --dir "$tests/examples" --ec "$compiler" \
        --test-timeout 250 --ecf "$tests/tests.ecf" |& tee "$logs/examples.log"

    echo 'Checking legacy fixture outcomes'
    status=0
    python3 "$tests/runtests.py" --dir "$tests/legacy" --ec "$compiler" \
        --test-timeout 180 --ecf "$tests/tests.ecf" |& tee "$logs/legacy.log" || status=$?
    if (( status == 0 || status == 2 )); then
        echo "Move recovered fixtures from 'legacy' to 'examples'." >&2
        exit 1
    fi
    # The legacy suite must complete with every snapshot mismatching.
    (( status == 1 ))
)

echo 'Verifying the AutoProof base library'
timeout --kill-after=5s 240m bash "$repo/research/verify_autoproof_base.sh" \
    "$compiler" "$AP/library/base" "$logs/base-summary.md"
