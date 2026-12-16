#!/usr/bin/env bash
# Starts StudyGraph. The OpenAI key is read from the env file (only OPENAI_API_KEY is taken).
set -euo pipefail
cd "$(dirname "$0")"
ENV_FILE="${STUDYGRAPH_ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
    export OPENAI_API_KEY
fi
export JAC_WEB_LISTEN="${JAC_WEB_LISTEN:-127.0.0.1:9220}"
exec ./bin/neojac run web "$@"
