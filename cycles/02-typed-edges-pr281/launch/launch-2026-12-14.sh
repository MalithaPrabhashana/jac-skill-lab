#!/bin/bash
# Six StudyGraph builds on neojac 0.6.11: arm a = docs as released, arm b = the same with the six fixed files.
# Two waves of three, arms mixed. Between waves, wait for the usage window if it is over 70%.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
go() { DOCS=$1 $R/tools/run_build.sh 2026-12-14-studygraph-$1 $2 studygraph $3 > $R/runs/2026-12-14-$1-$2.log 2>&1 & }
go a b1 8800; go b b1 8860; go a b2 8820; wait
U=$(grep -ho '"five_hour":{"utilization":[0-9.]*,"resetsAt":[0-9]*' $R/runs/2026-12-14-studygraph-*/b*/stream.jsonl | tail -1)
UT=$(echo "$U" | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$U" | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
echo "after wave 1: utilization $UT resets $RS" >> $R/runs/launch-2026-12-14.log
if python3 -c "import sys; sys.exit(0 if float('${UT:-0}')>0.70 else 1)"; then while [ $(date +%s) -lt $((RS+120)) ]; do /bin/sleep 60; done; fi
[ $(df -g / | tail -1 | awk '{print $4}') -lt 30 ] && { echo "disk under 30 GB, stopping" >> $R/runs/launch-2026-12-14.log; exit 1; }
go b b2 8880; go a b3 8840; go b b3 8900; wait
echo "all done" >> $R/runs/launch-2026-12-14.log
