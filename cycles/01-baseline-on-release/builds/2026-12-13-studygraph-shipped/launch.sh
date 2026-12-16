#!/bin/bash
# b1 now; b2 and b3 after the subscription window resets at 02:20 on 2026-12-13 (epoch 1797108600).
~/Work/testing-apps/idiom-experiment/tools/run_build.sh 2026-12-13-studygraph-shipped b1 studygraph 8600 &
while [ $(date +%s) -lt 1797108720 ]; do sleep 60; done
~/Work/testing-apps/idiom-experiment/tools/run_build.sh 2026-12-13-studygraph-shipped b2 studygraph 8620 &
sleep 5
~/Work/testing-apps/idiom-experiment/tools/run_build.sh 2026-12-13-studygraph-shipped b3 studygraph 8640 &
wait
