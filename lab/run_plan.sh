#!/usr/bin/env bash
# Run one batch of an experiment from its plan file, PARALLEL runs at a time, then print the tables.
# Usage: lab/run_plan.sh <experiment> <plan_name>
#   reads experiments/<experiment>/plans/<plan_name>.plan, writes results/<plan_name>/
#
# Plan file: one line per cell, "<task glob under areas/>  <arm>  <runs>". # starts a comment.
#   graph/tuning/*      none          2
#   graph/tuning/*      today-graph   2
#   byllm/heldout/*     new-byllm     2
set -uo pipefail
EXP="$1"; PLAN_NAME="$2"
source "$(dirname "$0")/config.sh"
PLAN="$LAB/experiments/$EXP/plans/$PLAN_NAME.plan"
[ -f "$PLAN" ] || { echo "no plan at $PLAN" >&2; exit 2; }
[ -x "$JAC_SRC" ] || { echo "missing $JAC_SRC; run lab/get_jac.sh" >&2; exit 2; }

cd "$LAB"
# A function, not an inline $( ... ) loop: macOS bash 3.2 mis-parses some syntax inside $( ).
expand_plan() {
  grep -v -e '^\s*#' -e '^\s*$' "$PLAN" | while read -r glob arm runs; do
    [ -f "arms/$arm.arm" ] || { echo "plan names unknown arm $arm" >&2; exit 3; }
    for t in areas/$glob; do
      [ -f "$t/prompt.md" ] || continue
      [[ "$(basename "$t")" == _* ]] && continue   # _template and other drafts
      for r in $(seq 1 "$runs"); do echo "$t $arm $r"; done
    done
  done
}
jobs_list="$(expand_plan)" || exit 3

n="$(echo "$jobs_list" | grep -c .)"
echo "$EXP/$PLAN_NAME: $n runs, $PARALLEL at a time"
echo "$jobs_list" | xargs -P "$PARALLEL" -L 1 bash -c '"$0" "$1" "$2" "$3" "$4" "$5"' "$LAB/lab/run_one.sh" "$EXP" "$PLAN_NAME"

"$LAB/lab/tables.py" "$LAB/experiments/$EXP/results/$PLAN_NAME"
