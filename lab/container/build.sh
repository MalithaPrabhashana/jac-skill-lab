#!/usr/bin/env bash
# Build the student sandbox image for the pinned jac version: lab/container/build.sh
# Needs Docker (on macOS: colima start --mount "$HOME:w" --mount /private/tmp/jac-skill-lab:w).
set -euo pipefail
source "$(dirname "$0")/../config.sh"
case "$(docker info --format '{{.Architecture}}')" in
  aarch64|arm64) plat=linux-aarch64 ;;
  x86_64|amd64)  plat=linux-x86_64 ;;
  *) echo "unsupported docker architecture" >&2; exit 1 ;;
esac
bin="$LAB/bin/jac-$JAC_VERSION-$plat"
[ -x "$bin" ] || JAC_PLATFORM=$plat "$LAB/lab/get_jac.sh"
ctx="$(mktemp -d)"; trap 'rm -rf "$ctx"' EXIT
cp "$LAB/lab/container/Dockerfile" "$LAB/lab/container/jac-wrapper.sh" "$ctx/"
cp "$bin" "$ctx/jac"
docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" -t "$CONTAINER_IMAGE" "$ctx"
echo "built $CONTAINER_IMAGE"
