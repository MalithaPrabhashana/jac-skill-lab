#!/bin/sh
set -e
cd "$(dirname "$0")"
NEOJAC="${NEOJAC:-./.tools/neojac}"
ENV_FILE="${LARDER_ENV_FILE:-../../../../../.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"'")"
    export OPENAI_API_KEY
fi
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:9820}"
exec "$NEOJAC" run larder "$@"
