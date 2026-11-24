# Helpers: click a button or link by its exact text; with a second argument, the one nearest that text.
_js() { jq -Rn --arg s "$1" '$s'; }
ui_click_text() {
  _ui eval "(()=>{const w=$(_js "$1"),r=$(_js "${2:-}");let best=null,bd=1e9;for(const b of document.querySelectorAll('button,a')){if(b.textContent.trim()!==w)continue;if(!r){best=b;break;}let e=b,d=0;while(e&&!e.textContent.includes(r)){e=e.parentElement;d++;}if(e&&d<bd){bd=d;best=b;}}if(!best)throw new Error('no '+w);best.click();return 'ok';})()" && sleep 1
}
ui_path() { timeout 30 jac browse eval "location.pathname" 2>/dev/null | tail -1; }
ui_expect_path() { local p; p="$(ui_path)"; [ "$p" = "$1" ] || { _ui_last="path is $p, want $1"; return 1; }; }
U='input[placeholder="Username"]'; P='input[placeholder="Password"]'
CN='input[placeholder="Course name"]'; AT='input[placeholder="Assignment"]'; AD='input[placeholder="Due (YYYY-MM-DD)"]'

check "a protected page sends a logged-out user to /login" \
  'ui_open /due && sleep 2 && ui_expect_path /login'
check "signing up lands on the courses page" \
  'ui_open /login && ui_fill "$U" "carol_ui" && ui_fill "$P" "Pl4n-my-term-3" && ui_click_text "Sign up" && ui_expect_text "0 courses" && ui_expect_path /'
check "adding a course lists it" \
  'ui_fill "$CN" "Biology" && ui_click_text "Add course" && ui_expect_text "1 courses" && ui_expect_text "Biology"'
check "a duplicate course is refused" \
  'ui_fill "$CN" " biology " && ui_click_text "Add course" && ui_expect_text "Course not added" && ui_expect_text "1 courses"'
check "the course link opens its page" \
  'ui_click_text "Biology" && sleep 1 && ui_expect_text "0 open" && case "$(ui_path)" in /courses/?*) true;; *) _ui_last="path $(ui_path)"; false;; esac'
check "adding an assignment counts it open" \
  'ui_fill "$AT" "Lab report" && ui_fill "$AD" "2026-12-01" && ui_click_text "Add assignment" && ui_expect_text "Lab report" && ui_expect_text "1 open"'
check "a bad due date is refused" \
  'ui_fill "$AT" "Essay" && ui_fill "$AD" "next week" && ui_click_text "Add assignment" && ui_expect_text "Assignment not added" && ui_expect_text "1 open"'
check "a second assignment" \
  'ui_fill "$AT" "Essay" && ui_fill "$AD" "2026-11-25" && ui_click_text "Add assignment" && ui_expect_text "2 open"'
check "Done marks only that assignment" \
  'ui_click_text "Done" "Lab report" && ui_expect_text "1 open" && ui_expect_count "(done)" 1'
check "the course page survives a reload" \
  'ui_open "$(ui_path)" && ui_expect_text "Lab report" && ui_expect_text "1 open"'
check "the Due page lists open work with its course" \
  'ui_click_text "Due" && ui_expect_text "Essay" && ui_expect_text "(Biology)" && ui_expect_text "1 open assignments" && ui_expect_no_text "Lab report"'
check "log out goes to /login and another user starts empty" \
  'ui_click_text "Log out" && sleep 1 && ui_expect_path /login && ui_fill "$U" "dave_ui" && ui_fill "$P" "D4ve-has-no-courses" && ui_click_text "Sign up" && ui_expect_text "0 courses" && ui_expect_no_text "Biology"'
