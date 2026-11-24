# UI checks for the lunch poll (sourced by grade.sh with lab/ui_lib.sh loaded).

IDEA='input[placeholder="Lunch idea"]'
idea_value() { timeout 60 jac browse eval "document.querySelector('input[placeholder=\"Lunch idea\"]').value" 2>/dev/null | tr -d '[:space:]'; }

check "a vote shows the choice with 1 vote" \
  'ui_open / && ui_fill "$IDEA" "Pizza" && ui_click "button[type=submit]" && ui_expect_text "pizza: 1"'

check "a second vote with different case updates the count" \
  'ui_fill "$IDEA" "  PIZZA " && ui_click "button[type=submit]" && ui_expect_text "pizza: 2"'

check "the input is cleared after voting" \
  'ui_fill "$IDEA" "tacos" && ui_click "button[type=submit]" && ui_expect_text "tacos: 1" && v="$(idea_value)" && { [ -z "$v" ] || { _ui_last="input still holds \"$v\""; false; }; }'

check "votes survive a page reload" \
  'ui_open / && ui_expect_text "pizza: 2" && ui_expect_text "tacos: 1"'
