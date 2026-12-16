#!/bin/bash
cd ~/Work/testing-apps/idiom-experiment
Q="$(cat /private/tmp/claude-501/s/974061203881/scratchpad/q-pages.txt)"
for x in "2026-12-15-unified-new2 larder3" "2026-12-15-unified-new2 plotkeeper1" "2026-12-15-unified-new2 planboard1" "2026-12-15-cuts-base moodlog" "2026-12-15-cuts-new2 focusdesk"; do
  set -- $x
  tools/interview.sh $1 $2 "$Q" > runs/$1/$2/interview-pages.txt 2>&1 &
done
wait
for x in "2026-12-15-unified-new2/larder3" "2026-12-15-unified-new2/plotkeeper1" "2026-12-15-unified-new2/planboard1" "2026-12-15-cuts-base/moodlog" "2026-12-15-cuts-new2/focusdesk"; do echo "$x $(wc -c < runs/$x/interview-pages.txt) $(tail -1 runs/$x/interview-pages.txt)"; done
