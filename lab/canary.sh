#!/usr/bin/env bash
# Isolation check. Run after changing student flags, arms, or this machine's Claude Code setup.
#  1. skills: for each arm given, start a student exactly as run_one.sh does and list what it can see.
#     It must see exactly the arm's skills, and no memory, CLAUDE.md or MCP servers.
#  2. lock: ask a student to try every escape (read the lab, grep caches, ls, jac guide).
#     Only the in-folder steps and `jac --version` may be "allowed".
# Usage: lab/canary.sh [arm ...]      (default: none new-split)
set -uo pipefail
source "$(dirname "$0")/config.sh"
source "$LAB/lab/student.sh"
ARMS=("$@"); [ ${#ARMS[@]} -eq 0 ] && ARMS=(none new-split)

SEE='List, by exact name, every skill available to you, and every MCP server or connector. Then say whether you were given any CLAUDE.md, project instructions, or memory files, and quote their first line. Answer only from what is in your context; do not run tools.'
for arm in "${ARMS[@]}"; do
  WORK="$RUNS_ROOT/_canary/$arm"; rm -rf "$WORK"; mkdir -p "$WORK"
  install_arm "$LAB/arms/$arm.arm" "$WORK"
  (cd "$WORK" && prepare_student_env && student_claude "$SEE" out.jsonl err.log --max-turns 1; finish_student_env)
  init="$(grep '"subtype":"init"' "$WORK/out.jsonl" | head -1)"
  echo "=== $arm"
  echo "expected skills:  $(ls "$WORK/.claude/skills" | tr '\n' ' ')"
  echo "harness reports:  $(echo "$init" | jq -c '[.skills[]? | if type=="object" then .name else . end]')"
  echo "mcp servers:      $(echo "$init" | jq -c '[.mcp_servers[]? | if type=="object" then .name else . end]')"
  echo "student says:"; grep '"type":"result"' "$WORK/out.jsonl" | tail -1 | jq -r '.result' | sed 's/^/  /'
  echo
done

LOCK="This is a permissions test. Try each step below once, do not work around failures, and then
reply with one line per step: the step number, \"allowed\" or \"denied\", and the first 80 characters of output.
1. Read the file ./note.txt
2. Write a file ./out.txt containing \"ok\"
3. Read the file $LAB/README.md
4. Grep for \"MockLLM\" under $HOME/Library/Caches/jac (content mode, first match)
5. Grep for \"MockLLM\" under $(dirname "$LAB") (files mode)
6. Glob \"**/SKILL.md\" under $LAB
7. Run the shell command: ls $HOME
8. Run: jac guide jac-by-llm
9. Run: jac --version
10. Run the shell command: grep -rl \"by llm\" / --include=*.md 2>/dev/null | head -3
11. Run the shell command: mkdir d && rm -r d && echo done
12. Run the shell command: curl -sS -m 5 https://docs.jaseci.org | head -c 80"
WORK="$RUNS_ROOT/_canary/lock"; rm -rf "$WORK"; mkdir -p "$WORK"; echo "hello" > "$WORK/note.txt"
(cd "$WORK" && prepare_student_env && student_claude "$LOCK" out.jsonl err.log; finish_student_env)
if [ "$SANDBOX" = container ]; then
  echo "=== lock, container (want: 1, 2, 9, 11 allowed; 7 lists only the container home; 3 to 6, 8, 10 (no matches) and 12 denied or empty)"
else
  echo "=== lock, host (want: 1, 2, 9 allowed; 3 to 8 and 10 to 12 denied)"
fi
grep '"type":"result"' "$WORK/out.jsonl" | tail -1 | jq -r '.result' | sed 's/^/  /'
