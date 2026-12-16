#!/bin/bash
R=/private/tmp/claude-501/s/974061203881/scratchpad/neojac-look
for v in a b; do
  ( cd $R/$v && claude -p "$(cat $R/prompt.txt)" --model sonnet --setting-sources project --max-turns 150 \
      --output-format stream-json --verbose \
      --allowedTools "Read" "Edit" "Write" "Glob" "Grep" "Skill" "Bash(neojac:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(grep:*)" "Bash(mkdir:*)" "Bash(./*)" "Bash(echo:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(wc:*)" "Bash(pwd)" "Bash(cd:*)" \
      --disallowedTools "WebFetch" "WebSearch" "Agent" \
      > $R/out/$v.jsonl 2> $R/out/$v.err ) &
done
wait
echo done
