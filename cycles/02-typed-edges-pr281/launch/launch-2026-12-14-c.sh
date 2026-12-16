#!/bin/bash
# StudyGraph on neojac 0.6.11, arm c = released docs + the three PR files with the neutral example (authors, books, topics).
# Three arm c builds and one arm a control (docs as released), all at once.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
[ $(df -g / | tail -1 | awk '{print $4}') -lt 30 ] && { echo "disk under 30 GB, not starting"; exit 1; }
go() { DOCS=$1 $R/tools/run_build.sh 2026-12-14-studygraph-$2 $3 studygraph $4 > $R/runs/2026-12-14-$2-$3.log 2>&1 & }
go c c b1 9000; go c c b2 9020; go a a2 b1 9040; go c c b3 9060; wait
echo "all done $(date)"
