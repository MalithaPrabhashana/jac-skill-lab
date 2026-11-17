#!/usr/bin/env bash
# Student spend so far in one experiment, from every result.json (discarded runs included).
# Usage: lab/spend.sh <experiment> [--total]
#   prints runs and dollars per batch, or with --total only the dollar total
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
R="$LAB/experiments/$1/results"
files="$(find "$R" -name result.json 2>/dev/null)"
if [ "${2:-}" = "--total" ]; then
  [ -z "$files" ] && { echo 0; exit 0; }
  echo "$files" | xargs cat | jq -s '[.[].cost_usd // 0] | add // 0'
  exit 0
fi
[ -z "$files" ] && { echo "no runs yet"; exit 0; }
echo "$files" | while read -r f; do
  b="${f#"$R"/}"; b="${b%%/*}"; jq -r --arg b "$b" '"\($b) \(.cost_usd // 0)"' "$f"
done | awk '{n[$1]++; c[$1]+=$2; N++; C+=$2}
  END {for (b in n) printf "%-24s %4d runs  $%7.2f\n", b, n[b], c[b]; printf "%-24s %4d runs  $%7.2f\n", "TOTAL", N, C}'
