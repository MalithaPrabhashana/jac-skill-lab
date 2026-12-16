#!/usr/bin/env bash
# Builds and starts StudyGraph. Loads only OPENAI_API_KEY from the env file (default ~/Work/testing-apps/.env).
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${STUDYGRAPH_ENV_FILE:-$HOME/Work/testing-apps/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
  OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
fi
export OPENAI_API_KEY
export JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:8720}"
NEOJAC="${NEOJAC:-.tools/neojac-0.6.7/neojac}"
exec "$NEOJAC" run studygraph "$@"
