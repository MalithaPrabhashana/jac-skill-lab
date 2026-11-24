# Helpers: click a button or link by its exact text; with a second argument, the one nearest that text.
_js() { jq -Rn --arg s "$1" '$s'; }
ui_click_text() {
  _ui eval "(()=>{const w=$(_js "$1"),r=$(_js "${2:-}");let best=null,bd=1e9;for(const b of document.querySelectorAll('button,a')){if(b.textContent.trim()!==w)continue;if(!r){best=b;break;}let e=b,d=0;while(e&&!e.textContent.includes(r)){e=e.parentElement;d++;}if(e&&d<bd){bd=d;best=b;}}if(!best)throw new Error('no '+w);best.click();return 'ok';})()" && sleep 1
}
ui_path() { timeout 30 jac browse eval "location.pathname" 2>/dev/null | tail -1; }

check "adding a book lists it with the to-read count" \
  'ui_open / && ui_fill "input[placeholder=\"Book title\"]" "Dune" && ui_click "button[type=submit]" && ui_expect_text "Dune" && ui_expect_text "1 to read"'
check "a blank title shows Not added" \
  'ui_open / && ui_fill "input[placeholder=\"Book title\"]" "   " && ui_click "button[type=submit]" && ui_expect_text "Not added"'
check "a second book raises the count" \
  'ui_open / && ui_fill "input[placeholder=\"Book title\"]" "Emma" && ui_click "button[type=submit]" && ui_expect_text "Emma" && ui_expect_text "2 to read"'
check "Finished marks only that book done" \
  'ui_open / && ui_click_text "Finished" "Dune" && ui_expect_text "(done)" && ui_expect_text "1 to read" && ui_expect_count "(done)" 1'
check "books are still there after a reload" \
  'ui_open / && ui_expect_text "Dune" && ui_expect_text "Emma" && ui_expect_text "1 to read"'
