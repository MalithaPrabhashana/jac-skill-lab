#!/usr/bin/env bash
# Name-free checks on how a solution uses Jac. Reads only the student's files. Prints one JSON line.
# Usage: lab/jac_static.sh <solution_dir>
# Reported next to the judge's verdict for user-style tasks; nothing here decides pass or fail.
set -uo pipefail
cd "$1" || exit 1
prune=( \( -path ./.jac -o -path ./node_modules -o -path ./dist -o -path ./.claude \) -prune -o )
jacs() { find . "${prune[@]}" -type f -name '*.jac' ! -name grader_tests.jac -print0; }
has() { jacs | xargs -0 grep -qE -- "$1" 2>/dev/null && echo true || echo false; }
count() { jacs | xargs -0 grep -hE -- "$1" 2>/dev/null | wc -l | tr -d ' '; }
other="$(find . "${prune[@]}" -type f \( -name '*.py' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' -o -name '*.ts' -o -name '*.tsx' \) -print | wc -l | tr -d ' ')"
files="$(jacs | tr -cd '\0' | wc -c | tr -d ' ')"
lines="$(jacs | xargs -0 cat 2>/dev/null | wc -l | tr -d ' ')"
jq -nc \
  --argjson nodes "$(count '^[[:space:]]*node[[:space:]]+[A-Za-z_]')" \
  --argjson edges "$(count '^[[:space:]]*edge[[:space:]]+[A-Za-z_]')" \
  --argjson walkers "$(count '^[[:space:]]*walker(:[a-z]+)?[[:space:]]+[A-Za-z_]')" \
  --argjson by_llm "$(count '\)[[:space:]]*(->[^;{]*)?by[[:space:]]+[A-Za-z_]+\(')" \
  --argjson connects "$(has '\+\+>|\+>:')" \
  --argjson real_model "$(has '\bModel\(')" \
  --argjson mock_model "$(has '\bMockLLM\(')" \
  --argjson sql "$(has 'sqlite3|sqlalchemy|\b(INSERT INTO|CREATE TABLE|DELETE FROM)\b|\bSELECT\b.*\bFROM\b')" \
  --argjson hand_http "$(has '\bfetch\(|axios|XMLHttpRequest|\bhttpx\b|\brequests\.|localStorage')" \
  --argjson hand_json "$(has 'json\.loads|JSON\.parse|response_format|tool_calls')" \
  --argjson other_lang_files "$other" --argjson jac_files "$files" --argjson jac_lines "$lines" \
  '{nodes:$nodes, edges:$edges, walkers:$walkers, by_llm:$by_llm, connects:$connects,
    real_model:$real_model, mock_model:$mock_model, sql:$sql, hand_http:$hand_http, hand_json:$hand_json,
    other_lang_files:$other_lang_files, jac_files:$jac_files, jac_lines:$jac_lines}'
