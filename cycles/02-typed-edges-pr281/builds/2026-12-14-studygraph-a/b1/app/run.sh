#!/bin/bash
# Builds StudyGraph with neojac 0.6.11 and serves it on http://127.0.0.1:8800.
# Needs OPENAI_API_KEY in the environment, or in the .env file named by ENV_FILE.
set -e
cd "$(dirname "$0")"
NEOJAC=${NEOJAC:-neojac}
ENV_FILE=${ENV_FILE:-~/Work/testing-apps/.env}
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY=$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -1 | cut -d= -f2- | tr -d '"'"'")
fi
if [ -z "$OPENAI_API_KEY" ]; then
    echo "Set OPENAI_API_KEY (or ENV_FILE) first." >&2
    exit 1
fi
export OPENAI_API_KEY
"$NEOJAC" install
"$NEOJAC" build studygraph
export JAC_STUDYGRAPH_LISTEN=${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:8800}
exec ./dist/studygraph-$(uname -s | sed 's/Darwin/macos/;s/Linux/linux/')-$(uname -m | sed 's/arm64/aarch64/')
