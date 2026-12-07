#!/bin/bash
# H2 per-skill value: waits for H1, then runs the three ablations in turn, each with a live board block.
cd "$(dirname "$0")/../.." || exit 1
while pgrep -f "package_test.py 2026-12-06-h1-controls" >/dev/null; do sleep 60; done
for pair in "byllm:areas/forge-byllm/tuning/forge-byllm-practice" "graph:areas/forge-walkers/tuning/forge-walkers-practice" "auth-pages:areas/forge-persistence/tuning/forge-persistence-practice"; do
  n=${pair%%:*}; t=${pair#*:}; e=2026-12-07-ablate-$n
  mkdir -p experiments/$e/logs
  python3 lab/package_test.py $e --task $t --setup full=new-all-v3-preload --setup minus=ablate-minus-$n \
    --runs 8 --par 2 --cap 25 >> experiments/$e/logs/package_test.log 2>&1 &
  pt=$!
  sleep 5
  python3 lab/live_status.py $e --task $t --setup full=new-all-v3-preload --setup minus=ablate-minus-$n \
    --question "Q skill carries its area=full>minus" --title "H2 per-skill value: package minus $n" --every 120
  wait $pt
done
