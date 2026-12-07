#!/bin/bash
# H3 bigger mixed app: waits for the H2 chain, writes the test through the gate, then the package test.
cd "$(dirname "$0")/../.." || exit 1
while pgrep -f "2026-12-07-ablation/run.sh" >/dev/null; do sleep 60; done
E=2026-12-07-mixed-app T=areas/forge-mixed-app/heldout/mixed-byllm-exam
AREA='{"id": "mixed", "name": "A bigger app that mixes login, saving, sharing and an AI feature (byLLM)", "covered_by": ["jac-webapp", "jac-webapp-auth-pages", "jac-byllm"], "web_visible": true, "example_request": "A small team recipe box: everyone logs in, saves their recipes, can share a recipe with a teammate by username, and can ask the AI to put a recipe in a category and suggest a better title.", "note": "This test checks whether a skill that helped on small AI tests still helps inside a bigger app. Write a bigger app than the playbook usually allows: a good solution is 400 to 700 lines and the checklist has 12 to 16 items. The area items are only the AI capabilities listed below; login, saving and sharing get guard items. Pick a different kind of app from the existing byllm tests."}'
mkdir -p experiments/$E/logs
if [ ! -f $T/judge/area_items ]; then
  python3 lab/write_test.py $E --area "$AREA" --folder $T --kind exam --caps-from areas/forge-byllm/tuning/forge-byllm-practice \
    --budget 30 >> experiments/$E/logs/write_test.log 2>&1 || { echo "test failed its gate or stopped" >> experiments/$E/logs/write_test.log; exit 1; }
fi
python3 lab/package_test.py $E --task $T --setup A=new-all-v3-preload --setup B=forge-2026-12-06-forge-e8-byllm-v3 \
  --runs 8 --par 2 --cap 45 >> experiments/$E/logs/package_test.log 2>&1 &
pt=$!
sleep 5
python3 lab/live_status.py $E --task $T --setup A=new-all-v3-preload --setup B=forge-2026-12-06-forge-e8-byllm-v3 \
  --question "Q1 carries over=B>A" --title "H3 bigger mixed app" --every 120
wait $pt
