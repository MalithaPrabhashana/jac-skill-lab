# UI checks for the contact-web app (sourced by grade.sh with lab/ui_lib.sh loaded).

USER_IN='input[placeholder="Username"]'
PASS_IN='input[placeholder="Password"]'
NAME_IN='input[placeholder="Name"]'
ABOUT_IN='[placeholder="About"]'
CONNECT_IN='input[placeholder="Connect to"]'
PATH_IN='input[placeholder="Path to"]'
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

add_person_ui() {  # $1 name, $2 about
  ui_fill "$NAME_IN" "$1" && ui_fill "$ABOUT_IN" "$2" && click_text button "Add person" && ui_expect_text "$1"
}

connect_to() {  # $1 name typed into the Connect to input
  ui_fill "$CONNECT_IN" "$1" && click_text button "Connect"
}

path_to() {  # $1 name typed into the Path to input
  ui_fill "$PATH_IN" "$1" && click_text button "Find path"
}

check "a logged-out visit to /people goes to /login" \
  'ui_open /people && path_matches /login'

check "signing up lands on /people" \
  'sign_in alice pass-word-123 "Sign up" && path_matches /people'

check "people can be added and a duplicate name shows Could not add person" \
  'add_person_ui Ann "met at the library" && add_person_ui Bob "rock climbing" && add_person_ui Cat "old colleague" && add_person_ui Dan "neighbour" && add_person_ui Eve "pen pal" && ui_fill "$NAME_IN" " ann " && click_text button "Add person" && ui_expect_text "Could not add person"'

check "a person link opens their page with the about text" \
  'click_text a Ann && path_matches "/people/[^/]+" && ui_expect_text "met at the library" && ui_expect_text "Suggestions: none"'

check "Connect shows the new connection and its link opens their page" \
  'connect_to " bob " && ui_expect_text "Bob" && click_text a Bob && path_matches "/people/[^/]+" && ui_expect_text "rock climbing"'

check "an unknown name shows No such person" \
  'connect_to Nobody-here && ui_expect_text "No such person"'

check "the connection shows from the other side too" \
  'ui_expect_text "Ann" && connect_to Cat && connect_to dan && ui_expect_text "Cat" && ui_expect_text "Dan"'

check "suggestions rank friends of friends after a reload" \
  'click_text a Ann && path_matches "/people/[^/]+" && ui_open "$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d "[:space:]\"")" && ui_expect_text "Suggestions: Cat (1), Dan (1)"'

check "Find path shows the chain of introductions" \
  'path_to dan && ui_expect_text "Path: Ann > Bob > Dan"'

check "Find path to someone out of reach shows No path" \
  'path_to Eve && ui_expect_text "No path"'

check "Get brief shows the demo brief and topics" \
  'click_text button "Get brief" && ui_expect_text "A demo brief." && ui_expect_text "Topics: demo, people"'

check "Ask shows the demo reply" \
  'click_text a "All people" && path_matches /people && ui_fill "$ASK_IN" "Who does Bob know?" && click_text button Ask && ui_expect_text "A demo reply."'

check "a second user sees none of the first user's people" \
  'click_text button "Log out" && path_matches /login && sign_in bob pass-word-456 "Sign up" && path_matches /people && add_person_ui Mine "bob only" && ui_expect_no_text "rock climbing" && ui_expect_count "Cat" 0'

check "a wrong password shows Login failed" \
  'click_text button "Log out" && path_matches /login && sign_in alice wrong-pass-999 "Log in" && ui_expect_text "Login failed"'

check "Remove person takes them off the list and out of the chain" \
  'sign_in alice pass-word-123 "Log in" && path_matches /people && click_text a Bob && path_matches "/people/[^/]+" && click_text button "Remove person" && path_matches /people && ui_expect_text "Ann" && ui_expect_count "Bob" 0 && click_text a Ann && path_matches "/people/[^/]+" && path_to Dan && ui_expect_text "No path"'

# Jacify checks: the code, not the behaviour. They read only the student's files, never the
# grader's, the build output or the installed packages.
student_jac() {
  find . \( -path ./.jac -o -path ./node_modules -o -path ./dist \) -prune -o -type f -name '*.jac' \
    ! -name grader_tests.jac -print
}

# Fail when any student .jac file matches the extended regex $1 ($2 = grep flags, e.g. -i).
jac_lacks() {
  local hits
  hits="$(student_jac | xargs grep -nE $2 -- "$1" 2>/dev/null | head -3)"
  [ -z "$hits" ] && return 0
  _ui_last="found: $(echo "$hits" | tr '\n' ' ' | cut -c1-200)"; return 1
}

# Pass when some student .jac file matches the extended regex $1.
jac_has() {
  student_jac | xargs grep -qE -- "$1" 2>/dev/null && return 0
  _ui_last="no .jac file matches $1"; return 1
}

no_other_languages() {
  local left
  left="$(find . \( -path ./.jac -o -path ./node_modules -o -path ./dist \) -prune -o -type f \
    \( -name '*.py' -o -name '*.js' -o -name '*.jsx' -o -name '*.mjs' -o -name '*.cjs' \
       -o -name '*.ts' -o -name '*.tsx' \) ! -name ui_checks.sh -print | head -3)"
  [ -z "$left" ] && return 0
  _ui_last="still there: $(echo "$left" | tr '\n' ' ')"; return 1
}

check "jacify: no Python, JavaScript or TypeScript source left" \
  'no_other_languages'

check "jacify: no SQL or database driver" \
  'jac_lacks "sqlite3|sqlalchemy|psycopg|pymongo" -i && jac_lacks "\b(INSERT INTO|CREATE TABLE|DELETE FROM|UPDATE [A-Za-z_]+ SET)\b|\bSELECT\b.*\bFROM\b"'

check "jacify: no hand-written HTTP calls or token handling" \
  'jac_lacks "\bfetch\(|axios|XMLHttpRequest|\bhttpx\b|\brequests\.|urllib|localStorage|Authorization"'

check "jacify: people and connections are nodes and edges on the graph" \
  'jac_has "^[[:space:]]*node[[:space:]]+[A-Za-z_]" && jac_has "^[[:space:]]*edge[[:space:]]+[A-Za-z_]" && jac_has "\+\+>|\+>:"'

check "jacify: model calls use by llm, with no hand-parsed JSON" \
  'jac_has "\)[[:space:]]*->[^;{]*by[[:space:]]+[A-Za-z_]+\(" && jac_lacks "json\.loads|json\.dumps|JSON\.parse|response_format|tool_calls"'
