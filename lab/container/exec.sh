#!/bin/bash
# CLAUDE_CODE_SHELL_PREFIX for container students: Claude Code passes each Bash command as one
# string; run it inside the student's container, in the same folder (mounted at the same path).
exec docker exec -w "$PWD" "$JSL_CONTAINER" bash -c "$1"
