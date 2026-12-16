#!/bin/bash
# Proof round for the unified-skills PR. Two arms, same night, same binary (0.6.11), docs given through NEOJAC_CARRIED:
#   base = main 340c8c49 + #281 + #291 (commit 75045fa9 of docs/skills-unified)
#   new  = base + the unified skills edits
# Three apps (Larder web+AI, Planboard command line, Plotkeeper AI agent), three builds per app per arm = 18 builds,
# in three waves of six (one of each app x arm). Before each wave: wait for the usage window if it is over 0.55,
# stop if free disk is under 15 GB. After each wave: delete the builders' downloaded neojac copies.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-15-unified.log
free() { df -g / | tail -1 | awk '{print $4}'; }
usage() { grep -ho '"five_hour":{"utilization":[0-9.]*,"resetsAt":[0-9]*' $R/runs/2026-12-15-unified-*/*/stream.jsonl $R/runs/2026-12-14-cli/*/interview/*.jsonl 2>/dev/null | tail -1; }
gate() {
  U=$(usage); UT=$(echo "$U" | sed 's/.*utilization":\([0-9.]*\).*/\1/'); RS=$(echo "$U" | sed 's/.*resetsAt":\([0-9]*\).*/\1/')
  if [ -n "$RS" ] && [ $(date +%s) -lt $RS ] && python3 -c "import sys; sys.exit(0 if float('${UT:-0}')>0.55 else 1)"; then
    echo "waiting for window reset $RS (utilization $UT) $(date)" >> $L; while [ $(date +%s) -lt $((RS+180)) ]; do /bin/sleep 60; done
  fi
  [ $(free) -lt 28 ] && { echo "disk $(free) GB, stopping $(date)" >> $L; exit 1; }
}
clean() { while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done < <(grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-15-unified-*/*/stream.jsonl | sort -u | grep -v 974061203881); find $R/runs/2026-12-15-unified-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools \) -exec sh -c '[ -z "$(find "$1" -name "*.jac" | head -1)" ] && rm -rf "$1"' _ {} \; ; }
for w in 3; do
  gate
  echo "wave $w start $(date) free $(free) usage $(usage)" >> $L
  for arm in base new; do
    p=$([ $arm = base ] && echo 9400 || echo 9500)
    DOCS=$arm $R/tools/run_build.sh 2026-12-15-unified-$arm larder$w larder $((p+20*w)) > $R/runs/2026-12-15-$arm-larder$w.log 2>&1 &
    DOCS=$arm $R/tools/run_build.sh 2026-12-15-unified-$arm planboard$w planboard > $R/runs/2026-12-15-$arm-planboard$w.log 2>&1 &
    DOCS=$arm $R/tools/run_build.sh 2026-12-15-unified-$arm plotkeeper$w plotkeeper > $R/runs/2026-12-15-$arm-plotkeeper$w.log 2>&1 &
  done
  wait
  clean
  echo "wave $w done $(date) free $(free) usage $(usage)" >> $L
done
echo "all done $(date)" >> $L
