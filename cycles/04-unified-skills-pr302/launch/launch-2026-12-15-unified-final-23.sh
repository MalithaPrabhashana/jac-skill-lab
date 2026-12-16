#!/bin/bash
# Waves 2 and 3 of the final-text arm together (6 builds), once wave 1 (3 new2 builds + 3 resumed base builds) has finished.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
L=$R/runs/launch-2026-12-15-unified.log
free() { df -g / | tail -1 | awk '{print $4}'; }
done1() { for d in $R/runs/2026-12-15-unified-new2/{larder1,planboard1,plotkeeper1}; do [ -f $d/exit_code ] || return 1; done
          for b in larder3 planboard3 plotkeeper3; do d=$R/runs/2026-12-15-unified-base/$b; [ $d/end_ts -nt $d/resume_start_ts ] || return 1; done; }
until done1; do /bin/sleep 30; done
grep -hoE "/private/tmp/claude-501/s/[0-9]+/" $R/runs/2026-12-15-unified-*/*/stream*.jsonl | sort -u | grep -v 974061203881 | while read d; do [ -d "$d" ] && find "$d" -type f -size +50M -delete; done
find $R/runs/2026-12-15-unified-* -mindepth 3 -maxdepth 3 -type d \( -name .bin -o -name bin -o -name .neojac -o -name tools -o -name .tools -o -name dist -o -name .jac \) -exec rm -rf {} + 2>/dev/null
F=$(ls -t $R/runs/2026-12-15-unified-*/*/stream*.jsonl | head -1); W=$(grep -ho '"seven_day":{"utilization":[0-9.]*' "$F" | tail -1 | sed 's/.*://')
python3 -c "import sys; sys.exit(0 if float('${W:-0}')>=0.9 else 1)" && { echo "final 2+3: weekly usage $W, stopping $(date)" >> $L; exit 1; }
[ $(free) -lt 24 ] && { echo "final 2+3: disk $(free) GB, stopping $(date)" >> $L; exit 1; }
echo "final waves 2+3 start $(date) free $(free) weekly $W" >> $L
for w in 2 3; do
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 larder$w larder $((9600+20*w)) > $R/runs/2026-12-15-new2-larder$w.log 2>&1 &
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 planboard$w planboard > $R/runs/2026-12-15-new2-planboard$w.log 2>&1 &
  DOCS=new2 $R/tools/run_build.sh 2026-12-15-unified-new2 plotkeeper$w plotkeeper > $R/runs/2026-12-15-new2-plotkeeper$w.log 2>&1 &
done
wait
echo "final all done $(date) free $(free)" >> $L
