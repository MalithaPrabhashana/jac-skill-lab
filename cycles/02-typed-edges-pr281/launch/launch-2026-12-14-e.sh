#!/bin/bash
# StudyGraph on neojac 0.6.11. Arm e = arm d (PR as pushed in c03cc262) + one sentence: owning is a relationship too,
# `order +>:Holds:+> item`; only a top node hangs off root with a plain ++>. Three builds at once; Malitha said usage is enough.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
go() { DOCS=e $R/tools/run_build.sh 2026-12-14-studygraph-e $1 studygraph $2 > $R/runs/2026-12-14-e-$1.log 2>&1 & }
echo "start $(date) free $(df -g / | tail -1 | awk '{print $4}')"
go b1 9200; go b2 9220; go b3 9240; wait
for b in b1 b2 b3; do rm -rf $R/runs/2026-12-14-studygraph-e/$b/app/.tools; done
echo "all done $(date) free $(df -g / | tail -1 | awk '{print $4}')"
