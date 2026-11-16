#!/usr/bin/env bash
# Prove a task's grader before it is used: reference must pass, the empty starter and every
# wrong/* solution must fail. Exits non-zero if any expectation is broken.
# Usage: lab/validate_task.sh <task_dir> [<task_dir> ...]
#   lab/validate_task.sh areas/graph/tuning/*
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
bad=0

expect() {
  local task="$1" label="$2" dir="$3" want="$4" out got mark
  out="$("$LAB/lab/grade.sh" "$dir" "$task")"
  got="$(echo "$out" | jq -r .pass)"
  if [ "$got" = "$want" ]; then mark="ok  "; else mark="BAD "; bad=1; fi
  printf '%s %-32s %-28s want pass=%-5s got %s\n' "$mark" "$(basename "$task")" "$label" "$want" \
    "$(echo "$out" | jq -c '{pass,tests_passed,tests_total,failed_tests}')"
}

for t in "$@"; do
  TASK="$(cd "$t" && pwd)"
  [ -d "$TASK/grader" ] || { echo "skip $(basename "$TASK"): no grader (explore job)"; continue; }
  expect "$TASK" "reference" "$TASK/reference" true
  expect "$TASK" "empty starter" "$TASK/starter" false
  for w in "$TASK"/wrong/*/; do
    [ -d "$w" ] && expect "$TASK" "wrong/$(basename "$w")" "$w" false
  done
done
exit $bad
