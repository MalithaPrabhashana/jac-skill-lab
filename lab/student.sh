# The one place that defines how a student agent is started. Sourced by run_one.sh and canary.sh.
# Call from inside the student's work folder:  student_claude "<prompt>" <transcript_out> <stderr_out> [extra flags]
# SANDBOX (lab/config.sh) picks where the student's shell commands run: host or container.

# Same note for every arm: what the sandbox allows, so no turn is spent asking for approval.
if [ "$SANDBOX" = container ]; then
  STUDENT_NOTE="You are running unattended; nobody can approve anything. Shell commands run in an isolated Linux machine with no internet: normal commands (ls, mkdir, rm, mv, cp, cat, grep, curl to localhost) and \`jac\` work, and you may start servers in the background. \`jac guide\`, \`jac mcp\` and other documentation are not available. Work in the current directory."
else
  STUDENT_NOTE="You are running unattended; nobody can approve anything. The only shell command available is \`jac\` (for example jac check, jac run, jac test, jac format, jac --help); \`jac guide\`, other programs, the internet and files outside the current directory are not available. Work in the current directory."
fi

container_name() { echo "jsl-$(pwd -P | shasum | cut -c1-12)"; }

prepare_student_env() {
  # Auto-memory is keyed by the working path; a re-run of the same cell must not see old notes.
  rm -rf "$HOME/.claude/projects/$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')"
  if [ "$SANDBOX" = container ]; then
    local here; here="$(pwd -P)"
    export JSL_CONTAINER; JSL_CONTAINER="$(container_name)"
    docker rm -f "$JSL_CONTAINER" >/dev/null 2>&1
    # Only this run's folder is shared, at the same path, so file tools and shell agree on paths.
    # shellcheck disable=SC2046
    docker run -d --name "$JSL_CONTAINER" $(sandbox_net_args) --user "$(id -u):$(id -g)" \
      --memory "$CONTAINER_MEMORY" --label jac-skill-lab=student \
      -v "$here:$here" -w "$here" "$CONTAINER_IMAGE" sleep infinity >/dev/null || return 1
    # A web-app starter (jac.toml with kind = "web-app") gets the npm packages pre-installed.
    if grep -qs 'kind *= *"web-app"' jac.toml; then
      docker exec "$JSL_CONTAINER" cp -R /opt/jsl/webapp-skel/.jac "$here/.jac"
    fi
    export CLAUDE_CODE_SHELL_PREFIX="$LAB/lab/container/exec.sh"
  else
    mkdir -p "$JAC_DIR"
    [ -x "$JAC_BIN" ] || cp "$JAC_SRC" "$JAC_BIN"
    export PATH="$JAC_DIR:$PATH"   # the student's `jac` is the pinned one
  fi
}

finish_student_env() {
  [ "$SANDBOX" = container ] && docker rm -f "$(container_name)" >/dev/null 2>&1
  return 0
}

# Read/Edit/Write are limited to the runs folder. Glob and Grep ignore those path rules, so they
# are denied outright. On the host, Bash is limited to jac and `jac guide` is denied, so the skill
# files are the only guidance; in the container, Bash is open and the image has no Jac docs.
student_claude() {
  local prompt="$1" out="$2" err="$3"; shift 3
  local bash_allow="Bash(jac:*)" bash_deny="Bash(jac guide:*)"
  [ "$SANDBOX" = container ] && bash_allow="Bash" && bash_deny="Bash(docker:*)"
  timeout "$AGENT_TIMEOUT" claude -p "$prompt" \
    --model "$MODEL" \
    --setting-sources project \
    --strict-mcp-config \
    --no-session-persistence \
    --output-format stream-json --verbose \
    --allowedTools "Read(/$RUNS_ROOT/**)" "Edit(/$RUNS_ROOT/**)" "Write(/$RUNS_ROOT/**)" "Skill" "$bash_allow" \
    --append-system-prompt "$STUDENT_NOTE" \
    --disallowedTools "WebFetch" "WebSearch" "Agent" "Glob" "Grep" "$bash_deny" \
    "$@" > "$out" 2> "$err"
}

# Copy an arm's skills into <work>/.claude/skills. An arm file lists skill folders, one per line.
# A line "@preload" also writes every listed skill's text into <work>/CLAUDE.md, so the student
# starts with all of it in context and does not have to choose which skills to open.
install_arm() {
  local arm_file="$1" dest="$2/.claude/skills"
  mkdir -p "$dest"
  grep -v -e '^#' -e '^\s*$' -e '^@' "$arm_file" | while read -r p; do
    cp -R "$LAB/$p" "$dest/"
  done
  if grep -qx '@preload' "$arm_file"; then
    {
      echo "# Jac skills, already loaded"
      echo
      echo "Everything below is the full text of every Jac skill available here. You have already read it; you do not need to open these skills again."
      grep -v -e '^#' -e '^\s*$' -e '^@' "$arm_file" | while read -r p; do
        echo; echo "---"; echo
        awk 'NR == 1 && /^---$/ {fm = 1; next} fm && /^---$/ {fm = 0; next} !fm' "$LAB/$p/SKILL.md"
      done
    } > "$2/CLAUDE.md"
  fi
}
