#!/usr/bin/env bash
# Runs Larder. Reads only OPENAI_API_KEY from ENV_FILE (default: the testing-apps .env).
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    line="$(grep -E '^[[:space:]]*(export[[:space:]]+)?OPENAI_API_KEY=' "$ENV_FILE" | tail -n 1 || true)"
    value="${line#*=}"
    value="${value%\"}"; value="${value#\"}"; value="${value%\'}"; value="${value#\'}"
    export OPENAI_API_KEY="$value"
fi
NEOJAC="${NEOJAC:-.tools/neojac/neojac}"
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:9420}"
exec "$NEOJAC" run larder "$@"
