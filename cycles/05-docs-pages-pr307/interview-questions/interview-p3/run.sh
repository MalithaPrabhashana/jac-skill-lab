#!/bin/bash
R=~/Work/testing-apps/idiom-experiment; Q=$R/runs/interview-p3; L=$Q/run.log
ask() { b=$1; out=$R/runs/2026-12-16-p3-pages2/$b/interview-p3.txt; { echo "### Q: $(cat $Q/$b.q)"; $R/tools/interview.sh 2026-12-16-p3-pages2 $b "$(cat $Q/$b.q)"; echo; } >> $out 2>&1; }
echo "start $(date)" >> $L
for b in planboard1 plotkeeper1 planboard2 plotkeeper2 receiptbox1 receiptbox2 larder1 larder2; do ask $b & done; wait
echo "done $(date)" >> $L
