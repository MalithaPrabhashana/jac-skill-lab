#!/bin/sh
# Run StudyGraph locally. Reads only OPENAI_API_KEY from the env file.
set -e
cd "$(dirname "$0")/.."
ENV_FILE="${STUDYGRAPH_ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(grep -E '^[[:space:]]*(export[[:space:]]+)?OPENAI_API_KEY=' "$ENV_FILE" | head -1 | sed -E 's/^[^=]*=//; s/^["'\'']//; s/["'\'']$//')
fi
export OPENAI_API_KEY
export JAC_WEB_LISTEN="${JAC_WEB_LISTEN:-127.0.0.1:9060}"
exec ./.neojac/bin/neojac run web "$@"
