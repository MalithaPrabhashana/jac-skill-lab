#!/usr/bin/env bash
# Scaffold a new area: folders, a findings file, and one template task of each kind.
# Usage: lab/new_area.sh <area>        e.g. lab/new_area.sh plugins
# Then follow docs/adding-an-area.md.
set -euo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
AREA="$1"
A="$LAB/areas/$AREA"
[ -e "$A" ] && { echo "areas/$AREA already exists" >&2; exit 1; }

mkdir -p "$A"/{explore,tuning,heldout,skills}
cp -R "$LAB/lab/templates/explore" "$A/explore/_template"
cp -R "$LAB/lab/templates/task" "$A/tuning/_template"
cat > "$A/findings.md" <<EOF
# Findings: $AREA

Fill this in after the explore batch. One row per stumble seen in transcripts.

| Stumble | Example | Runs (no skill / today's skill) | Cause |
|---|---|---|---|
EOF
cat > "$A/skills/HISTORY.md" <<EOF
# $AREA skill versions

| Version | Words | What changed | Why (which stumbles) | Turns/run on tuning |
|---|---|---|---|---|
EOF
echo "created areas/$AREA. Next: docs/adding-an-area.md"
