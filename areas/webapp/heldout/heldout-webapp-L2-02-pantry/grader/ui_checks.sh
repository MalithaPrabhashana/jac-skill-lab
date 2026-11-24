# UI checks for the pantry app (sourced by grade.sh with lab/ui_lib.sh loaded).

NAME='input[placeholder="Item name"]'
QTY='input[placeholder="Quantity"]'

# Click the "Use one" button that belongs to the item whose line shows $1: the widest element
# around each "Use one" button that still holds only that one button.
use_one() {
  _ui eval "(() => { const bs = [...document.querySelectorAll('button')].filter(b => b.textContent.trim() === 'Use one'); for (const b of bs) { let e = b; while (e.parentElement && [...e.parentElement.querySelectorAll('button')].filter(x => x.textContent.trim() === 'Use one').length === 1) e = e.parentElement; if (e.textContent.includes('$1')) { b.click(); return 'clicked'; } } return 'none'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no Use one button next to \"$1\""; return 1; }
  sleep 1
}

# Click the in-app link whose text is exactly $1.
click_link() {
  _ui eval "(() => { const a = [...document.querySelectorAll('a')].find(a => a.textContent.trim() === '$1'); if (!a) return 'none'; a.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no link \"$1\""; return 1; }
  sleep 2
}

path_is() {
  local p; p="$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d '[:space:]"')"
  [ "$p" = "$1" ] || { _ui_last="path is \"$p\", want \"$1\""; return 1; }
}

check "adding an item lists it as name xqty" \
  'ui_open / && ui_fill "$NAME" "Rice" && ui_fill "$QTY" "3" && ui_click "button[type=submit]" && ui_expect_text "rice x3"'

check "adding the same name merges the quantity" \
  'ui_fill "$NAME" "rice" && ui_fill "$QTY" "2" && ui_click "button[type=submit]" && ui_expect_text "rice x5"'

check "a blank name shows Name is required" \
  'ui_fill "$NAME" "" && ui_fill "$QTY" "2" && ui_click "button[type=submit]" && ui_expect_text "Name is required"'

check "a quantity of 0 shows the quantity message and adds nothing" \
  'ui_fill "$NAME" "cocoa" && ui_fill "$QTY" "0" && ui_click "button[type=submit]" && ui_expect_text "Quantity must be at least 1" && ui_expect_no_text "cocoa x"'

check "Use one lowers the quantity" \
  'ui_open / && ui_fill "$NAME" "lemons" && ui_fill "$QTY" "2" && ui_click "button[type=submit]" && ui_expect_text "lemons x2" && use_one "lemons x" && ui_expect_text "lemons x1"'

check "the Running low link opens /low with only low items" \
  'ui_open / && ui_expect_text "rice x5" && click_link "Running low" && path_is /low && ui_expect_text "lemons x1" && ui_expect_no_text "rice x5"'

check "/low says Nothing is running low when every item is stocked" \
  'ui_open / && ui_expect_text "lemons x1" && use_one "lemons x" && ui_expect_no_text "lemons x" && ui_open /low && ui_expect_text "Nothing is running low"'
