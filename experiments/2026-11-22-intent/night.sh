#!/usr/bin/env bash
# Tonight's chain after the explore batch: Pronet judge gate, then today, pronet (only if the gate
# holds) and haiku, one batch at a time so judges and students fit in the VM's memory.
set -uo pipefail
cd "$(dirname "$0")/../.."
EXP=2026-11-22-intent; L=experiments/$EXP/logs; T=areas/intent/tuning/intent-L5-01-pronet
export SANDBOX_NET=jsl-llm BUDGET_USD=150
wait_pid() { local p; p="$(cat "$L/$1.pid" 2>/dev/null)"; while [ -n "$p" ] && kill -0 "$p" 2>/dev/null; do sleep 60; done; }
wait_pid explore

# Pronet gate: reference twice, each known-bad app twice; three judges at a time.
G=experiments/$EXP/gate-pronet; mkdir -p "$G"
judge() { bash lab/judge.sh "$1" "$T/judge/checklist.md" "/tmp/jac-skill-lab/judge-out/pronet-$2" > "$G/$2.json" 2>/dev/null; }
judge "$T/reference" ref-1 & judge "$T/reference" ref-2 & judge "$T/judge/known-bad/stale-person-page" stale-1 & wait
judge "$T/judge/known-bad/stale-person-page" stale-2 & judge "$T/judge/known-bad/one-way-connections" oneway-1 & judge "$T/judge/known-bad/one-way-connections" oneway-2 & wait
judge "$T/judge/known-bad/feed-oldest-first" feed-1 & judge "$T/judge/known-bad/feed-oldest-first" feed-2 & wait
for f in "$G"/*.json; do echo "$(basename "$f" .json) $(jq -c '{passed,total,fails:[.items[]|select(.verdict!="pass")|.id]}' "$f")"; done > "$G/summary.txt"
# The gate holds when both reference judgings pass everything.
ok=$(for f in "$G"/ref-*.json; do jq -r 'select(.passed==.total and .total>0) | "y"' "$f"; done | grep -c y)

bash lab/run_plan.sh "$EXP" today > "$L/today.log" 2>&1
if [ "$ok" -eq 2 ]; then bash lab/run_plan.sh "$EXP" pronet > "$L/pronet.log" 2>&1; else echo "pronet skipped: gate failed" > "$L/pronet.log"; fi
MODEL=haiku bash lab/run_plan.sh "$EXP" haiku > "$L/haiku.log" 2>&1
bash lab/spend.sh "$EXP" > "$L/night-spend.txt"
