#!/usr/bin/env bash
set -euo pipefail
shopt -s globstar nullglob

ap_exe=${1:?Path to the AutoProof compiler}
base_dir=${2:?Path to AutoProof base}
summary=${3:?Path to job summary}
scope=${4:-all}
# AP_CLASS_TIMEOUT_SECONDS sets the wall-clock budget for each class or focused check.
# AP_SOLVER_TIMEOUT_SECONDS sets Boogie's budget for each verification condition or split.
# AP_FORKED_WORKERS enables separate feature verification with that many Boogie processes.
class_timeout=${AP_CLASS_TIMEOUT_SECONDS:-120}
solver_timeout=${AP_SOLVER_TIMEOUT_SECONDS:-}
forked_workers=${AP_FORKED_WORKERS:-}
base2_class_timeout=${AP_CLASS_TIMEOUT_SECONDS:-1200}
base2_solver_timeout=${AP_SOLVER_TIMEOUT_SECONDS:-150}
base2_forked_workers=${AP_FORKED_WORKERS:-1}
case "$scope" in
    all) class_root="$base_dir" ;;
    base2)
        class_root="$base_dir/base2"
        class_timeout=$base2_class_timeout
        solver_timeout=$base2_solver_timeout
        forked_workers=$base2_forked_workers
        ;;
    *) printf 'Unknown verification scope: %s\n' "$scope" >&2; exit 2 ;;
esac
class_solver_args=()
feature_solver_args=()
if [[ -n $solver_timeout ]]; then
    class_solver_args=(-timeout "$solver_timeout")
    feature_solver_args=(-verify "timeout:$solver_timeout")
fi
if [[ -n $forked_workers ]]; then
    class_solver_args+=(-forked "$forked_workers")
    feature_solver_args+=(-verify bulk:false -verify "forks:$forked_workers")
fi
config="$base_dir/base-scoop-safe.ecf"
run_dir="$PWD/base-verification"
# Rebuilt batch compilers can share a version string and use different project formats.
project_key=$({ sha256sum < "$ap_exe"; realpath -e -- "$config"; } | sha256sum)
project="$run_dir/projects/${project_key%% *}"
logs="$run_dir/logs"
proofs="$project/EIFGENs/base-safe-scoop/Proofs"
mkdir -p "$project" "$logs"

legacy_names=(
  v_hash_table_iterator.e
  v_doubly_linked_list.e
  v_linked_list.e
  v_hash_table.e
  any.e
  arguments.e
  arguments_32.e
  array.e
  fibonacci.e
  primes.e
  simple_array.e
  simple_list.e
  std_files.e
  v_special.e
  v_string.e
  mml_map.e
  mml_pair.e
  mml_relation.e
  mml_sequence.e
)
if [[ $scope == base2 ]]; then
    legacy_names=()
fi

"$ap_exe" -batch -config "$config" -project_path "$project" > "$logs/compile.log" 2>&1 || {
    cat "$logs/compile.log"
    exit 1
}
grep -Fq 'System Recompiled.' "$logs/compile.log" || {
    cat "$logs/compile.log"
    exit 1
}

# These features must verify even while other obligations in their classes fail.
proved_features=(
  V_ARRAY.copy_
  V_ARRAY.make
  V_ARRAY.make_filled
  V_ARRAY.force
  V_ARRAY.index_set
  V_ARRAY.resize
  V_ARRAY.subarray
  V_ARRAY2.make
  V_ARRAY2.make_filled
  V_ARRAY2.row_index
  V_ARRAY2.column_index
  V_ARRAYED_LIST.default_create
  V_ARRAYED_LIST.remove_front
  V_ARRAYED_LIST.remove_back
  V_ARRAYED_LIST.remove_at
  V_DOUBLY_LINKABLE.remove_right
  V_DOUBLY_LINKED_LIST.default_create
  V_DOUBLY_LINKED_LIST.extend_after
  V_DOUBLY_LINKED_LIST.extend_back
  V_DOUBLY_LINKED_LIST.extend_front
  V_DOUBLY_LINKED_LIST.remove_front
  V_DOUBLY_LINKED_LIST.remove_back
  V_DOUBLY_LINKED_LIST_ITERATOR.extend_left
  V_DOUBLY_LINKED_LIST_ITERATOR.extend_right
  V_HASH_TABLE.make
  V_HASH_TABLE.make_empty_buckets
  V_HASH_TABLE_ITERATOR.is_equal_
  V_HASH_TABLE_ITERATOR.register_bucket_observers
  V_INTEGER_INTERVAL.make
  V_INTEGER_INTERVAL.count
  V_LINKED_LIST.default_create
  V_LINKED_LIST.extend_after
  V_LINKED_LIST.extend_back
  V_LINKED_LIST.extend_front
  V_LINKED_LIST.remove_front
  V_LINKED_LIST_ITERATOR.extend_left
  V_LINKED_LIST_ITERATOR.extend_right
  V_LIST.remove_all
  V_LIST.removed_all
  V_LIST.lemma_removed_all_concat
  V_MUTABLE_SEQUENCE.swap
  V_MUTABLE_SEQUENCE.reverse
  V_SPECIAL.copy_data
)
focused_failures=0
for feature in "${proved_features[@]}"; do
    log="$logs/$feature.log"
    overflow=false
    case "$feature" in
        V_ARRAY.make*|V_ARRAY.index_set|V_ARRAY2.make*|V_ARRAY2.*_index|V_INTEGER_INTERVAL.*) overflow=true ;;
    esac
    if ! timeout --kill-after=5s "${class_timeout}s" "$ap_exe" -batch -config "$config" -project_path "$project" \
        -verify printtime:false -verify "overflow:$overflow" "${feature_solver_args[@]}" -verify "$feature" > "$log" 2>&1 ||
        ! grep -Fq "$feature" "$log" ||
        ! grep -Fxq 'Successfully verified.' "$log" ||
        grep -qE '^(Verification failed|AutoProof error\.|Inconclusive result)' "$log"; then
        ((focused_failures += 1))
        cat "$log"
    fi
