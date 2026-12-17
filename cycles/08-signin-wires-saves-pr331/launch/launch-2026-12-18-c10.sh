#!/bin/bash
# Cycle 10 round A, 2026-12-18: tripsplit (Opus x2, Haiku x2), tidepool Haiku, onefile Haiku; docs c09; neojac 0.6.15.
# Guards: weekly under 0.6 (else stop), five-hour under 0.8 (else wait for its reset), free disk at least 18 GB.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.15
ROUND=${ROUND:-2026-12-18-c10a}
L=$R/runs/launch-$ROUND.log
free() { df -g / | tail -1 | awk '{print $4}'; }
probe() { C=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
  (cd /tmp && $C -p "Reply with the word ok." --model claude-opus-5-5 --output-format stream-json --verbose 2>/dev/null) | grep -o '"seven_day":{[^}]*}\|"five_hour":{[^}]*}'; }
P=$(probe); W=$(echo "$P" | grep seven_day | sed 's/.*utilization":\([0-9.]*\).*/\1/'); F=$(echo "$P" | grep five_hour | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$P" | grep five_hour | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
echo "gate $(date) weekly $W five-hour $F free $(free)" >> $L
python3 -c "import sys; sys.exit(0 if float('${W:-1}')>=0.6 else 1)" && { echo "weekly too high, stopping" >> $L; exit 1; }
if python3 -c "import sys; sys.exit(0 if float('${F:-0}')>0.8 else 1)"; then echo "five-hour high, waiting for reset $RS" >> $L; while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done; fi
[ $(free) -lt 18 ] && { echo "disk too low, stopping" >> $L; exit 1; }
echo "start $(date)" >> $L
DOCS=${DOCS:-c09}
run() { MODEL=$3 DOCS=$DOCS $R/tools/run_build.sh $ROUND $1 $2 $4 > $R/runs/$ROUND-$1.log 2>&1 & }
run tripsplit1 tripsplit claude-opus-5-5 9900
run tripsplit2 tripsplit claude-opus-5-5 9920
run tripsplith1 tripsplit claude-haiku-5-5 9940
run tripsplith2 tripsplit claude-haiku-5-5 9960
run tidepoolh1 tidepool claude-haiku-5-5 9980
run onefileh1 onefile claude-haiku-5-5 10000
wait
echo "done $(date) free $(free)" >> $L
