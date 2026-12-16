#!/bin/sh
# Builds and serves Larder. Reads only OPENAI_API_KEY from the env file given
# by LARDER_ENV_FILE (default: the .env five directories above the project).
set -e
cd "$(dirname "$0")/.."
ENV_FILE="${LARDER_ENV_FILE:-$(cd ../../../../.. && pwd)/.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
fi
export OPENAI_API_KEY
NEOJAC="${NEOJAC:-./bin/neojac}"
exec env JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:9320}" "$NEOJAC" run larder "$@"
