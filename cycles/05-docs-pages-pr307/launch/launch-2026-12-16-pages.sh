#!/bin/bash
# Proof round for the docs-pages PR: base = main 9e0eb473 (after #302), new = docs/pages-unified.
# Larder (web + AI), Planboard (command line), Plotkeeper (AI agent); 2 builds per app per arm = 12 builds, two waves of six.
# Guards: weekly usage under 0.9, five-hour under 0.6 (else wait for its reset), free disk at least 24 GB.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-16-pages.log
free() { df -g / | tail -1 | awk '{print $4}'; }
probe() { C=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
  (cd /tmp && $C -p "Reply with the word ok." --model claude-opus-5-5 --output-format stream-json --verbose 2>/dev/null) | grep -o '"seven_day":{[^}]*}\|"five_hour":{[^}]*}'; }
gate() {
  P=$(probe); W=$(echo "$P" | grep seven_day | sed 's/.*utilization":\([0-9.]*\).*/\1/'); F=$(echo "$P" | grep five_hour | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$P" | grep five_hour | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
  echo "gate $(date) weekly $W five-hour $F free $(free)" >> $L
  python3 -c "import sys; sys.exit(0 if float('${W:-1}')>=0.9 else 1)" && { echo "weekly too high, stopping" >> $L; exit 1; }
  if python3 -c "import sys; sys.exit(0 if float('${F:-0}')>0.6 else 1)"; then while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done; fi
  [ $(free) -lt 24 ] && { echo "disk too low, stopping" >> $L; exit 1; }
}
clean() { grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-16-pages-*/*/stream.jsonl 2>/dev/null | sort -u | grep -v 974061203881 | while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done
  find $R/runs/2026-12-16-pages-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools -o -name dist -o -name .jac \) 2>/dev/null | while read d; do [ -n "$(find "$d" -name '*.jac' -not -path '*/.jac/*' | head -1)" ] && [ "$(basename "$d")" != .jac ] || rm -rf "$d"; done; }

for w in 1 2; do
  # Wave 1 runs now on what is left of the week; wave 2 waits for the weekly reset (1:30am 2026-12-16).
  [ $w = 2 ] && while [ $(date +%s) -lt $((1797364800+300)) ]; do /bin/sleep 60; done
  gate
  echo "wave $w start $(date)" >> $L
  for arm in main302 pages; do p=$([ $arm = main302 ] && echo 9800 || echo 9900)
    DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm larder$w larder $((p+20*w)) > $R/runs/2026-12-16-pages-$arm-larder$w.log 2>&1 &
    DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm planboard$w planboard > $R/runs/2026-12-16-pages-$arm-planboard$w.log 2>&1 &
    DOCS=$arm $R/tools/run_build.sh 2026-12-16-pages-$arm plotkeeper$w plotkeeper > $R/runs/2026-12-16-pages-$arm-plotkeeper$w.log 2>&1 &
  done
  wait; clean
  echo "wave $w done $(date) free $(free)" >> $L
done
echo "all done $(date)" >> $L
