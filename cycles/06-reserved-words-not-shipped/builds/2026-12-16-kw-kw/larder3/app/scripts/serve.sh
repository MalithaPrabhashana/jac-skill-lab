#!/bin/sh
# Starts Larder. Reads only OPENAI_API_KEY from the env file (LARDER_ENV overrides its path).
cd "$(dirname "$0")/.." || exit 1
ENV_FILE="${LARDER_ENV:-~/Work/testing-apps/.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(grep -E '^[[:space:]]*(export[[:space:]]+)?OPENAI_API_KEY=' "$ENV_FILE" | tail -1 | sed -E 's/^[^=]*=//; s/^["'\'']//; s/["'\'']$//')
fi
export OPENAI_API_KEY
NEOJAC="${NEOJAC:-.bin/neojac}"
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:10040}"
exec "$NEOJAC" run larder "$@"
