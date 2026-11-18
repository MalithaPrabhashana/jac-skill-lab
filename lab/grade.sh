#!/usr/bin/env bash
# Grade one solution folder against one task. Prints one JSON line.
# Usage: lab/grade.sh <solution_dir> <task_dir>
# Layers: 1) jac check  2) jac run (must not crash)  3) hidden grader tests (tasks with a grader/ only).
set -uo pipefail
SOL="$(cd "$1" && pwd)"
TASK="$(cd "$2" && pwd)"
source "$(dirname "$0")/config.sh"
mkdir -p "$JAC_DIR"; [ -x "$JAC_BIN" ] || cp "$JAC_SRC" "$JAC_BIN"

mkdir -p "$TMP_ROOT/grade"
WORK="$(mktemp -d "$TMP_ROOT/grade/g.XXXXXX")"
# Fresh copy without any .jac cache the student left behind; the hidden grader goes in last.
rsync -a --exclude '.jac' --exclude '.claude' "$SOL/" "$WORK/"
cd "$WORK"

# Areas with a check_whole_program file (multi-file projects) check every .jac file:
# `jac check main.jac` reads imports as interfaces only and misses errors inside them.
# The check runs before the hidden grader is copied in, so it sees only the student's files.
if [ -f "$TASK/../../check_whole_program" ]; then check_target=.; else check_target=main.jac; fi
check_out="$(timeout "$GRADE_TIMEOUT" "$JAC_BIN" check "$check_target" 2>&1)"; check_rc=$?
# Count from the summary lines, not the exit code: some problems only warn and exit 0.
summaries="$(echo "$check_out" | grep -E '\.jac - [0-9]+ errors?, [0-9]+ warnings?')"
check_errors="$(echo "$summaries" | sed -nE 's/.* ([0-9]+) errors?.*/\1/p' | awk '{s+=$1} END {print s+0}')"
check_warnings="$(echo "$summaries" | sed -nE 's/.* ([0-9]+) warnings?.*/\1/p' | awk '{s+=$1} END {print s+0}')"

[ -d "$TASK/grader" ] && cp "$TASK"/grader/* "$WORK/"   # explore jobs have no grader

timeout "$GRADE_TIMEOUT" "$JAC_BIN" run main.jac >/dev/null 2>&1; run_rc=$?

if [ -f grader_tests.jac ]; then
  test_out="$(JAC_TEST_JOBS=0 timeout "$GRADE_TIMEOUT" "$JAC_BIN" test grader_tests.jac -v 2>&1)"; test_rc=$?
  passed="$(echo "$test_out" | grep -cE '^PASSED ')"
  failed_names="$(echo "$test_out" | sed -nE 's/^(FAILED|ERROR) +//p' | sed -E 's/ +\[\/.*$//' | grep -v -e '^$' -e '::' | jq -R . | jq -sc .)"
  total="$(grep -cE '^test "' grader_tests.jac)"
else
  test_rc=0; passed=0; total=0; failed_names='[]'
fi

pass=false
if [ "$check_rc" -eq 0 ] && [ "$run_rc" -eq 0 ] && [ "$test_rc" -eq 0 ] && [ "$passed" -eq "$total" ]; then
  pass=true
fi

jq -nc \
  --argjson pass "$pass" \
  --argjson check_ok "$([ "$check_rc" -eq 0 ] && echo true || echo false)" \
  --argjson check_errors "$check_errors" \
  --argjson check_warnings "$check_warnings" \
  --argjson run_ok "$([ "$run_rc" -eq 0 ] && echo true || echo false)" \
  --argjson tests_passed "$passed" \
  --argjson tests_total "$total" \
  --argjson tests_timed_out "$([ "$test_rc" -eq 124 ] && echo true || echo false)" \
  --argjson failed_tests "$failed_names" \
  '{pass:$pass, check_ok:$check_ok, check_errors:$check_errors, check_warnings:$check_warnings,
    run_ok:$run_ok, tests_passed:$tests_passed, tests_total:$tests_total,
    tests_timed_out:$tests_timed_out, failed_tests:$failed_tests}'

cd /; rm -rf "$WORK"
