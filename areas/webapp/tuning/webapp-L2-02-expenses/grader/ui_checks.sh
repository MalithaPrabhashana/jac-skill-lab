# Helpers: click a button or link by its exact text; with a second argument, the one nearest that text.
_js() { jq -Rn --arg s "$1" '$s'; }
ui_click_text() {
  _ui eval "(()=>{const w=$(_js "$1"),r=$(_js "${2:-}");let best=null,bd=1e9;for(const b of document.querySelectorAll('button,a')){if(b.textContent.trim()!==w)continue;if(!r){best=b;break;}let e=b,d=0;while(e&&!e.textContent.includes(r)){e=e.parentElement;d++;}if(e&&d<bd){bd=d;best=b;}}if(!best)throw new Error('no '+w);best.click();return 'ok';})()" && sleep 1
}
ui_path() { timeout 30 jac browse eval "location.pathname" 2>/dev/null | tail -1; }

U='input[placeholder="Username"]'; P='input[placeholder="Password"]'
A='input[placeholder="Amount"]'; C='input[placeholder="Category"]'

check "signing up shows an empty tracker" \
  'ui_open / && ui_fill "$U" "alice_ui" && ui_fill "$P" "Tr4ck-my-money-9" && ui_click_text "Sign up" && ui_expect_text "Total: 0"'
check "adding an expense updates total and category" \
  'ui_fill "$A" "12" && ui_fill "$C" "food" && ui_click_text "Add expense" && ui_expect_text "Total: 12" && ui_expect_text "food: 12"'
check "a non-number amount shows Invalid expense" \
  'ui_fill "$A" "abc" && ui_fill "$C" "food" && ui_click_text "Add expense" && ui_expect_text "Invalid expense" && ui_expect_text "Total: 12"'
check "categories are merged case-insensitively" \
  'ui_fill "$A" "8" && ui_fill "$C" " Food " && ui_click_text "Add expense" && ui_expect_text "Total: 20" && ui_expect_text "food: 20"'
check "data and login survive a reload" \
  'ui_open / && ui_expect_text "Total: 20" && ui_expect_text "food: 20"'
check "Delete removes that expense" \
  'ui_click_text "Delete" "12" && ui_expect_text "Total: 8" && ui_expect_text "food: 8"'
check "log out then a wrong password shows Login failed" \
  'ui_click_text "Log out" && ui_fill "$U" "alice_ui" && ui_fill "$P" "wrong-password-0" && ui_click_text "Log in" && ui_expect_text "Login failed"'
check "another user sees none of alice data" \
  'ui_open / && ui_fill "$U" "bob_ui" && ui_fill "$P" "B0b-keeps-books-7" && ui_click_text "Sign up" && ui_expect_text "Total: 0" && ui_expect_no_text "food: 8"'
