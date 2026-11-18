#!/usr/bin/env bash
# Start a batch in the background, so an agent's tool call does not have to stay open for an hour.
# Usage: lab/start_plan.sh <experiment> <plan_name>     then: lab/wait_plan.sh <experiment> <plan_name>
# Log: experiments/<exp>/logs/<plan>.log    Pid: experiments/<exp>/logs/<plan>.pid
# Env such as BUDGET_USD=60 passes through to every run.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
EXP="$1"; PLAN_NAME="$2"
L="$LAB/experiments/$EXP/logs"; mkdir -p "$L"
if [ -f "$L/$PLAN_NAME.pid" ] && kill -0 "$(cat "$L/$PLAN_NAME.pid")" 2>/dev/null; then
  echo "$PLAN_NAME is already running (pid $(cat "$L/$PLAN_NAME.pid"))"; exit 1
fi
nohup bash "$LAB/lab/run_plan.sh" "$EXP" "$PLAN_NAME" > "$L/$PLAN_NAME.log" 2>&1 &
echo $! > "$L/$PLAN_NAME.pid"
sleep 2; head -1 "$L/$PLAN_NAME.log"
