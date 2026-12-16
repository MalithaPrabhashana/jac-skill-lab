#!/bin/bash
# Proof round 2 for the docs-pages PR (Receiptbox covers the pages no builder opened; one more build of each app for steadier error counts): base = main 9e0eb473 (after #302), new = docs/pages-unified.
# Larder (web + AI), Planboard (command line), Plotkeeper (AI agent); 2 builds per app per arm = 12 builds, two waves of six.
# Guards: weekly usage under 0.9, five-hour under 0.6 (else wait for its reset), free disk at least 24 GB.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-16-pages2.log
free() { df -g / | tail -1 | awk '{print $4}'; }
probe() { C=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
  (cd /tmp && $C -p "Reply with the word ok." --model claude-opus-5-5 --output-format stream-json --verbose 2>/dev/null) | grep -o '"seven_day":{[^}]*}\|"five_hour":{[^}]*}'; }
gate() {
  P=$(probe); W=$(echo "$P" | grep seven_day | sed 's/.*utilization":\([0-9.]*\).*/\1/'); F=$(echo "$P" | grep five_hour | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$P" | grep five_hour | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
  echo "gate $(date) weekly $W five-hour $F free $(free)" >> $L
  python3 -c "import sys; sys.exit(0 if float('${W:-1}')>=0.95 else 1)" && { echo "weekly too high, stopping" >> $L; exit 1; }
  if python3 -c "import sys; sys.exit(0 if float('${F:-0}')>0.6 else 1)"; then while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done; fi
  [ $(free) -lt 24 ] && { echo "disk too low, stopping" >> $L; exit 1; }
}
clean() { grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-16-pages-*/*/stream.jsonl 2>/dev/null | sort -u | grep -v 974061203881 | while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done
  find $R/runs/2026-12-16-pages-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools -o -name dist -o -name .jac \) 2>/dev/null | while read d; do [ -n "$(find "$d" -name '*.jac' -not -path '*/.jac/*' | head -1)" ] && [ "$(basename "$d")" != .jac ] || rm -rf "$d"; done; }

# Started on the leftover weekly budget (Malitha 22:10 12-15); stop line raised to 0.95 since the reset is at 1:30.
gate; echo "wave 1 start $(date)" >> $L
for arm in main302 pages; do p=$([ $arm = main302 ] && echo 9800 || echo 9900)
  DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm receiptbox1 receiptbox > $R/runs/2026-12-16-pages-$arm-receiptbox1.log 2>&1 &
  DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm receiptbox2 receiptbox > $R/runs/2026-12-16-pages-$arm-receiptbox2.log 2>&1 &
  DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm larder3 larder $((p+60)) > $R/runs/2026-12-16-pages-$arm-larder3.log 2>&1 &
done
wait; clean; echo "wave 1 done $(date) free $(free)" >> $L
gate; echo "wave 2 start $(date)" >> $L
for arm in main302 pages; do
  DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm planboard3 planboard > $R/runs/2026-12-16-pages-$arm-planboard3.log 2>&1 &
  DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm plotkeeper3 plotkeeper > $R/runs/2026-12-16-pages-$arm-plotkeeper3.log 2>&1 &
done
wait; clean; echo "wave 2 done $(date) free $(free)" >> $L
python3 $R/tools/build_index.py >> $L
echo "all done $(date)" >> $L
