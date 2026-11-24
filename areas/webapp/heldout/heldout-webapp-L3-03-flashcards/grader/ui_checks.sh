# UI checks for the flashcards app (sourced by grade.sh with lab/ui_lib.sh loaded).

USER_IN='input[placeholder="Username"]'
PASS_IN='input[placeholder="Password"]'
DECK_IN='input[placeholder="Deck name"]'
FRONT_IN='input[placeholder="Front"]'
BACK_IN='input[placeholder="Back"]'

# Click the button ($1 = button) or link ($1 = a) whose text is exactly $2.
click_text() {
  _ui eval "(() => { const el = [...document.querySelectorAll('$1')].find(e => e.textContent.trim() === '$2'); if (!el) return 'none'; el.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no $1 with text \"$2\""; return 1; }
  sleep 1
}

# Click the first link whose text starts with $1.
click_link_starting() {
  _ui eval "(() => { const el = [...document.querySelectorAll('a')].find(e => e.textContent.trim().startsWith('$1')); if (!el) return 'none'; el.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no link starting \"$1\""; return 1; }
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

check "a logged-out visit to /decks goes to /login" \
  'ui_open /decks && path_matches /login'

check "signing up lands on /decks" \
  'sign_in alice pass-word-123 "Sign up" && path_matches /decks'

check "creating a deck lists it with 0 cards" \
  'ui_fill "$DECK_IN" "Spanish" && click_text button "Create deck" && ui_expect_text "Spanish (0)"'

check "a duplicate deck name shows Could not create deck" \
  'ui_fill "$DECK_IN" " spanish " && click_text button "Create deck" && ui_expect_text "Could not create deck" && ui_expect_count "Spanish (" 1'

check "the deck link opens its page and a card can be added" \
  'click_link_starting "Spanish (" && path_matches "/decks/[^/]+" && ui_fill "$FRONT_IN" "hola" && ui_fill "$BACK_IN" "hello" && click_text button "Add card" && ui_expect_text "hola = hello"'

check "a deck page still shows its cards after a reload" \
  'ui_open "$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d "[:space:]\"")" && ui_expect_text "hola = hello"'

check "All decks goes back to /decks with the new card count" \
  'click_text a "All decks" && path_matches /decks && ui_expect_text "Spanish (1)"'

check "Log out goes to /login" \
  'click_text button "Log out" && path_matches /login'

check "a second user sees only their own decks" \
  'sign_in bob pass-word-456 "Sign up" && path_matches /decks && ui_fill "$DECK_IN" "Verbs" && click_text button "Create deck" && ui_expect_text "Verbs (0)" && ui_expect_no_text "Spanish"'

check "a wrong password shows Login failed" \
  'click_text button "Log out" && path_matches /login && sign_in alice wrong-pass-999 "Log in" && ui_expect_text "Login failed"'

check "logging back in shows the first user's decks" \
  'sign_in alice pass-word-123 "Log in" && path_matches /decks && ui_expect_text "Spanish (1)" && ui_expect_no_text "Verbs"'
