# UI checks for the Skillpath app (sourced by grade.sh with lab/ui_lib.sh loaded).

USER_IN='input[placeholder="Username"]'
PASS_IN='input[placeholder="Password"]'
NAME_IN='input[placeholder="Name"]'
SUMMARY_IN='input[placeholder="Summary"]'
HOURS_IN='input[placeholder="Hours"]'
TAGS_IN='input[placeholder="Tags"]'
REQ_IN='input[placeholder="Requires"]'
RES_TITLE_IN='input[placeholder="Resource title"]'
RES_URL_IN='input[placeholder="Resource URL"]'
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

here() { timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d '[:space:]"'; }

sign_in() {  # $1 user, $2 password, $3 button text
  ui_open /login && ui_fill "$USER_IN" "$1" && ui_fill "$PASS_IN" "$2" && click_text button "$3"
}

add_topic_ui() {  # $1 name, $2 summary, $3 hours, $4 tags
  ui_fill "$NAME_IN" "$1" && ui_fill "$SUMMARY_IN" "$2" && ui_fill "$HOURS_IN" "$3" && ui_fill "$TAGS_IN" "$4" \
    && click_text button "Add topic" && ui_expect_text "$1"
}

requires() {  # $1 name typed into the Requires input
  ui_fill "$REQ_IN" "$1" && click_text button "Add prerequisite"
}

# Pass when some link with text $1 points at $2 (an extended regex on its pathname).
link_goes() {
  _ui eval "(() => [...document.querySelectorAll('a')].some(a => a.textContent.trim() === '$1' && new RegExp('^$2\$').test(new URL(a.href).pathname)) ? 'yes' : 'no')()" \
    && echo "$_ui_last" | grep -q yes || { _ui_last="no link \"$1\" to $2"; return 1; }
}

check "a logged-out visit to /topics goes to /login" \
  'ui_open /topics && path_matches /login'

check "signing up lands on /topics" \
  'sign_in alice pass-word-123 "Sign up" && path_matches /topics'

check "topics can be added and a duplicate name shows Could not add topic" \
  'add_topic_ui Algebra "Equations and symbols" 10 "Math" && add_topic_ui Calculus "Rates of change" 20 "math, analysis" && add_topic_ui Statistics "Data and chance" 15 "math, data, analysis" && add_topic_ui "Machine Learning" "Models from data" 30 "data, analysis" && add_topic_ui Poetry "Verse" 5 "art" && ui_fill "$NAME_IN" " algebra " && click_text button "Add topic" && ui_expect_text "Could not add topic"'

check "a topic link opens its page with summary, hours, tags and status" \
  'click_text a "Machine Learning" && path_matches "/topics/[^/]+" && ui_expect_text "Models from data" && ui_expect_text "Hours: 30" && ui_expect_text "Tags: analysis, data" && ui_expect_text "Status: not learned" && link_goes data "/tags/data"'

check "Add prerequisite lists the topic and an unknown name shows No such topic" \
  'requires calculus && link_goes Calculus "/topics/[^/]+" && requires Statistics && link_goes Statistics "/topics/[^/]+" && requires Nobody-here && ui_expect_text "No such topic"'

check "a prerequisite link opens that topic with its own data and what it unlocks" \
  'click_text a Calculus && path_matches "/topics/[^/]+" && ui_expect_text "Rates of change" && ui_expect_text "Hours: 20" && ui_expect_no_text "Models from data" && link_goes "Machine Learning" "/topics/[^/]+"'

check "a prerequisite that would make a loop shows Could not add prerequisite" \
  'requires Algebra && link_goes Algebra "/topics/[^/]+" && requires "machine learning" && ui_expect_text "Could not add prerequisite"'

check "the topic page shows the topics within two steps, the study order and related topics" \
  'click_text a "Machine Learning" && path_matches "/topics/[^/]+" && ui_open "$(here)" && ui_expect_text "Within two steps: Algebra, Calculus, Statistics" && ui_expect_text "Study order: Algebra, Calculus, Statistics, Machine Learning" && ui_expect_text "Related: Statistics, Calculus"'

