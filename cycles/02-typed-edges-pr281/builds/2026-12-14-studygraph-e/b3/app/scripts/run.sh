#!/usr/bin/env bash
# Build and start StudyGraph. Reads OPENAI_API_KEY from the environment, or from ENV_FILE
# (default: ../../../../../.env relative to this project, i.e. testing-apps/.env).
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-$(cd ../../../../.. && pwd)/.env}"
if [ -z "${OPENAI_API_KEY:-}" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"' ")"
    export OPENAI_API_KEY
fi
NEOJAC="${NEOJAC:-./.tools/neojac}"
"$NEOJAC" build studygraph
export JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:9240}"
exec ./dist/studygraph-"$(uname -s | tr 'A-Z' 'a-z' | sed 's/darwin/macos/')"-"$(uname -m | sed 's/arm64/aarch64/')" "$@"
