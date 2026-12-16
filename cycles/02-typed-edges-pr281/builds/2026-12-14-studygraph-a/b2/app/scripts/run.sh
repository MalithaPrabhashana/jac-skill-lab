#!/usr/bin/env bash
# Starts StudyGraph on 127.0.0.1:${PORT:-8820} with the OpenAI key taken from ENV_FILE.
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"'")"
    export OPENAI_API_KEY
fi
NEOJAC="${NEOJAC:-./.tools/neojac}"
export JAC_STUDYGRAPH_LISTEN="127.0.0.1:${PORT:-8820}"
exec "$NEOJAC" run studygraph "$@"
