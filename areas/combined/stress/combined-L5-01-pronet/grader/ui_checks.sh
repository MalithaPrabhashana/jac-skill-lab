# UI checks for the Pronet app (sourced by grade.sh with lab/ui_lib.sh loaded).

USER_IN='input[placeholder="Username"]'
PASS_IN='input[placeholder="Password"]'
NAME_IN='input[placeholder="Name"]'
HEAD_IN='input[placeholder="Headline"]'
SKILLS_IN='input[placeholder="Skills"]'
CONNECT_IN='input[placeholder="Connect with"]'
COMPANY_IN='input[placeholder="Company"]'
JOBTITLE_IN='input[placeholder="Job title"]'
POST_IN='input[placeholder="Write a post"]'
ASK_IN='input[placeholder="Question"]'
TITLE_IN='input[placeholder="Title"]'
DESC_IN='input[placeholder="Description"]'
CAND_IN='input[placeholder="Candidate"]'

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

here() { timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d '[:space:]"'; }

sign_in() {  # $1 user, $2 password, $3 button text
  ui_open /login && ui_fill "$USER_IN" "$1" && ui_fill "$PASS_IN" "$2" && click_text button "$3"
}

add_person_ui() {  # $1 name, $2 headline, $3 skills
  ui_fill "$NAME_IN" "$1" && ui_fill "$HEAD_IN" "$2" && ui_fill "$SKILLS_IN" "$3" \
    && click_text button "Add person" && ui_expect_text "$1"
}

connect_to() {  # $1 name typed into the Connect with input
  ui_fill "$CONNECT_IN" "$1" && click_text button "Connect"
}

post_ui() {  # $1 text
  ui_fill "$POST_IN" "$1" && click_text button "Post"
}

check "a logged-out visit to /people goes to /login" \
  'ui_open /people && path_matches /login'

check "signing up lands on /people" \
  'sign_in alice pass-word-123 "Sign up" && path_matches /people'

check "people can be added and a duplicate name shows Could not add person" \
  'add_person_ui Ada "Analyst" "math, Poetry" && add_person_ui Bob "Builder" "jac" && add_person_ui Cy "Chef" "" && add_person_ui Dee "Designer" "art" && ui_fill "$NAME_IN" " ada " && click_text button "Add person" && ui_expect_text "Could not add person"'

check "a person link opens their page with headline and skills" \
  'click_text a Ada && path_matches "/people/[^/]+" && ui_expect_text "Analyst" && ui_expect_text "Skills: math, poetry" && ui_expect_text "Works at: none"'

check "Connect shows the connection and an unknown name shows No such person" \
  'connect_to bob && ui_expect_text "Bob" && connect_to Nobody-here && ui_expect_text "No such person"'

check "Save job shows Works at" \
  'ui_fill "$COMPANY_IN" "Initech" && ui_fill "$JOBTITLE_IN" "Engineer" && click_text button "Save job" && ui_expect_text "Works at: Engineer at Initech"'

check "a connection link opens that person with their own data" \
  'click_text a Bob && path_matches "/people/[^/]+" && ui_expect_text "Builder" && ui_expect_text "Skills: jac" && ui_expect_text "Works at: none" && ui_expect_no_text "Analyst"'

check "connecting Bob to Cy suggests Cy on Ada's page after a reload" \
  'connect_to Cy && ui_expect_text "Suggested: none" && post_ui "Bob says hi" && click_text a Ada && path_matches "/people/[^/]+" && ui_expect_text "Analyst" && ui_open "$(here)" && ui_expect_text "Suggested: Cy"'

check "the feed shows a connection's post" \
  'ui_expect_text "Bob: Bob says hi"'

check "Ask shows the demo answer" \
  'click_text a "All people" && path_matches /people && ui_fill "$ASK_IN" "Who knows jac?" && click_text button Ask && ui_expect_text "A demo answer."'

check "jobs can be added and a missing company shows Could not add job" \
  'click_text a Jobs && path_matches /jobs && ui_fill "$TITLE_IN" "Platform Engineer" && ui_fill "$COMPANY_IN" "Globex" && ui_fill "$DESC_IN" "Builds the platform" && click_text button "Add job" && ui_expect_text "Platform Engineer" && ui_fill "$TITLE_IN" "No company" && click_text button "Add job" && ui_expect_text "Could not add job"'

check "Check fit shows the demo score and reason, and an unknown name shows No such person" \
  'click_text a "Platform Engineer" && path_matches "/jobs/[^/]+" && ui_expect_text "Builds the platform" && ui_fill "$CAND_IN" "bob" && click_text button "Check fit" && ui_expect_text "Score: 80" && ui_expect_text "Demo reason." && ui_fill "$CAND_IN" "Nobody" && click_text button "Check fit" && ui_expect_text "No such person"'

check "a second user sees none of the first user's people" \
  'click_text button "Log out" && path_matches /login && sign_in bob pass-word-456 "Sign up" && path_matches /people && add_person_ui Mine "bob only" "" && ui_expect_no_text "Analyst" && ui_expect_count "Ada" 0'

check "a wrong password shows Login failed" \
  'click_text button "Log out" && path_matches /login && sign_in alice wrong-pass-999 "Log in" && ui_expect_text "Login failed"'

check "Remove person removes them from the list" \
  'sign_in alice pass-word-123 "Log in" && path_matches /people && click_text a Dee && path_matches "/people/[^/]+" && ui_expect_text "Designer" && click_text button "Remove person" && path_matches /people && ui_expect_text "Bob" && ui_expect_count "Dee" 0'
