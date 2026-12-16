#!/bin/bash
# StudyGraph on neojac 0.6.11. Arm d = released docs + the three PR files as pushed in c03cc262
# (step 2 example edited in place: notes and tags; rules: no stored ids, filter not loop). Control a3 = docs as released.
# Two waves of two, to stay under the usage cap and the 30 GB disk line. Each wave's downloaded tool folders are removed when it ends.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-14-d.log
free() { df -g / | tail -1 | awk '{print $4}'; }
go() { DOCS=$1 $R/tools/run_build.sh 2026-12-14-studygraph-$2 $3 studygraph $4 > $R/runs/2026-12-14-$2-$3.log 2>&1 & }
clean() { for b in "$@"; do rm -rf "$R/runs/2026-12-14-studygraph-$b/app/.tools"; done; }
[ $(free) -lt 30 ] && { echo "disk under 30 GB, not starting" >> $L; exit 1; }
echo "wave 1 start $(date) free $(free)" >> $L
go d d b1 9100; go d d b2 9120; wait; clean d/b1 d/b2
U=$(grep -ho '"five_hour":{"utilization":[0-9.]*,"resetsAt":[0-9]*' $R/runs/2026-12-14-studygraph-d/b*/stream.jsonl | tail -1)
UT=$(echo "$U" | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$U" | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
echo "wave 1 done $(date) utilization $UT resets $RS free $(free)" >> $L
if python3 -c "import sys; sys.exit(0 if float('${UT:-1}')>0.55 else 1)"; then while [ $(date +%s) -lt $((RS+120)) ]; do /bin/sleep 60; done; fi
[ $(free) -lt 30 ] && { echo "disk under 30 GB, stopping before wave 2" >> $L; exit 1; }
echo "wave 2 start $(date)" >> $L
go d d b3 9160; go a a3 b1 9140; wait; clean d/b3 a3/b1
echo "all done $(date) free $(free)" >> $L
