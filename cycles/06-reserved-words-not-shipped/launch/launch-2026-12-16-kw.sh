#!/bin/bash
# Keyword round: writing-jac rule 8 (reserved words agents use as names). base = main bb12f691, kw = docs/writing-jac-keywords.
# Larder and Planboard (most E0013 on entry/here/own), 3 builds per app per arm = 12 builds, two waves of six.
# Guards: weekly usage under 0.9, five-hour under 0.6 (else wait for its reset), free disk at least 24 GB.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-16-kw.log
free() { df -g / | tail -1 | awk '{print $4}'; }
probe() { C=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
  (cd /tmp && $C -p "Reply with the word ok." --model claude-opus-5-5 --output-format stream-json --verbose 2>/dev/null) | grep -o '"seven_day":{[^}]*}\|"five_hour":{[^}]*}'; }
gate() {
  P=$(probe); W=$(echo "$P" | grep seven_day | sed 's/.*utilization":\([0-9.]*\).*/\1/'); F=$(echo "$P" | grep five_hour | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$P" | grep five_hour | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
  echo "gate $(date) weekly $W five-hour $F free $(free)" >> $L
  python3 -c "import sys; sys.exit(0 if float('${W:-1}')>=0.9 else 1)" && { echo "weekly too high, stopping" >> $L; exit 1; }
  if python3 -c "import sys; sys.exit(0 if float('${F:-0}')>0.6 else 1)"; then while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done; fi
  [ $(free) -lt 18 ] && { echo "disk too low, stopping" >> $L; exit 1; }
}
clean() { grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-16-kw-*/*/stream.jsonl 2>/dev/null | sort -u | grep -v 974061203881 | while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done
  find $R/runs/2026-12-16-kw-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools -o -name dist -o -name .jac \) 2>/dev/null | while read d; do [ -n "$(find "$d" -name '*.jac' -not -path '*/.jac/*' | head -1)" ] && [ "$(basename "$d")" != .jac ] || rm -rf "$d"; done; }

b() { arm=$1; name=$2; app=$3; DOCS=$arm $R/tools/run_build.sh 2026-12-16-kw-$arm $name $app $4 > $R/runs/2026-12-16-kw-$arm-$name.log 2>&1; }
gate; echo "wave 1 start $(date)" >> $L
for arm in mainbb12 kw; do p=$([ $arm = mainbb12 ] && echo 9800 || echo 9900); b $arm larder1 larder $((p+100)) & b $arm larder2 larder $((p+120)) & b $arm larder3 larder $((p+140)) & done
wait; clean; echo "wave 1 done $(date) free $(free)" >> $L
gate; echo "wave 2 start $(date)" >> $L
for arm in mainbb12 kw; do b $arm planboard1 planboard & b $arm planboard2 planboard & b $arm planboard3 planboard & done
wait; clean; echo "wave 2 done $(date) free $(free)" >> $L
python3 $R/tools/build_index.py >> $L; echo "all done $(date)" >> $L
