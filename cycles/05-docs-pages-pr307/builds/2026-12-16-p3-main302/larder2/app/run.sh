#!/bin/sh
# Start Larder with the AI features enabled.
#
#   ./run.sh [path/to/.env]
#
# Only OPENAI_API_KEY is read from the env file; nothing else in it is used.
# NEOJAC (default: the 0.6.11 binary in .tools, else `neojac` on PATH) and
# JAC_LARDER_LISTEN (default 127.0.0.1:9920) may be set to override.
set -eu
cd "$(dirname "$0")"

ENV_FILE="${1:-../../../../../.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(grep '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"' \r")
    export OPENAI_API_KEY
fi
if [ -z "${OPENAI_API_KEY:-}" ]; then
    echo "warning: OPENAI_API_KEY is not set; the AI features will show an error." >&2
fi

if [ -z "${NEOJAC:-}" ]; then
    if [ -x .tools/neojac-0.6.11/neojac ]; then NEOJAC=.tools/neojac-0.6.11/neojac; else NEOJAC=neojac; fi
fi
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:9920}"
exec "$NEOJAC" run larder
