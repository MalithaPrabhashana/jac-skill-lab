#!/usr/bin/env bash
# Start (or restart) the dashboard: http://localhost:8800
# Usage: lab/dashboard.sh [stop]
# It is a Jac web app (dashboard/) served from the student image, so it needs no network or
# install. The lab is mounted read-only, except experiments/ (the Stop button writes
# experiments/<exp>/logs/<batch>.stop) and dashboard/ (its build cache). Live runs are read from
# the runs folder.
set -euo pipefail
source "$(dirname "$0")/config.sh"
NAME=jsl-dashboard
PORT="${DASHBOARD_PORT:-8800}"
mkdir -p "$TMP_ROOT/forge-judge"
docker rm -f "$NAME" >/dev/null 2>&1 || true
[ "${1:-}" = stop ] && { echo "dashboard stopped"; exit 0; }

# Times in the UI use the host's offset (the image has no time zone data).
off="$(date +%z)"; sign="${off:0:1}"; [ "$sign" = "+" ] && psign="-" || psign="+"
tz="LOC${psign}${off:1:2}:${off:3:2}"

D="$LAB/dashboard"
docker run -d --name "$NAME" --network bridge --user "$(id -u):$(id -g)" --memory "$CONTAINER_MEMORY" \
  --label jac-skill-lab=dashboard -e TZ="$tz" -e JSL_LAB="$LAB" -e JSL_RUNS="$RUNS_ROOT" \
  -p "127.0.0.1:$PORT:$PORT" -p "127.0.0.1:$((PORT + 1)):$((PORT + 1))" \
  -v "$LAB:$LAB:ro" -v "$LAB/experiments:$LAB/experiments" -v "$D:$D" -v "$RUNS_ROOT:$RUNS_ROOT:ro" -v "$TMP_ROOT/forge-judge:$TMP_ROOT/forge-judge:ro" \
  -w "$D" "$CONTAINER_IMAGE" bash -c "
    [ -d .jac/client ] || cp -R /opt/jsl/webapp-skel/.jac .
    exec jac run --host 0.0.0.0 --port $PORT --api-port $((PORT + 1))" >/dev/null
for _ in $(seq 1 120); do
  curl -s -o /dev/null -m 2 "http://localhost:$PORT" && { echo "dashboard: http://localhost:$PORT"; exit 0; }
  sleep 1
done
echo "dashboard did not answer on :$PORT; logs: docker logs $NAME" >&2; exit 1
