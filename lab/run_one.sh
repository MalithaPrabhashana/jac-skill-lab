#!/usr/bin/env bash
# One student run: fresh folder outside the repo, the arm's skills only, headless Claude Code, then grade.
# Keeps result.json, the gzipped transcript and the final code in experiments/<exp>/results/<batch>/.
# Usage: lab/run_one.sh <experiment> <batch> <task_path> <arm> <run_number>
#   lab/run_one.sh 2026-11-16-graph-byllm smoke areas/graph/tuning/graph-01-reachable-friends none 1
set -uo pipefail
EXP="$1"; BATCH="$2"; TASK_PATH="${3%/}"; ARM_NAME="$4"; RUN_N="$5"
source "$(dirname "$0")/config.sh"
source "$LAB/lab/student.sh"

TASK="$LAB/$TASK_PATH"
ARM_FILE="$LAB/arms/$ARM_NAME.arm"
[ -f "$TASK/prompt.md" ] || { echo "no task at $TASK_PATH" >&2; exit 2; }
[ -f "$ARM_FILE" ] || { echo "no arm $ARM_NAME" >&2; exit 2; }
# areas/<area>/<kind>/<task>
AREA="$(echo "$TASK_PATH" | cut -d/ -f2)"; KIND="$(echo "$TASK_PATH" | cut -d/ -f3)"; TASK_NAME="$(basename "$TASK_PATH")"

# Stop requested (dashboard's Stop button, or: touch experiments/<exp>/logs/<batch>.stop):
# start no new run; runs already going finish.
if [ -f "$LAB/experiments/$EXP/logs/$BATCH.stop" ]; then
  jq -nc --arg t "$TASK_NAME" --arg a "$ARM_NAME" --argjson r "$RUN_N" '{skipped:"stopped", task:$t, arm:$a, run:$r}'
  exit 6
fi

# Budget guard: everything already spent in this experiment counts, discarded runs included.
if [ -n "$BUDGET_USD" ]; then
  spent="$("$LAB/lab/spend.sh" "$EXP" --total)"
  if awk -v s="$spent" -v b="$BUDGET_USD" 'BEGIN {exit !(s >= b)}'; then
    jq -nc --arg t "$TASK_NAME" --arg a "$ARM_NAME" --argjson r "$RUN_N" --argjson s "$spent" \
      '{skipped:"budget", task:$t, arm:$a, run:$r, spent:$s}'
    exit 4
  fi
fi

# An area may need longer runs (web apps): areas/<area>/agent_timeout holds seconds.
[ -f "$LAB/areas/$AREA/agent_timeout" ] && AGENT_TIMEOUT="$(tr -dc 0-9 < "$LAB/areas/$AREA/agent_timeout")"
# A single large task may need more (stress tasks): <task>/agent_timeout wins over the area's.
[ -f "$TASK/agent_timeout" ] && AGENT_TIMEOUT="$(tr -dc 0-9 < "$TASK/agent_timeout")"

RUN_NAME="${TASK_NAME}__${ARM_NAME}__r${RUN_N}"
RUN_DIR="$RUNS_ROOT/$EXP/$BATCH/$RUN_NAME"
WORK="$RUN_DIR/work"
rm -rf "$RUN_DIR"
mkdir -p "$WORK"
[ -d "$TASK/starter" ] && cp -R "$TASK/starter/." "$WORK/"
install_arm "$ARM_FILE" "$WORK"

cd "$WORK"
prepare_student_env || { echo "could not start the student sandbox ($SANDBOX)" >&2; exit 5; }
T="$RUN_DIR/transcript.jsonl"
start=$(date +%s)
student_claude "$(cat "$TASK/prompt.md")" "$T" "$RUN_DIR/stderr.log"
agent_rc=$?
finish_student_env
duration=$(( $(date +%s) - start ))

grade="$("$LAB/lab/grade.sh" "$WORK" "$TASK")"

# Tasks with a user-style prompt have no contract to test; a judge agent uses the app instead.
judge='null'
if [ -f "$TASK/judge/checklist.md" ]; then
  judge="$("$LAB/lab/judge.sh" "$WORK" "$TASK/judge/checklist.md" "$RUN_DIR/judge" 2>/dev/null | tail -1)"
  echo "$judge" | jq -e . >/dev/null 2>&1 || judge='null'
