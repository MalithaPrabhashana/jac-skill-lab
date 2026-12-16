#!/bin/bash
R=~/Work/testing-apps/idiom-experiment; Q=$R/runs/interview-2026-12-16; L=$Q/run2.log
ask() { arm=$1; b=$2; f=$3; out=$R/runs/2026-12-16-pages-$arm/$b/interview-pages-round.txt
  { echo "### Q: $(cat $Q/$f)"; $R/tools/interview.sh 2026-12-16-pages-$arm $b "$(cat $Q/$f)"; echo; } >> $out 2>&1; }
echo "start $(date)" >> $L
ask pages receiptbox1 r2-pages-receiptbox1.q & ask pages receiptbox2 r2-pages-receiptbox2.q & ask pages larder3 r2-pages-larder3.q & ask pages planboard3 r2-pages-planboard3.q &
ask main302 receiptbox1 r2-main302-receiptbox1.q & ask main302 receiptbox2 r2-main302-receiptbox2.q & wait
ask main302 receiptbox1 r2-main302-receiptbox1.q2 & ask main302 receiptbox2 r2-main302-receiptbox2.q2 & wait
echo "done $(date)" >> $L
