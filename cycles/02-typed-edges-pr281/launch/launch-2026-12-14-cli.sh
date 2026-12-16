#!/bin/bash
# Test of the second PR branch docs/cli-graph-gaps with ALL four edits (primer argparse; graph skill backward read,
# membership test, file-backed command-line data under root; E1098 and E2018 wiring cause). Docs set h = f (PR #281) + the four files.
# Two builds each of Larder, Planboard and Plotkeeper.
R=~/Work/testing-apps/idiom-experiment
export NEOJAC_VERSION=0.6.11
echo "start $(date) free $(df -g / | tail -1 | awk '{print $4}')"
for n in 1 2; do
  DOCS=h $R/tools/run_build.sh 2026-12-14-cli larder$n larder $((9300+20*n)) > $R/runs/2026-12-14-cli-larder$n.log 2>&1 &
  DOCS=h $R/tools/run_build.sh 2026-12-14-cli planboard$n planboard > $R/runs/2026-12-14-cli-planboard$n.log 2>&1 &
  DOCS=h $R/tools/run_build.sh 2026-12-14-cli plotkeeper$n plotkeeper > $R/runs/2026-12-14-cli-plotkeeper$n.log 2>&1 &
done
wait
echo "all done $(date) free $(df -g / | tail -1 | awk '{print $4}')"
