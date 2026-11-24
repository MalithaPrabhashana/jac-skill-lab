#!/usr/bin/env bash
# Re-judge apps whose judge container never served (embedded postgres start failure), one at a time.
cd "$(dirname "$0")/../../.."
E=experiments/2026-11-22-intent
N=areas/intent/tuning/intent-L4-01-linkednotes/judge/checklist.md
P=areas/intent/tuning/intent-L5-01-pronet/judge/checklist.md
export SANDBOX_NET=jsl-llm
j() { mkdir -p /private/tmp/jac-skill-lab/rejudge/$1; lab/judge.sh "$2" "$3" /private/tmp/jac-skill-lab/rejudge/$1 > $E/rejudge/$1.json; echo "$1 $(jq -c '{served,serve_rc,passed,total,fails:[.items[]|select(.verdict!="pass")|.id]}' $E/rejudge/$1.json)"; }
j today-r3 $E/results/today/intent-L4-01-linkednotes__today-all__r3/final $N
j today-r4 $E/results/today/intent-L4-01-linkednotes__today-all__r4/final $N
j pronet-r4 $E/results/pronet/intent-L5-01-pronet__new-all-v3__r4/final $P
j haiku-r1 $E/results/haiku/intent-L4-01-linkednotes__new-all-v3__r1/final $N
j haiku-r4 $E/results/haiku/intent-L4-01-linkednotes__new-all-v3__r4/final $N
j gate-stale-2 areas/intent/tuning/intent-L5-01-pronet/judge/known-bad/stale-person-page $P
