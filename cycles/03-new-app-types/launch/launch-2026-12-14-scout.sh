#!/bin/bash
# Scouting round: one build each of three app types on neojac 0.6.11, docs = released + PR #281 as pushed (946e2423), set f.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
echo "start $(date) free $(df -g / | tail -1 | awk '{print $4}')"
DOCS=f $R/tools/run_build.sh 2026-12-14-scout larder larder 9300 > $R/runs/2026-12-14-scout-larder.log 2>&1 &
DOCS=f $R/tools/run_build.sh 2026-12-14-scout planboard planboard > $R/runs/2026-12-14-scout-planboard.log 2>&1 &
DOCS=f $R/tools/run_build.sh 2026-12-14-scout plotkeeper plotkeeper > $R/runs/2026-12-14-scout-plotkeeper.log 2>&1 &
wait
echo "all done $(date) free $(df -g / | tail -1 | awk '{print $4}')"