done

total=0 verified=0 legacy_failures=0 failures=0
{
    echo '# Verify AP base'
    echo
    printf 'Time budget is %s seconds per class or focused check.\n' "$class_timeout"
    if [[ -n $solver_timeout ]]; then
        printf 'Boogie has %s seconds per verification condition or split.\n' "$solver_timeout"
    fi
    if [[ -n $forked_workers ]]; then
        printf 'AutoProof verifies features separately with up to %s Boogie processes.\n' "$forked_workers"
    fi
    if [[ $scope == all ]]; then
        printf 'Base2 classes use %s seconds per class, %s seconds per verification condition or split, and up to %s Boogie processes.\n' \
            "$base2_class_timeout" "$base2_solver_timeout" "$base2_forked_workers"
    fi
    printf 'Focused checks: %s. Failed: %s.\n' "${#proved_features[@]}" "$focused_failures"
    echo
    echo '| Class | Outcome | Time (s) |'
    echo '| --- | --- | --- |'
} >> "$summary"

for class_file in "$class_root"/**/*.e; do
    ((total += 1))
    class_name=${class_file##*/}
    log_name=${class_file#"$base_dir/"}
    log="$logs/${log_name%.e}.log"
    mkdir -p "$(dirname "$log")"
    rm -f -- "$proofs"/*
    started=$SECONDS
    status=0
    time_limit=$class_timeout
    solver_args=("${class_solver_args[@]}")
    if [[ $class_file == "$base_dir/base2/"* ]]; then
        time_limit=$base2_class_timeout
        solver_args=(-timeout "$base2_solver_timeout" -forked "$base2_forked_workers")
    fi
    timeout --kill-after=5s "${time_limit}s" "$ap_exe" -batch -config "$config" -project_path "$project" \
        -autoproof "${solver_args[@]}" "$class_file" > "$log" 2>&1 || status=$?
    is_legacy=false
    for name in "${legacy_names[@]}"; do
        if [[ $name == "$class_name" ]]; then
            is_legacy=true
            break
        fi
    done
    if (( status == 124 || status == 137 )); then
        outcome='Timed out'
        ((failures += 1))
    elif (( status != 0 )) || grep -qE '^(AutoProof error\.|Inconclusive result)' "$log"; then
        outcome='Execution error'
        ((failures += 1))
    elif grep -qE '^Verification failed' "$log"; then
        if "$is_legacy"; then
            outcome='Known proof failure'
            ((legacy_failures += 1))
        else
            outcome='Proof failed'
            ((failures += 1))
        fi
    elif grep -qE '^Successfully verified' "$log"; then
        if "$is_legacy"; then
            outcome='Newly verified legacy class'
            ((failures += 1))
        else
            outcome='Verified'
            ((verified += 1))
        fi
    else
        outcome='Missing verification result'
        ((failures += 1))
    fi
    if [[ -r "$proofs/output0.txt" ]]; then
        cp -- "$proofs/output0.txt" "${log%.log}.boogie.log"
    fi
    for solver_log in "$proofs"/output[1-9]*.txt; do
        solver_output=${solver_log##*/}
        cp -- "$solver_log" "${log%.log}.boogie.${solver_output%.txt}.log"
    done
    printf '| %s | %s | %s |\n' "$class_name" "$outcome" "$((SECONDS - started))" >> "$summary"
    printf '%s: %s\n' "$class_name" "$outcome"
done

printf '\nTotal: %s. Verified: %s. Known failures: %s. Unexpected outcomes: %s.\n' \
    "$total" "$verified" "$legacy_failures" "$failures" | tee -a "$summary"
(( total > 0 && failures == 0 && focused_failures == 0 ))
