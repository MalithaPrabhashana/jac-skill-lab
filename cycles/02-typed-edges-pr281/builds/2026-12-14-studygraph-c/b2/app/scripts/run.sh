#!/bin/sh
# Builds and starts StudyGraph.
#   ENV_FILE  a .env file to read OPENAI_API_KEY from (default: ./.env); only that key is read.
#   JAC_STUDYGRAPH_LISTEN  address to listen on (default: 127.0.0.1:9020).
# Extra arguments go to `neojac run` (for example --fresh).
set -e
cd "$(dirname "$0")/.."
ENV_FILE="${ENV_FILE:-.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d "\"'")
    export OPENAI_API_KEY
fi
if [ -z "$OPENAI_API_KEY" ]; then
    echo "warning: OPENAI_API_KEY is not set; AI features will show an error" >&2
fi
NEOJAC="${NEOJAC:-neojac}"
if [ -x .tools/neojac ]; then
    NEOJAC=.tools/neojac
fi
JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:9020}"
export JAC_STUDYGRAPH_LISTEN
exec "$NEOJAC" run studygraph "$@"
