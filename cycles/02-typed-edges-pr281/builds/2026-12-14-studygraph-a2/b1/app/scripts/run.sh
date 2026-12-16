#!/bin/sh
# Build and start StudyGraph. The OpenAI key is read from OPENAI_API_KEY, or
# from the OPENAI_API_KEY line of the env file named by STUDYGRAPH_ENV
# (default: the testing-apps .env five directories up). No other key is read.
set -e
cd "$(dirname "$0")/.."
ENV_FILE="${STUDYGRAPH_ENV:-../../../../../.env}"
if [ -z "$OPENAI_API_KEY" ] && [ -f "$ENV_FILE" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$ENV_FILE" | head -n 1 | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//')"
fi
if [ -z "$OPENAI_API_KEY" ]; then
    echo "OPENAI_API_KEY is not set: AI features will show an error until it is." >&2
fi
export OPENAI_API_KEY
export JAC_WEB_LISTEN="${JAC_WEB_LISTEN:-127.0.0.1:9040}"
NEOJAC="${NEOJAC:-./bin/neojac}"
exec "$NEOJAC" run web "$@"
