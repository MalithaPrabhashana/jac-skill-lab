#!/usr/bin/env bash
# Judge v2 (serve with jac run only, build recorded, start from home page): re-gate on Pronet, then
# re-judge every Pronet and Haiku baseline run so baseline and step 5 share one judge. Two at a time.
cd "$(dirname "$0")/../../.."
E=experiments/2026-11-22-intent; O=$E/rejudge/v2; mkdir -p $O
N=areas/intent/tuning/intent-L4-01-linkednotes/judge/checklist.md
PT=areas/intent/tuning/intent-L5-01-pronet; P=$PT/judge/checklist.md
export SANDBOX_NET=jsl-llm
j() { mkdir -p /private/tmp/jac-skill-lab/rejudge2/$1; lab/judge.sh "$2" "$3" /private/tmp/jac-skill-lab/rejudge2/$1 > $O/$1.json 2>/dev/null
      echo "$1 $(jq -c '{served,build_ok,passed,total,fails:[.items[]|select(.verdict!="pass")|.id],cost:.cost_usd}' $O/$1.json)" >> $O/summary.txt; }
j gate-ref $PT/reference $P & j gate-stale $PT/judge/known-bad/stale-person-page $P & wait
j gate-oneway $PT/judge/known-bad/one-way-connections $P & j gate-feed $PT/judge/known-bad/feed-oldest-first $P & wait
for r in 1 2 3 4 5; do
  j pronet-r$r $E/results/pronet/intent-L5-01-pronet__new-all-v3__r$r/final $P &
  j haiku-r$r $E/results/haiku/intent-L4-01-linkednotes__new-all-v3__r$r/final $N & wait
done
