# Helpers for a web-app task's grader/ui_checks.sh. grade.sh serves the student's app (client on
# :8000, API on :8001) inside the container, sources this file, then runs ui_checks.sh.
# Each `check` prints "UI PASS <name>" or "UI FAIL <name>: <reason>"; grade.sh counts them as tests.
#
#   check "adding a todo shows it in the list" \
#     'ui_open / && ui_fill "input[name=title]" "milk" && ui_click "button[type=submit]" && ui_expect_text "milk"'
#
# The steps are ONE quoted string (run with eval): written bare, `check name a && b` would stop
# being part of the check after `a`.
#
# Selectors are CSS. Keep checks to what the prompt's contract promises (labels, placeholders,
# visible text), never to class names or markup the prompt leaves open.

UI_BASE="${UI_BASE:-http://localhost:8000}"
UI_WAIT="${UI_WAIT:-10}"   # seconds a step may wait for the page to catch up

_ui_last=""
_ui() { _ui_last="$(timeout 60 jac browse "$@" 2>&1)"; }

ui_open() { _ui open "$UI_BASE${1:-/}" && sleep 2; }
ui_fill() { _ui wait "$1" && _ui fill "$1" "$2"; }
ui_click() { _ui wait "$1" && _ui click "$1" && sleep 1; }
ui_press() { _ui press "$1" && sleep 1; }
ui_text() { timeout 60 jac browse get text body 2>/dev/null; }

# Pass when the page text contains $1 within UI_WAIT seconds.
ui_expect_text() {
  local i
  for i in $(seq 1 "$UI_WAIT"); do
    ui_text | grep -qF -- "$1" && return 0
    sleep 1
  done
  _ui_last="page does not show \"$1\""; return 1
}

# Pass when the page text does not contain $1 after a short settle.
ui_expect_no_text() {
  sleep 2
  ui_text | grep -qF -- "$1" && { _ui_last="page still shows \"$1\""; return 1; }
  return 0
}

# Count how many times $1 appears in the page text; pass when it equals $2.
ui_expect_count() {
  local i n
  for i in $(seq 1 "$UI_WAIT"); do
    n="$(ui_text | grep -oF -- "$1" | wc -l | tr -d ' ')"
    [ "$n" = "$2" ] && return 0
    sleep 1
  done
  _ui_last="\"$1\" appears $n times, want $2"; return 1
}

# POST a walker or function endpoint on the API port; prints the JSON response.
api_post() { curl -s -m 20 -X POST "http://localhost:8001$1" -H 'Content-Type: application/json' -d "${2:-{\}}"; }

check() {
  local name="$1" steps="$2"
  _ui_last=""
  if eval "$steps"; then echo "UI PASS $name"
  else echo "UI FAIL $name: $(echo "$_ui_last" | tail -1 | cut -c1-160)"; fi
}
