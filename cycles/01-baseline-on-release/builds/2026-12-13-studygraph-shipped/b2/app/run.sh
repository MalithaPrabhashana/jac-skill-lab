#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PWD/.tools/bin:$PATH" NEOJAC_STORE_DIR="$PWD/.tools/store" NEOJAC_UPDATE=off NEOJAC_TELEMETRY=off
ENV_FILE="${STUDYGRAPH_ENV:-~/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(sed -n 's/^OPENAI_API_KEY=//p' "$ENV_FILE" | head -n 1 | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
    export OPENAI_API_KEY
fi
export JAC_WEB_LISTEN="${JAC_WEB_LISTEN:-127.0.0.1:8620}"
exec neojac run web "$@"
