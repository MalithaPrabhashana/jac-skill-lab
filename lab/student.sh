# The one place that defines how a student agent is started. Sourced by run_one.sh and canary.sh.
# Call from inside the student's work folder:  student_claude "<prompt>" <transcript_out> <stderr_out> [extra flags]

# Same note for every arm: what the sandbox allows, so no turn is spent asking for approval.
STUDENT_NOTE="You are running unattended; nobody can approve anything. The only shell command available is \`jac\` (for example jac check, jac run, jac test, jac format, jac --help); \`jac guide\`, other programs, the internet and files outside the current directory are not available. Work in the current directory."

prepare_student_env() {
  mkdir -p "$JAC_DIR"
  [ -x "$JAC_BIN" ] || cp "$JAC_SRC" "$JAC_BIN"
  export PATH="$JAC_DIR:$PATH"   # the student's `jac` is the pinned one
  # Auto-memory is keyed by the working path; a re-run of the same cell must not see old notes.
  rm -rf "$HOME/.claude/projects/$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')"
}

# Read/Edit/Write are limited to the runs folder. Glob and Grep ignore those path rules, so they
# are denied outright. `jac guide` is denied so the skill files are the only guidance.
student_claude() {
  local prompt="$1" out="$2" err="$3"; shift 3
  timeout "$AGENT_TIMEOUT" claude -p "$prompt" \
    --model "$MODEL" \
    --setting-sources project \
    --strict-mcp-config \
    --no-session-persistence \
    --output-format stream-json --verbose \
    --allowedTools "Read(/$RUNS_ROOT/**)" "Edit(/$RUNS_ROOT/**)" "Write(/$RUNS_ROOT/**)" "Skill" "Bash(jac:*)" \
    --append-system-prompt "$STUDENT_NOTE" \
    --disallowedTools "WebFetch" "WebSearch" "Agent" "Glob" "Grep" "Bash(jac guide:*)" \
    "$@" > "$out" 2> "$err"
}

# Copy an arm's skills into <work>/.claude/skills. An arm file lists skill folders, one per line.
install_arm() {
  local arm_file="$1" dest="$2/.claude/skills"
  mkdir -p "$dest"
  grep -v -e '^#' -e '^\s*$' "$arm_file" | while read -r p; do
    cp -R "$LAB/$p" "$dest/"
  done
}
