#!/bin/bash
# Interviews of the 12 pages-round builders: turn 1 for all (their own errors and pages), turn 2 for old-docs builders (show the new section).
# Waits for the five-hour window to reset (22:20 12-15); answers saved to runs/<round>/<build>/interview-pages-round.txt
R=~/Work/testing-apps/idiom-experiment; Q=$R/runs/interview-2026-12-16; L=$Q/run.log
while [ $(date +%s) -lt $((1797353400+180)) ]; do /bin/sleep 30; done
ask() { arm=$1; b=$2; f=$3; out=$R/runs/2026-12-16-pages-$arm/$b/interview-pages-round.txt
  { echo "### Q: $(cat $Q/$f)"; $R/tools/interview.sh 2026-12-16-pages-$arm $b "$(cat $Q/$f)"; echo; } >> $out 2>&1; }
echo "turn 1 start $(date)" >> $L
for arm in pages main302; do for b in larder1 larder2 planboard1 planboard2 plotkeeper1 plotkeeper2; do ask $arm $b $arm-$b.q & done; wait; done
echo "turn 2 start $(date)" >> $L
for b in larder1 larder2 planboard1 planboard2 plotkeeper1 plotkeeper2; do ask main302 $b main302-$b.q2 & done; wait
echo "all done $(date)" >> $L
