#!/bin/sh
# Starts StudyGraph. Reads only OPENAI_API_KEY from the env file (default: ../../../../.env relative to the app).
cd "$(dirname "$0")/.." || exit 1
ENV_FILE="${STUDYGRAPH_ENV_FILE:-~/Work/testing-apps/.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -n1 | cut -d= -f2- | sed -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//")"
fi
export OPENAI_API_KEY
NEOJAC="${NEOJAC:-bin/neojac}"
[ -x "$NEOJAC" ] || NEOJAC=neojac
export JAC_STUDYGRAPH_LISTEN="${JAC_STUDYGRAPH_LISTEN:-127.0.0.1:9001}"
exec "$NEOJAC" run studygraph "$@"
