#!/usr/bin/env bash
# Dev helper: rebuild and restart the server, keeping its PID in $1.
set -euo pipefail
cd "$(dirname "$0")/.."
PIDFILE="$1"; LOG="$2"
if [ -f "$PIDFILE" ]; then kill "$(cat "$PIDFILE")" 2>/dev/null || true; sleep 1; fi
.tools/neojac-0.6.7/neojac build studygraph 2>&1 | grep -v "^    at " | tail -8
scripts/run.sh > "$LOG" 2>&1 &
echo $! > "$PIDFILE"
for i in $(seq 1 90); do grep -q "listening on" "$LOG" && break; sleep 1; done
cat "$LOG"
