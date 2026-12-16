#!/bin/bash
# Cycle 08 scouting, night of 2026-12-16: Tidepool (game), Shelfnote (desktop), Onefile (plugins), 2 builds each, docs c07 (docs/cycle-07 6b2edbca), neojac 0.6.15.
# Guards: weekly under 0.6 (else stop), five-hour under 0.75 (else wait for its reset), free disk at least 18 GB.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.15
ROUND=2026-12-16-c08a
L=$R/runs/launch-$ROUND.log
free() { df -g / | tail -1 | awk '{print $4}'; }
probe() { C=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
  (cd /tmp && $C -p "Reply with the word ok." --model claude-opus-5-5 --output-format stream-json --verbose 2>/dev/null) | grep -o '"seven_day":{[^}]*}\|"five_hour":{[^}]*}'; }
P=$(probe); W=$(echo "$P" | grep seven_day | sed 's/.*utilization":\([0-9.]*\).*/\1/'); F=$(echo "$P" | grep five_hour | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$P" | grep five_hour | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
echo "gate $(date) weekly $W five-hour $F free $(free)" >> $L
python3 -c "import sys; sys.exit(0 if float('${W:-1}')>=0.6 else 1)" && { echo "weekly too high, stopping" >> $L; exit 1; }
if python3 -c "import sys; sys.exit(0 if float('${F:-0}')>0.75 else 1)"; then echo "five-hour high, waiting for reset $RS" >> $L; while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done; fi
[ $(free) -lt 18 ] && { echo "disk too low, stopping" >> $L; exit 1; }
echo "start $(date)" >> $L
i=0
for app in tidepool shelfnote onefile; do for n in 1 2; do
  DOCS=c07 $R/tools/run_build.sh $ROUND $app$n $app $((9900+20*i)) > $R/runs/$ROUND-$app$n.log 2>&1 &
  i=$((i+1))
done; done
wait
echo "done $(date) free $(free)" >> $L
