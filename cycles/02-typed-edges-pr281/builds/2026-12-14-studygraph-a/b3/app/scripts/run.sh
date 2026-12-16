#!/usr/bin/env bash
# Start StudyGraph. Reads OPENAI_API_KEY from the environment, or from ENV_FILE (default ../../../../../.env).
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-$(cd ../../../../.. && pwd)/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
  OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
  export OPENAI_API_KEY
fi
NEOJAC="${NEOJAC:-./.tools/neojac}"
export JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:8840}"
exec "$NEOJAC" run studygraph "$@"
