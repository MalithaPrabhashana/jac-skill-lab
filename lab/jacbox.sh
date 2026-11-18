#!/usr/bin/env bash
# Run a command in the student image, in a folder under /tmp/jac-skill-lab (shared at the same path),
# with no network: the same jac, packages and Postgres the students and graders get.
# Use it to verify skill rules and to build reference solutions, especially web apps.
# Usage: lab/jacbox.sh <dir> <command...>
#   lab/jacbox.sh /tmp/jac-skill-lab/scratch/rule1 jac check .
#   lab/jacbox.sh /tmp/jac-skill-lab/scratch/app 'jac run main.jac & sleep 20; curl -s localhost:8000'
# A folder whose jac.toml says kind = "web-app" gets the pre-installed npm packages (.jac/).
set -uo pipefail
source "$(dirname "$0")/config.sh"
mkdir -p "$1"; DIR="$(cd "$1" && pwd -P)"; shift
case "$DIR" in "$TMP_ROOT"/*) ;; *) echo "jacbox: use a folder under $TMP_ROOT" >&2; exit 2 ;; esac
exec docker run --rm --network none --user "$(id -u):$(id -g)" --memory "$CONTAINER_MEMORY" \
  --label jac-skill-lab=jacbox -v "$DIR:$DIR" -w "$DIR" "$CONTAINER_IMAGE" bash -c '
  if grep -qs "kind *= *\"web-app\"" jac.toml && [ ! -d .jac/client ]; then cp -R /opt/jsl/webapp-skel/.jac .; fi
  '"$*"
