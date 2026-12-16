#!/bin/bash
# Final-text arm: docs set new2 (commit 92ba0d2d), three builds per app, in waves of three. Same guards as before.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-15-unified.log
free() { df -g / | tail -1 | awk '{print $4}'; }
usage() { F=$(ls -t $R/runs/2026-12-15-unified-*/*/stream*.jsonl 2>/dev/null | head -1); grep -ho '"five_hour":{"utilization":[0-9.]*,"resetsAt":[0-9]*' "$F" | tail -1; }
gate() {
  U=$(usage); UT=$(echo "$U" | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$U" | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
  if [ -n "$RS" ] && [ $(date +%s) -lt $RS ] && python3 -c "import sys; sys.exit(0 if float('${UT:-0}')>0.6 else 1)"; then
    echo "final: waiting for window reset $RS (utilization $UT) $(date)" >> $L; while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done
  fi
  F=$(ls -t $R/runs/2026-12-15-unified-*/*/stream*.jsonl 2>/dev/null | head -1); W=$(grep -ho '"seven_day":{"utilization":[0-9.]*' "$F" 2>/dev/null | tail -1 | sed 's/.*://'); [ -z "$W" ] && W=0.64
  python3 -c "import sys; sys.exit(0 if float('${W:-0}')>=0.9 else 1)" && { echo "final: weekly usage ${W}, stopping $(date)" >> $L; exit 1; }
  [ $(free) -lt 24 ] && { echo "final: disk $(free) GB, stopping $(date)" >> $L; exit 1; }
}
clean() {
  grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-15-unified-*/*/stream.jsonl | sort -u | grep -v 974061203881 | while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done
  find $R/runs/2026-12-15-unified-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools -o -name dist -o -name .jac \) -exec rm -rf {} + 2>/dev/null
}
clean
for w in 1 2 3; do
  gate
  echo "final wave $w start $(date) free $(free) usage $(usage)" >> $L
  if [ $w = 1 ]; then for b in larder3 planboard3 plotkeeper3; do $R/tools/resume_build.sh 2026-12-15-unified-base $b > $R/runs/2026-12-15-base-$b-resume.log 2>&1 & done; fi
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 larder$w larder $((9600+20*w)) > $R/runs/2026-12-15-new2-larder$w.log 2>&1 &
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 planboard$w planboard > $R/runs/2026-12-15-new2-planboard$w.log 2>&1 &
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 plotkeeper$w plotkeeper > $R/runs/2026-12-15-new2-plotkeeper$w.log 2>&1 &
  wait
  clean
  echo "final wave $w done $(date) free $(free) usage $(usage)" >> $L
done
echo "final all done $(date)" >> $L
