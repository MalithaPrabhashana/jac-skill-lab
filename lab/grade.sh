#!/usr/bin/env bash
# Grade one solution folder against one task. Prints one JSON line.
# Usage: lab/grade.sh <solution_dir> <task_dir>
# Layers: 1) jac check  2) jac run (must not crash); web apps: jac build, then grader/ui_checks.sh
# against the served app  3) hidden grader tests (tasks with a grader/ only).
set -uo pipefail
# Real paths: /tmp is a symlink on macOS and only /private/tmp/jac-skill-lab is shared with containers.
SOL="$(cd "$1" && pwd -P)"
TASK="$(cd "$2" && pwd -P)"
source "$(dirname "$0")/config.sh"

# Container sandbox: grade inside the same image the students used (Linux jac, pre-warmed web-app
# packages and Postgres, no network). The lab is mounted read-only; only the runs folder is shared.
if [ "$SANDBOX" = container ] && [ -z "${JSL_IN_CONTAINER:-}" ]; then
  exec docker run --rm --network none --user "$(id -u):$(id -g)" --memory "$CONTAINER_MEMORY" \
    --label jac-skill-lab=grader -e JSL_IN_CONTAINER=1 -e SANDBOX -e GRADE_TIMEOUT \
    -v "$LAB:$LAB:ro" -v "$TMP_ROOT:$TMP_ROOT" "$CONTAINER_IMAGE" bash "$LAB/lab/grade.sh" "$SOL" "$TASK"
fi
if [ -n "${JSL_IN_CONTAINER:-}" ]; then JAC_BIN=/opt/jac/jac-real; TMP_ROOT=/tmp/jsl
else mkdir -p "$JAC_DIR"; [ -x "$JAC_BIN" ] || cp "$JAC_SRC" "$JAC_BIN"; fi

mkdir -p "$TMP_ROOT/grade"
WORK="$(mktemp -d "$TMP_ROOT/grade/g.XXXXXX")"
# Fresh copy without any .jac cache the student left behind; the hidden grader goes in last.
rsync -a --exclude '.jac' --exclude '.claude' "$SOL/" "$WORK/"
cd "$WORK"
# A web app needs its npm packages; give it the ones baked into the image.
webapp=false
if grep -qs 'kind *= *"web-app"' jac.toml; then
  webapp=true
  [ -d /opt/jsl/webapp-skel/.jac ] && cp -R /opt/jsl/webapp-skel/.jac "$WORK/.jac"
fi

# Areas with a check_whole_program file (multi-file projects) check every .jac file:
# `jac check main.jac` reads imports as interfaces only and misses errors inside them.
# The check runs before the hidden grader is copied in, so it sees only the student's files.
if [ -f "$TASK/../../check_whole_program" ]; then check_target=.; else check_target=main.jac; fi
check_out="$(timeout "$GRADE_TIMEOUT" "$JAC_BIN" check "$check_target" 2>&1)"; check_rc=$?
# Count from the summary lines, not the exit code: some problems only warn and exit 0.
summaries="$(echo "$check_out" | grep -E '\.jac - [0-9]+ errors?, [0-9]+ warnings?')"
check_errors="$(echo "$summaries" | sed -nE 's/.* ([0-9]+) errors?.*/\1/p' | awk '{s+=$1} END {print s+0}')"
check_warnings="$(echo "$summaries" | sed -nE 's/.* ([0-9]+) warnings?.*/\1/p' | awk '{s+=$1} END {print s+0}')"

[ -d "$TASK/grader" ] && cp "$TASK"/grader/* "$WORK/"   # explore jobs have no grader

# A web app serves forever under `jac run`, so its run layer is `jac build`: it type-checks the
# server and bundles the client, which catches client errors `jac check` lets through.
ui_passed=0; ui_total=0; ui_failed='[]'
if $webapp; then
  timeout "$GRADE_TIMEOUT" "$JAC_BIN" build >/dev/null 2>&1; run_rc=$?
  # UI checks (grader/ui_checks.sh): serve the app, drive it in a headless browser, then stop it
  # and wipe its data so the hidden tests below start from an empty graph.
  if [ -f ui_checks.sh ] && [ "$run_rc" -eq 0 ]; then
    ui_total="$(grep -cE '^check ' ui_checks.sh)"
    "$JAC_BIN" run main.jac > serve.log 2>&1 & serve_pid=$!
    for _ in $(seq 1 120); do curl -s -o /dev/null -m 2 localhost:8000 && break; sleep 1; done
    ui_out="$(cd "$WORK" && PATH="/usr/local/bin:$PATH" timeout 300 bash -c "source '$LAB/lab/ui_lib.sh'; source ./ui_checks.sh" 2>&1)"
    timeout 20 jac browse close >/dev/null 2>&1
    kill "$serve_pid" 2>/dev/null; pkill -f 'jac-real run' 2>/dev/null; sleep 2
    rm -rf .jac/data serve.log
    ui_passed="$(echo "$ui_out" | grep -c '^UI PASS ')"
    ui_failed="$(echo "$ui_out" | sed -nE 's/^UI FAIL (.*)$/ui: \1/p' | jq -R . | jq -sc .)"
  fi
else
  timeout "$GRADE_TIMEOUT" "$JAC_BIN" run main.jac >/dev/null 2>&1; run_rc=$?
fi

if [ -f grader_tests.jac ]; then
  test_out="$(JAC_TEST_JOBS=0 timeout "$GRADE_TIMEOUT" "$JAC_BIN" test grader_tests.jac -v 2>&1)"; test_rc=$?
  passed="$(echo "$test_out" | grep -cE '^PASSED ')"
  failed_names="$(echo "$test_out" | sed -nE 's/^(FAILED|ERROR) +//p' | sed -E 's/ +\[\/.*$//' | grep -v -e '^$' -e '::' | jq -R . | jq -sc .)"
  total="$(grep -cE '^test "' grader_tests.jac)"
else
  test_rc=0; passed=0; total=0; failed_names='[]'
fi

# UI checks count as tests.
passed=$((passed + ui_passed)); total=$((total + ui_total))
failed_names="$(jq -nc --argjson a "$failed_names" --argjson b "$ui_failed" '$a + $b')"

pass=false
if [ "$check_rc" -eq 0 ] && [ "$run_rc" -eq 0 ] && [ "$test_rc" -eq 0 ] && [ "$passed" -eq "$total" ]; then
  pass=true
fi

jq -nc \
  --argjson pass "$pass" \
  --argjson check_ok "$([ "$check_rc" -eq 0 ] && echo true || echo false)" \
  --argjson check_errors "$check_errors" \
  --argjson check_warnings "$check_warnings" \
  --argjson run_ok "$([ "$run_rc" -eq 0 ] && echo true || echo false)" \
  --argjson tests_passed "$passed" \
  --argjson tests_total "$total" \
  --argjson tests_timed_out "$([ "$test_rc" -eq 124 ] && echo true || echo false)" \
  --argjson failed_tests "$failed_names" \
  '{pass:$pass, check_ok:$check_ok, check_errors:$check_errors, check_warnings:$check_warnings,
    run_ok:$run_ok, tests_passed:$tests_passed, tests_total:$tests_total,
    tests_timed_out:$tests_timed_out, failed_tests:$failed_tests}'

cd /; rm -rf "$WORK"
