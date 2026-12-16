#!/bin/bash
# Run one unattended build of a test app in a fresh folder with a fresh Claude session.
#   tools/run_build.sh <round> <name> <app> [port_base]     e.g. 2026-12-12-planboard-shipped b1 planboard
# Give a port base for an app that starts servers; the build may use that port and the next 19.
# MODEL=<model> picks the builder model (default claude-opus-5-5); it is saved in the build folder.
# Everything for the build lands in runs/<round>/<name>/ . The agent downloads neojac itself.
set -u
ROOT=~/Work/testing-apps/idiom-experiment
CLAUDE=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
ROUND=$1; NAME=$2; APP=$3; PORT=${4:-}; VER=${NEOJAC_VERSION:-0.6.7}
D=$ROOT/runs/$ROUND/$NAME
mkdir -p "$D/app" && cd "$D/app" && git init -q 2>/dev/null
python3 -I - "$ROOT/apps/$APP/REQUEST.md" "$VER" "$D/app" > "$D/request.txt" <<'PY'
import re,sys
t=open(sys.argv[1]).read()
row=[c.strip() for c in re.search(r'\n\|---\|---\|\n\|(.*)\|\n',t).group(1).split(' | ')]
body=re.search(r'## Text\n\n```\n(.*)```',t,re.S).group(1)
setup=row[1].replace('<version>',sys.argv[2]).replace('<folder>',sys.argv[3])
print(body.replace('{FIRST_LINE}',row[0]).replace('{SETUP_LINE}',setup).strip())
PY
SID=$(uuidgen | tr 'A-Z' 'a-z'); echo "$SID" > "$D/session_id"
PORTRULE=""; [ -n "$PORT" ] && PORTRULE=" If you start servers, use ports $PORT to $((PORT+19)) only." && echo "$PORT" > "$D/port_base"
export NEOJAC_BROWSE_SESSION="$ROUND-$NAME"
# DOCS=v1 makes neojac read docs and skills from carried/v1 instead of its own; the shipped copy is untouched.
[ -n "${DOCS:-}" ] && { [ -d "$ROOT/carried/$DOCS/docs" ] || { echo "no carried/$DOCS"; exit 2; }; export NEOJAC_CARRIED="$ROOT/carried/$DOCS"; echo "$DOCS" > "$D/docs_version"; }
RULES="You are running unattended; nobody can answer questions, so decide and continue. Work only inside $D/app and your scratchpad.$PORTRULE Stop only processes you started yourself, by PID; never kill by name or by port. Read neojac's skills and docs with `neojac skills` and `neojac docs`, not from GitHub or the web."
echo "${MODEL:-claude-opus-5-5}" > "$D/model"
date +%s > "$D/start_ts"
/usr/bin/timeout 5400 "$CLAUDE" -p "$(cat "$D/request.txt")" \
  --model "${MODEL:-claude-opus-5-5}" --effort medium --session-id "$SID" --setting-sources project \
  --permission-mode acceptEdits --max-turns 400 \
  --append-system-prompt "$RULES" \
  --allowedTools "Bash" "Read" "Write" "Edit" "Glob" "Grep" "Skill" "TaskStop" "ToolSearch" \
  --disallowedTools "Bash(pkill:*)" "Bash(killall:*)" "WebSearch" "Agent" \
  --output-format stream-json --verbose > "$D/stream.jsonl" 2> "$D/stderr.txt"
echo $? > "$D/exit_code"; date +%s > "$D/end_ts"
T=$(ls ~/.claude/projects/*/"$SID".jsonl 2>/dev/null | head -1); [ -n "$T" ] && cp "$T" "$D/transcript.jsonl"
echo "$NAME done exit $(cat "$D/exit_code") in $(( ($(cat "$D/end_ts") - $(cat "$D/start_ts")) / 60 )) min"
