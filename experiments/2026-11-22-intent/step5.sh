#!/usr/bin/env bash
# Step 5 after judge v2: the build-an-app skill v1 on Pronet (Sonnet), notes (Haiku), notes (Sonnet).
# Two students at a time so a student pair plus a judge fits in the VM's memory.
set -uo pipefail
cd "$(dirname "$0")/../.."
EXP=2026-11-22-intent; L=experiments/$EXP/logs
export SANDBOX_NET=jsl-llm BUDGET_USD=150 PARALLEL=2
while [ "$(wc -l < experiments/$EXP/rejudge/v2/summary.txt 2>/dev/null || echo 0)" -lt 14 ]; do sleep 60; done
bash lab/run_plan.sh "$EXP" pronet-skill > "$L/pronet-skill.log" 2>&1
MODEL=haiku bash lab/run_plan.sh "$EXP" haiku-skill > "$L/haiku-skill.log" 2>&1
bash lab/run_plan.sh "$EXP" notes-skill > "$L/notes-skill.log" 2>&1
bash lab/spend.sh "$EXP" > "$L/step5-spend.txt"
