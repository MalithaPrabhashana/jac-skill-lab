#!/bin/sh
set -eu
cd "$(dirname "$0")"
ENV_FILE="${ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(sed -n 's/^OPENAI_API_KEY=//p' "$ENV_FILE" | tail -1 | tr -d "\"'\r")
    export OPENAI_API_KEY
fi
export JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:8640}"
exec ./tools/neojac run studygraph --release "$@"
