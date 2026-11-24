#!/bin/sh
# The student's `jac`: the real binary minus the commands that print Jac documentation.
case "$1" in
  guide|mcp|hack|lsp)
    echo "jac $1 is not available in this environment" >&2; exit 1 ;;
esac
for a in "$@"; do
  case "$a" in
    --awesome|--awetiny) echo "jac create $a is not available in this environment" >&2; exit 1 ;;
  esac
done
exec /opt/jac/jac-real "$@"
