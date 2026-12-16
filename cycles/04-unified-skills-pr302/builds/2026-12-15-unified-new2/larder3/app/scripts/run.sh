#!/usr/bin/env bash
# Runs Larder with OPENAI_API_KEY taken from the .env file named by LARDER_ENV (only that key).
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${LARDER_ENV:-../../../../../.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^[[:space:]]*(export[[:space:]]+)?OPENAI_API_KEY=' "$ENV_FILE" | tail -1 | sed -E 's/^[[:space:]]*(export[[:space:]]+)?OPENAI_API_KEY=//; s/^["'\'']//; s/["'\'']$//')"
    export OPENAI_API_KEY
fi
NEOJAC="${NEOJAC:-.tools/neojac-0.6.11/neojac}"
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:9660}"
exec "$NEOJAC" run larder "$@"
