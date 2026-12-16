#!/bin/sh
# Starts StudyGraph. Port: first argument, else 8600.
set -eu
cd "$(dirname "$0")"

if [ -z "${OPENAI_API_KEY:-}" ]; then
    dir=$PWD
    while [ "$dir" != "/" ]; do
        if [ -f "$dir/.env" ] && grep -q '^OPENAI_API_KEY=' "$dir/.env"; then
            OPENAI_API_KEY=$(sed -n 's/^OPENAI_API_KEY=//p' "$dir/.env" | head -1 | tr -d "\"'\r")
            break
        fi
        dir=$(dirname "$dir")
    done
fi
if [ -z "${OPENAI_API_KEY:-}" ]; then
    echo "Set OPENAI_API_KEY, or put it in a .env file here or in a folder above." >&2
    exit 1
fi
export OPENAI_API_KEY

if [ -x .tools/neojac ]; then
    export NEOJAC_STORE_DIR="$PWD/.tools/store"
    PATH="$PWD/.tools:$PATH"
fi
export JAC_WEB_LISTEN="127.0.0.1:${1:-8600}"
exec neojac run web
