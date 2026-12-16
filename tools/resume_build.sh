#!/bin/bash
# Continue a build that stopped early (usage limit) in its own session, with the same docs, ports and rules.
#   tools/resume_build.sh <round> <name>
set -u
ROOT=~/Work/testing-apps/idiom-experiment
CLAUDE=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
D=$ROOT/runs/$1/$2; cd "$D/app" || exit 2
SID=$(cat "$D/session_id"); PORT=$(cat "$D/port_base" 2>/dev/null || echo "")
export NEOJAC_VERSION=0.6.15 NEOJAC_BROWSE_SESSION="$1-$2"
[ -f "$D/docs_version" ] && export NEOJAC_CARRIED="$ROOT/carried/$(cat "$D/docs_version")"
PORTRULE=""; [ -n "$PORT" ] && PORTRULE=" If you start servers, use ports $PORT to $((PORT+19)) only."
RULES="You are running unattended; nobody can answer questions, so decide and continue. Work only inside $D/app and your scratchpad.$PORTRULE Stop only processes you started yourself, by PID; never kill by name or by port."
N=$(ls "$D" | grep -c '^stream_resume')
date +%s > "$D/resume_start_ts"
/usr/bin/timeout 5400 "$CLAUDE" -p "You stopped because of a usage limit, not because of anything in the app. Continue the build from where you stopped, and finish everything the request asks for." \
  --resume "$SID" --model "${MODEL:-claude-opus-5-5}" --effort medium --setting-sources project \
  --permission-mode acceptEdits --max-turns 400 --append-system-prompt "$RULES" \
  --allowedTools "Bash" "Read" "Write" "Edit" "Glob" "Grep" "Skill" "TaskStop" "ToolSearch" \
  --disallowedTools "Bash(pkill:*)" "Bash(killall:*)" "WebSearch" "Agent" \
  --output-format stream-json --verbose > "$D/stream_resume$N.jsonl" 2> "$D/stderr_resume$N.txt"
echo $? > "$D/exit_code"; date +%s > "$D/end_ts"
T=$(ls ~/.claude/projects/*/"$SID".jsonl 2>/dev/null | head -1); [ -n "$T" ] && cp "$T" "$D/transcript.jsonl"
