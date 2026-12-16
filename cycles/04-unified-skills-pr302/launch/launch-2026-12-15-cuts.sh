#!/bin/bash
# Test of the two cuts the PR has not yet tested: npm details (using-npm-packages step 3) and desktop installer details (building-an-app).
# Moodlog (npm-heavy web app) and Focusdesk (desktop app), one build each with the docs before the PR (base) and with the PR (new2). All four at once.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
echo "start $(date) free $(df -g / | tail -1 | awk '{print $4}')"
DOCS=base $R/tools/run_build.sh 2026-12-15-cuts-base moodlog moodlog 9700 > $R/runs/2026-12-15-cuts-base-moodlog.log 2>&1 &
DOCS=new2 $R/tools/run_build.sh 2026-12-15-cuts-new2 moodlog moodlog 9720 > $R/runs/2026-12-15-cuts-new2-moodlog.log 2>&1 &
DOCS=base $R/tools/run_build.sh 2026-12-15-cuts-base focusdesk focusdesk 9740 > $R/runs/2026-12-15-cuts-base-focusdesk.log 2>&1 &
DOCS=new2 $R/tools/run_build.sh 2026-12-15-cuts-new2 focusdesk focusdesk 9760 > $R/runs/2026-12-15-cuts-new2-focusdesk.log 2>&1 &
wait
echo "all done $(date) free $(df -g / | tail -1 | awk '{print $4}')"
