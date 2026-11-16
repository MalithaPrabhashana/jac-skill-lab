#!/usr/bin/env bash
# Download the pinned jac release binary into bin/ and check it against the release's sha256.
# Usage: lab/get_jac.sh            (version from lab/config.sh)
#        JAC_VERSION=0.40.0 lab/get_jac.sh
set -euo pipefail
source "$(dirname "$0")/config.sh"

NAME="jac-$JAC_VERSION-$JAC_PLATFORM"
URL="https://github.com/jaseci-labs/jaseci/releases/download/v$JAC_VERSION/$NAME"
mkdir -p "$LAB/bin"
cd "$LAB/bin"

if [ ! -f "$NAME" ]; then
  curl -fL --progress-bar -o "$NAME.part" "$URL"
  mv "$NAME.part" "$NAME"
fi
curl -fsSL -o "$NAME.sha256" "$URL.sha256"
want="$(awk '{print $1}' "$NAME.sha256")"
got="$(shasum -a 256 "$NAME" | awk '{print $1}')"
if [ "$want" != "$got" ]; then
  echo "sha256 mismatch for $NAME: want $want got $got" >&2
  rm -f "$NAME"
  exit 1
fi
chmod +x "$NAME"
echo "ok $NAME ($got)"