fi

jac_use="$("$LAB/lab/jac_static.sh" "$WORK" 2>/dev/null | tail -1)"; echo "$jac_use" | jq -e . >/dev/null 2>&1 || jac_use='null'

final="$(grep '"type":"result"' "$T" | tail -1)"; [ -n "$final" ] || final='{}'
init="$(grep '"subtype":"init"' "$T" | head -1)"; [ -n "$init" ] || init='{}'
skills_loaded="$(jq -c 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="Skill") | .input.skill' "$T" 2>/dev/null | jq -sc 'unique')"
skills_visible="$(echo "$init" | jq -c '[.skills[]? // empty] | map(if type=="object" then .name else . end)' 2>/dev/null || echo '[]')"
# A run cut off by the timeout has no final result line, so its turn count is unknown.
# Record the tool calls made before the cutoff as a lower bound instead of a misleading 0.
tool_calls="$(jq -c 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use")' "$T" 2>/dev/null | wc -l | tr -d ' ')"
stumbles="$("$LAB/lab/stumbles.py" "$T" 2>"$RUN_DIR/stumbles.err")"; [ -n "$stumbles" ] || stumbles='{}'

jq -nc \
  --arg exp "$EXP" --arg batch "$BATCH" --arg task "$TASK_NAME" --arg task_path "$TASK_PATH" \
  --arg area "$AREA" --arg kind "$KIND" --arg arm "$ARM_NAME" --argjson run "$RUN_N" \
  --argjson grade "$grade" --argjson judge "$judge" --argjson jac_use "$jac_use" --argjson final "$final" --argjson init "$init" \
  --argjson skills_loaded "${skills_loaded:-[]}" --argjson skills_visible "${skills_visible:-[]}" \
  --argjson stumbles "$stumbles" --argjson tool_calls "${tool_calls:-0}" \
  --argjson agent_rc "$agent_rc" --argjson duration "$duration" \
  --arg jac "$("$JAC_BIN" --version 2>/dev/null | tail -1)" \
  --arg cc "$(claude --version 2>/dev/null)" --arg sandbox "$SANDBOX" --arg net "$SANDBOX_NET" \
  '{experiment:$exp, batch:$batch, area:$area, kind:$kind, task:$task, task_path:$task_path, arm:$arm, run:$run}
   + $grade + {
     agent_timed_out: ($agent_rc==124), agent_rc:$agent_rc, duration_s:$duration,
     turns: $final.num_turns, tool_calls:$tool_calls, cost_usd: $final.total_cost_usd,
     input_tokens: $final.usage.input_tokens, output_tokens: $final.usage.output_tokens,
     cache_read_tokens: $final.usage.cache_read_input_tokens,
     cache_write_tokens: $final.usage.cache_creation_input_tokens,
     skills_visible:$skills_visible, skills_loaded:$skills_loaded,
     used_jac_guide: (($stumbles.guide_attempts // 0) > 0),
     stumbles:$stumbles, model: $init.model, jac:$jac, claude_code:$cc, sandbox:$sandbox, sandbox_net:$net, judge:$judge, jac_use:$jac_use}' > "$RUN_DIR/result.json"

# /tmp gets cleared; keep the evidence in the repo. Transcripts are gzipped to keep git small.
KEEP="$LAB/experiments/$EXP/results/$BATCH/$RUN_NAME"
rm -rf "$KEEP"; mkdir -p "$KEEP"
cp "$RUN_DIR/result.json" "$KEEP/"
gzip -c "$T" > "$KEEP/transcript.jsonl.gz"
[ -s "$RUN_DIR/stderr.log" ] && cp "$RUN_DIR/stderr.log" "$KEEP/"
[ -f "$RUN_DIR/judge/transcript.jsonl" ] && gzip -c "$RUN_DIR/judge/transcript.jsonl" > "$KEEP/judge-transcript.jsonl.gz"
rsync -a --exclude '.jac' --exclude '.claude' "$WORK/" "$KEEP/final/"

jq -c '{task,arm,run,pass,tests_passed,tests_total,turns,agent_timed_out,skills_loaded}' "$RUN_DIR/result.json"
