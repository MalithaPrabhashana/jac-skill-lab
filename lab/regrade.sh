#!/usr/bin/env bash
# Re-grade kept runs after a grader fix, without re-running the student.
# The old grade is kept in result.json as grade_original, with the reason, so nothing is lost.
# Usage: lab/regrade.sh "<reason>" <kept_run_dir> [<kept_run_dir> ...]
#   lab/regrade.sh "tutor grader: apostrophe escape" experiments/2026-11-16-graph-byllm/results/final/heldout-byllm-03-tutor__*
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
REASON="$1"; shift

for K in "$@"; do
  r="$K/result.json"
  task_path="$(jq -r '.task_path // empty' "$r")"
  [ -n "$task_path" ] || { echo "skip $K: result.json has no task_path" >&2; continue; }
  g="$("$LAB/lab/grade.sh" "$K/final" "$LAB/$task_path")"
  jq --argjson g "$g" --arg why "$REASON" \
    '(if has("grade_original") then . else .grade_original = {pass,tests_passed,tests_total,failed_tests,check_ok,run_ok} end)
     + $g + {regraded: $why}' "$r" > "$r.tmp" && mv "$r.tmp" "$r"
  jq -c '{task,arm,run,pass,tests_passed,tests_total,was:.grade_original.pass}' "$r"
done
