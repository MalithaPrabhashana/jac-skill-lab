#!/usr/bin/env bash
# Wait for a batch started by start_plan.sh, at most <max_seconds> (default 170: agent tools may move a
# command to the background after about 3 minutes). Prints progress and spend. Exit 0 = finished, 3 = still running (call again).
# Usage: lab/wait_plan.sh <experiment> <plan_name> [max_seconds]
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
EXP="$1"; PLAN_NAME="$2"; MAX="${3:-170}"
L="$LAB/experiments/$EXP/logs"; PID="$(cat "$L/$PLAN_NAME.pid" 2>/dev/null)"
[ -n "$PID" ] || { echo "not started: no $L/$PLAN_NAME.pid"; exit 2; }
want="$(sed -nE '1s/.*: ([0-9]+) runs.*/\1/p' "$L/$PLAN_NAME.log")"
end=$(( $(date +%s) + MAX ))
while kill -0 "$PID" 2>/dev/null && [ "$(date +%s)" -lt "$end" ]; do sleep 20; done
done_n="$(grep -c '^{' "$L/$PLAN_NAME.log")"
echo "$PLAN_NAME: $done_n of ${want:-?} runs done, spent so far: \$$("$LAB/lab/spend.sh" "$EXP" --total)"
skipped="$(grep -c '"skipped":"budget"' "$L/$PLAN_NAME.log")"
[ "$skipped" -gt 0 ] && echo "$skipped runs skipped: budget reached"
if kill -0 "$PID" 2>/dev/null; then echo "still running; call again"; exit 3; fi
echo "finished. Tables:"; sed -n '/^| /,$p' "$L/$PLAN_NAME.log"
exit 0
