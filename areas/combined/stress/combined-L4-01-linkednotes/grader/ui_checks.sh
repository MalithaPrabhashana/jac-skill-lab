# UI checks for the linked-notes app (sourced by grade.sh with lab/ui_lib.sh loaded).

USER_IN='input[placeholder="Username"]'
PASS_IN='input[placeholder="Password"]'
TITLE_IN='input[placeholder="Title"]'
BODY_IN='[placeholder="Body"]'
LINK_IN='input[placeholder="Link to"]'
ASK_IN='input[placeholder="Question"]'

# Click the button ($1 = button) or link ($1 = a) whose text is exactly $2.
click_text() {
  _ui eval "(() => { const el = [...document.querySelectorAll('$1')].find(e => e.textContent.trim() === '$2'); if (!el) return 'none'; el.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no $1 with text \"$2\""; return 1; }
  sleep 1
}

# Pass when location.pathname matches the extended regex $1 within UI_WAIT seconds.
path_matches() {
  local i p
  for i in $(seq 1 "$UI_WAIT"); do
    p="$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d '[:space:]"')"
    echo "$p" | grep -qE "^$1\$" && return 0
    sleep 1
  done
  _ui_last="path is \"$p\", want $1"; return 1
}

sign_in() {  # $1 user, $2 password, $3 button text
  ui_open /login && ui_fill "$USER_IN" "$1" && ui_fill "$PASS_IN" "$2" && click_text button "$3"
}

add_note_ui() {  # $1 title, $2 body
  ui_fill "$TITLE_IN" "$1" && ui_fill "$BODY_IN" "$2" && click_text button "Add note" && ui_expect_text "$1"
}

link_to() {  # $1 title typed into the Link to input
  ui_fill "$LINK_IN" "$1" && click_text button "Add link"
}

check "a logged-out visit to /notes goes to /login" \
  'ui_open /notes && path_matches /login'

check "signing up lands on /notes" \
  'sign_in alice pass-word-123 "Sign up" && path_matches /notes'

check "notes can be added and a duplicate title shows Could not add note" \
  'add_note_ui Graphs "nodes and edges" && add_note_ui Walkers "they visit nodes" && add_note_ui Jac "the language" && ui_fill "$TITLE_IN" " graphs " && click_text button "Add note" && ui_expect_text "Could not add note"'

check "a note link opens its page with the body" \
  'click_text a Graphs && path_matches "/notes/[^/]+" && ui_expect_text "nodes and edges"'

check "Add link shows the linked note under Links to" \
  'link_to walkers && ui_expect_text "Related: Walkers"'

check "an unknown title shows No such note" \
  'link_to Nothing-here && ui_expect_text "No such note"'

check "the linked note shows the backlink and links on to Jac" \
  'click_text a Walkers && ui_expect_text "they visit nodes" && ui_expect_text "Graphs" && link_to Jac && ui_expect_text "Related: Jac"'

check "related notes reach two links deep after a reload" \
  'click_text a Graphs && path_matches "/notes/[^/]+" && ui_open "$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d "[:space:]\"")" && ui_expect_text "Related: Jac, Walkers"'

check "Get insight shows the demo summary and tags" \
  'click_text button "Get insight" && ui_expect_text "A demo summary." && ui_expect_text "Tags: demo, notes"'

check "Ask shows the demo answer" \
  'click_text a "All notes" && path_matches /notes && ui_fill "$ASK_IN" "What links to Jac?" && click_text button Ask && ui_expect_text "A demo answer."'

check "a second user sees none of the first user's notes" \
  'click_text button "Log out" && path_matches /login && sign_in bob pass-word-456 "Sign up" && path_matches /notes && add_note_ui Mine "bob only" && ui_expect_no_text "Walkers"'

check "a wrong password shows Login failed" \
  'click_text button "Log out" && path_matches /login && sign_in alice wrong-pass-999 "Log in" && ui_expect_text "Login failed"'

check "Delete note removes it from the list" \
  'sign_in alice pass-word-123 "Log in" && path_matches /notes && click_text a Jac && path_matches "/notes/[^/]+" && click_text button "Delete note" && path_matches /notes && ui_expect_text "Walkers" && ui_expect_no_text "the language" && ui_expect_count "Jac" 0'
