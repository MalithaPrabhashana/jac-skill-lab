#!/bin/sh
# Build and start Larder. Data is kept in ./data (not in .jac/, which is a build cache).
# The AI features read OPENAI_API_KEY from the environment, or from the .env file named by LARDER_ENV.
cd "$(dirname "$0")"
NEOJAC="${NEOJAC:-neojac}"
if [ -z "$OPENAI_API_KEY" ] && [ -n "$LARDER_ENV" ] && [ -f "$LARDER_ENV" ]; then
    OPENAI_API_KEY="$(grep -E '^OPENAI_API_KEY=' "$LARDER_ENV" | head -1 | cut -d= -f2- | tr -d '"'"'"'')"
    export OPENAI_API_KEY
fi
mkdir -p data
export JAC_LARDER_DATA="$PWD/data"
export JAC_LARDER_LISTEN="${JAC_LARDER_LISTEN:-127.0.0.1:8000}"
exec "$NEOJAC" run larder
