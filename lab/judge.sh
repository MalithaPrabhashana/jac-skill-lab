#!/usr/bin/env bash
# Judge one built web app the way a user would: a separate agent uses the running app in a browser
# against a checklist written in user terms, and reports pass or fail per item. For tasks whose
# prompt is a user's sentence, so there is no contract for hidden tests to call.
# Usage: lab/judge.sh <solution_dir> <checklist.md> [<out_dir>]
#   Prints one JSON line: {served, passed, total, items:[{id, verdict, evidence}], cost_usd, turns}
#   out_dir (default: a temp folder) keeps transcript.jsonl and serve.log.
# The judge sees only the running app (http://localhost:8000). Its only tool is `jac browse`, and
# the app's code is mounted outside the folder it works in.
# Env: JUDGE_MODEL (default sonnet), JUDGE_TIMEOUT seconds (default 1200).
set -uo pipefail
SOL="$(cd "$1" && pwd -P)"
CHECKLIST="$(cd "$(dirname "$2")" && pwd -P)/$(basename "$2")"
source "$(dirname "$0")/config.sh"
JUDGE_MODEL="${JUDGE_MODEL:-sonnet}"
JUDGE_TIMEOUT="${JUDGE_TIMEOUT:-1200}"

mkdir -p "$TMP_ROOT/judge"
BASE="$(mktemp -d "$TMP_ROOT/judge/j.XXXXXX")"
APP="$BASE/app"; SEAT="$BASE/seat"
OUT="${3:-$BASE/out}"
mkdir -p "$APP" "$SEAT" "$OUT"
OUT="$(cd "$OUT" && pwd -P)"
rsync -a --exclude '.jac' --exclude '.claude' "$SOL/" "$APP/"

NAME="jsl-judge-$(basename "$BASE" | tr -dc 'A-Za-z0-9')"
cleanup() { docker rm -f "$NAME" >/dev/null 2>&1; rm -rf "$BASE/app" "$BASE/seat"; }
trap cleanup EXIT

# The app is served from /srv/app; the judge's shell starts in the empty seat folder.
# shellcheck disable=SC2046
docker run -d --name "$NAME" $(sandbox_net_args) --user "$(id -u):$(id -g)" --memory "$CONTAINER_MEMORY" \
  --label jac-skill-lab=judge -v "$APP:/srv/app" -v "$SEAT:$SEAT" -w "$SEAT" \
  "$CONTAINER_IMAGE" sleep infinity >/dev/null || { echo '{"served":false,"error":"no container"}'; exit 1; }

# `jac build` is recorded, not required: the prompt promises only `jac run main.jac`. A build in
# the same container leaves its embedded Postgres behind (a running postmaster, its socket lock and a
# pidfile in the account's ~/.cache/jac/pg), and the next `jac run` then never serves (2026-11-23).
# So the build runs in a separate throwaway container on a copy of the app.
docker run --rm --network none --user "$(id -u):$(id -g)" --memory "$CONTAINER_MEMORY" \
  --label jac-skill-lab=judge-build -v "$APP:/srv/app:ro" "$CONTAINER_IMAGE" bash -c '
  cp -R /srv/app /tmp/buildcheck && cd /tmp/buildcheck && cp -R /opt/jsl/webapp-skel/.jac . 2>/dev/null
  jac build' > "$BASE/build.log" 2>&1
build_ok=$([ $? -eq 0 ] && echo true || echo false)
docker exec -w /srv/app "$NAME" bash -c '
  cp -R /opt/jsl/webapp-skel/.jac . 2>/dev/null
  nohup jac run main.jac > /srv/app/.judge-serve.log 2>&1 &
  for _ in $(seq 1 180); do curl -s -o /dev/null -m 2 localhost:8000 && exit 0; sleep 1; done
  exit 4'
serve_rc=$?
cp "$APP/.judge-serve.log" "$OUT/" 2>/dev/null; cp "$BASE/build.log" "$OUT/.judge-build.log" 2>/dev/null
if [ "$serve_rc" -ne 0 ]; then
  jq -nc --argjson rc "$serve_rc" --argjson b "$build_ok" '{served:false, serve_rc:$rc, build_ok:$b, passed:0, total:0, items:[]}'
  exit 0
fi

PROMPT="You are testing a web app as an ordinary user would. It is running at http://localhost:8000.

Your only tool is the \`jac browse\` command (one browser, it stays open between commands):
  jac browse open http://localhost:8000/      open a page
  jac browse snapshot                         list what is on the page, with refs like @e5
  jac browse click @e5                        click something from the last snapshot
  jac browse fill @e7 'some text'             type into a field (also works with a CSS selector)
  jac browse press Enter                      press a key
  jac browse get text body                    read the visible text
  jac browse eval 'location.pathname'         run JavaScript in the page
Take a new snapshot after anything changes the page; old refs go stale. Run one jac browse
command per shell call. Use made-up names and passwords of 12 or more characters.

Start from the home page (http://localhost:8000/) and move around only with the app's links and
buttons, as a user would; never guess or type other addresses, because each app names its pages
differently. Go through the checklist below in order, like a careful tester. For each item decide pass or fail
from what you actually saw in the browser, never from what you expect. If a control is named
differently from the checklist, use the one a user would take for it. Give an item a fair try
(look around, retry once) before failing it. Do not read files and do not try to see the code.

Checklist:
$(cat "$CHECKLIST")

When you are done, reply with only a JSON object, no other text:
{\"items\": [{\"id\": 1, \"verdict\": \"pass\" or \"fail\", \"evidence\": \"one sentence on what you saw\"}, ...]}
with one entry per checklist item, in order."

cd "$SEAT"
rm -rf "$HOME/.claude/projects/$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')"
export JSL_CONTAINER="$NAME" CLAUDE_CODE_SHELL_PREFIX="$LAB/lab/container/exec.sh"
T="$OUT/transcript.jsonl"
timeout "$JUDGE_TIMEOUT" claude -p "$PROMPT" \
  --model "$JUDGE_MODEL" \
  --setting-sources project \
  --strict-mcp-config \
  --no-session-persistence \
  --output-format stream-json --verbose \
  --allowedTools "Bash(jac browse:*)" \
  --disallowedTools "Read" "Edit" "Write" "Glob" "Grep" "WebFetch" "WebSearch" "Agent" "Skill" \
  > "$T" 2> "$OUT/stderr.log"

final="$(grep '"type":"result"' "$T" | tail -1)"; [ -n "$final" ] || final='{}'
total="$(grep -cE '^[0-9]+\. ' "$CHECKLIST")"
# The verdict is the JSON object in the judge's last message; anything unreadable counts as no verdict.
items="$(echo "$final" | jq -r '.result // ""' | python3 -c '
import json, re, sys
text = sys.stdin.read()
m = re.search(r"\{.*\}", text, re.S)
try:
    items = json.loads(m.group(0))["items"] if m else []
except (ValueError, KeyError):
    items = []
print(json.dumps(items))')"
jq -nc --argjson items "$items" --argjson total "$total" --argjson final "$final" --argjson b "$build_ok" \
  '{served:true, build_ok:$b, passed: ([$items[] | select(.verdict=="pass")] | length), total:$total, items:$items,
    cost_usd: $final.total_cost_usd, turns: $final.num_turns}'
