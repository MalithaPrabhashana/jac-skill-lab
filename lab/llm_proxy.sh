#!/usr/bin/env bash
# Start or stop the model proxy that lets sandboxed apps call one real model and nothing else.
# Usage: lab/llm_proxy.sh start|stop|status
#   start reads the key from LLM_KEY_FILE (a .env-style file outside the repo) as LLM_KEY_VAR.
# Containers join the internal network jsl-llm (no route to the internet) and use
#   OPENAI_API_BASE=http://jsl-llm:8080/v1 with a dummy OPENAI_API_KEY.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
NET=jsl-llm; NAME=jsl-llm
LLM_KEY_FILE="${LLM_KEY_FILE:-$HOME/Work/Jaseci/jac-apps/jacBuilder/.env}"
LLM_KEY_VAR="${LLM_KEY_VAR:-TOGETHER_API_KEY_DEV}"
UPSTREAM_URL="${UPSTREAM_URL:-https://api.together.xyz/v1}"
UPSTREAM_MODEL="${UPSTREAM_MODEL:-zai-org/GLM-5.3-Flash}"
case "${1:-status}" in
  start)
    key="$(grep -E "^$LLM_KEY_VAR=" "$LLM_KEY_FILE" | head -1 | cut -d= -f2- | tr -d "\"' \r")"
    [ -n "$key" ] || { echo "no $LLM_KEY_VAR in $LLM_KEY_FILE" >&2; exit 1; }
    docker network inspect "$NET" >/dev/null 2>&1 || docker network create --internal "$NET" >/dev/null
    docker rm -f "$NAME" >/dev/null 2>&1
    # Two networks: the default bridge to reach the model, the internal one to be reached.
    docker run -d --name "$NAME" --label jac-skill-lab=llm-proxy --restart unless-stopped \
      -e UPSTREAM_URL="$UPSTREAM_URL" -e UPSTREAM_MODEL="$UPSTREAM_MODEL" -e UPSTREAM_KEY="$key" \
      -v "$LAB/lab/llm_proxy/proxy.py:/proxy.py:ro" python:3.12-slim python /proxy.py >/dev/null || exit 1
    docker network connect "$NET" "$NAME" || exit 1
    echo "proxy up: $UPSTREAM_MODEL via $UPSTREAM_URL on network $NET" ;;
  stop) docker rm -f "$NAME" >/dev/null 2>&1; echo "proxy stopped" ;;
  status) docker ps --filter "name=^$NAME$" --format '{{.Names}} {{.Status}}' ;;
esac
