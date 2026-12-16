#!/bin/bash
# Ask a finished build's agent one question, on a copy of its session (the build's own session is not touched).
#   tools/interview.sh <round> <name> "<question>"
# The first call makes the copy; later calls continue it. Answers land in runs/<round>/<name>/interview/ .
set -u
ROOT=~/Work/testing-apps/idiom-experiment
CLAUDE=$(ls -d ~/.vscode/extensions/anthropic.claude-code-*/resources/native-binary/claude | sort -V | tail -1)
D=$ROOT/runs/$1/$2; Q=$3; I=$D/interview; mkdir -p "$I"; cd "$D/app" || exit 2
[ -f "$D/docs_version" ] && export NEOJAC_CARRIED="$ROOT/carried/$(cat "$D/docs_version")"
N=$(( $(ls "$I" | grep -c '^turn.*\.jsonl$') + 1 ))
if [ -f "$I/session_id" ]; then FROM=(--resume "$(cat "$I/session_id")"); else FROM=(--resume "$(cat "$D/session_id")" --fork-session); fi
RULES="The build is finished and was already delivered. You are now being interviewed about how it went, to improve the neojac skills and docs. Change no file, in the app or anywhere else, and start no server. Answer from what you actually did and read; when you are not sure, say so instead of guessing. Keep each answer under 300 words unless asked for more."
printf '%s\n' "$Q" > "$I/turn$N.question.txt"
"$CLAUDE" -p "$Q" "${FROM[@]}" --model "${MODEL:-claude-opus-5-5}" --effort medium --setting-sources project \
  --max-turns 25 --append-system-prompt "$RULES" \
  --allowedTools "Bash" "Read" "Glob" "Grep" --disallowedTools "Write" "Edit" "WebSearch" "Agent" "Bash(pkill:*)" "Bash(killall:*)" \
  --output-format stream-json --verbose > "$I/turn$N.jsonl" 2> "$I/turn$N.stderr.txt"
python3 -I - "$I/turn$N.jsonl" "$I" <<'PY'
import json,sys
sid=None;res=None;tools=[]
for l in open(sys.argv[1]):
    try: d=json.loads(l)
    except: continue
    if d.get('type')=='system' and d.get('subtype')=='init': sid=d.get('session_id')
    if d.get('type')=='assistant':
        for b in d['message']['content']:
            if b.get('type')=='tool_use': tools.append(b['name']+': '+str(b['input'].get('command') or b['input'].get('file_path') or b['input'].get('pattern') or '')[:140].replace('\n',' | '))
    if d.get('type')=='result': res=d
if sid: open(sys.argv[2]+'/session_id','w').write(sid)
if tools: print('[tools it used]'); [print('  ',t) for t in tools]
print(res.get('result') if res else 'NO RESULT')
print('\n[cost $%.2f, %d turns]'%(res.get('total_cost_usd',0),res.get('num_turns',0)) if res else '')
PY
