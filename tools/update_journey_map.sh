#!/bin/bash
# Regenerate the journey map after new builds or a new PR.
#   1. A new test app: add its name to APP in tools/journey_data.py and to APPS in report/journey_map.py (with its kind).
#   2. A new PR: add it to PRS in report/journey_map.py, with the skills it changes; add a step to the timeline list there.
#   3. A skill the next app should cover: edit NEXT in report/journey_map.py.
# Then run this script. Output: report/journey-map.png (and .html, .svg).
set -e
R=$(cd "$(dirname "$0")/.." && pwd)
python3 "$R/tools/journey_data.py" > /dev/null
cd "$R/report"
read W H <<< "$(python3 journey_map.py)"
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --window-size=$W,$H --virtual-time-budget=4000 --screenshot="$R/report/journey-map.png" "file://$R/report/journey-map.html" 2>/dev/null
echo "updated $R/report/journey-map.png"