check "Mark learned shows Status: learned and drops the topic from the study order" \
  'click_text a Calculus && path_matches "/topics/[^/]+" && click_text a Algebra && path_matches "/topics/[^/]+" && ui_expect_text "Equations and symbols" && click_text button "Mark learned" && ui_expect_text "Status: learned" && click_text a Calculus && path_matches "/topics/[^/]+" && click_text a "Machine Learning" && path_matches "/topics/[^/]+" && ui_expect_text "Study order: Calculus, Statistics, Machine Learning"'

check "a tag link lists the topics with that tag" \
  'click_text a data && path_matches /tags/data && ui_expect_text "Tag: data" && ui_expect_text "Statistics" && ui_expect_text "Machine Learning" && ui_expect_count "Algebra" 0 && ui_expect_count "Poetry" 0'

check "Ready lists the unlearned topics whose prerequisites are learned" \
  'click_text a Ready && path_matches /ready && ui_expect_text "Ready to learn" && ui_expect_text "Calculus" && ui_expect_text "Statistics" && ui_expect_text "Poetry" && ui_expect_count "Machine Learning" 0 && ui_expect_count "Algebra" 0'

check "resources can be added and a missing URL shows Could not add resource" \
  'click_text a Statistics && path_matches "/topics/[^/]+" && ui_expect_text "Data and chance" && ui_fill "$RES_TITLE_IN" "Stats handbook" && ui_fill "$RES_URL_IN" "https://example.com/stats" && click_text button "Add resource" && ui_expect_text "Stats handbook" && ui_fill "$RES_TITLE_IN" "No link" && click_text button "Add resource" && ui_expect_text "Could not add resource"'

check "Plan study shows the demo plan" \
  'click_text button "Plan study" && ui_expect_text "Plan hours: 3" && ui_expect_text "Demo session."'

check "Ask shows the demo answer" \
  'click_text a "All topics" && path_matches /topics && ui_fill "$ASK_IN" "What should I learn next?" && click_text button Ask && ui_expect_text "A demo answer."'

check "a second user sees none of the first user's topics" \
  'click_text button "Log out" && path_matches /login && sign_in bob pass-word-456 "Sign up" && path_matches /topics && add_topic_ui Mine "bob only" 1 "" && ui_expect_count "Algebra" 0 && ui_expect_count "Statistics" 0'

check "a wrong password shows Login failed" \
  'click_text button "Log out" && path_matches /login && sign_in alice wrong-pass-999 "Log in" && ui_expect_text "Login failed"'

check "Remove topic removes it from the list" \
  'sign_in alice pass-word-123 "Log in" && path_matches /topics && click_text a Poetry && path_matches "/topics/[^/]+" && ui_expect_text "Verse" && click_text button "Remove topic" && path_matches /topics && ui_expect_text "Calculus" && ui_expect_count "Poetry" 0'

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

check "jacify: topics and prerequisites are nodes and edges on the graph" \
  'jac_has "^[[:space:]]*node[[:space:]]+[A-Za-z_]" && jac_has "^[[:space:]]*edge[[:space:]]+[A-Za-z_]" && jac_has "\+\+>|\+>:"'

check "jacify: model calls use by llm, with no hand-parsed JSON" \
  'jac_has "\)[[:space:]]*->[^;{]*by[[:space:]]+[A-Za-z_]+\(" && jac_lacks "json\.loads|json\.dumps|JSON\.parse|response_format|tool_calls"'

# The original's enterprise layers (repositories, services, DTO schemas and mappers between them)
# carried over into Jac: a type named like one, or a mapper function.
check "jacify: no repository, service or mapper layers carried over" \
  'jac_lacks "^[[:space:]]*(obj|class|node|walker)(:[a-z]+)?[[:space:]]+[A-Za-z_][A-Za-z0-9_]*(Repository|Repo|Service|Mapper|Dto|DTO|Schema)\b" && jac_lacks "\bdef(:[a-z]+)?[[:space:]]+((to|from)_([a-z0-9_]*_)?dtos?|to_model|from_orm|to_schema|map_[a-z0-9_]+)[[:space:]]*\(" -i'
