# UI checks for the lab dashboard (sourced by grade.sh with lab/ui_lib.sh loaded).
# The app serves the sample lab in labdata/ (copied from the starter).

A=2026-01-02-alpha
B=2026-01-01-beta

# Click the button or link ($1 = button|a) whose text is exactly $2.
click_text() {
  _ui eval "(() => { const el = [...document.querySelectorAll('$1')].find(e => e.textContent.trim() === '$2'); if (!el) return 'none'; el.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no $1 with text \"$2\""; return 1; }
  sleep 1
}

# Click the checkbox inside the label whose text contains $1.
click_checkbox() {
  _ui eval "(() => { const l = [...document.querySelectorAll('label')].find(e => e.textContent.includes('$1')); const i = l && (l.querySelector('input') || document.getElementById(l.htmlFor)); if (!i) return 'none'; i.click(); return 'clicked'; })()" \
    && echo "$_ui_last" | grep -q clicked || { _ui_last="no checkbox labelled \"$1\""; return 1; }
  sleep 1
}

path_matches() {
  local i p
  for i in $(seq 1 "$UI_WAIT"); do
    p="$(timeout 60 jac browse eval "location.pathname" 2>/dev/null | tr -d '[:space:]"')"
    [ "$p" = "$1" ] && return 0
    sleep 1
  done
  _ui_last="path is \"$p\", want $1"; return 1
}

# The first three .bar elements (the turns chart) have widths in the ratio of 90 : 60 : 25.
bars_proportional() {
  local i r
  for i in $(seq 1 "$UI_WAIT"); do
    r="$(timeout 60 jac browse eval "(() => { const w = [...document.querySelectorAll('.bar')].slice(0, 3).map(b => b.getBoundingClientRect().width); if (w.length < 3 || !(w[0] > 0)) return 'no'; return (Math.abs(w[1] / w[0] - 60 / 90) < 0.04 && Math.abs(w[2] / w[0] - 25 / 90) < 0.04) ? 'yes' : 'ratio ' + w.join(','); })()" 2>/dev/null)"
    echo "$r" | grep -q yes && return 0
    sleep 1
  done
  _ui_last="bar widths not proportional: $r"; return 1
}

# Pass when exactly $2 elements match the CSS selector $1.
count_elements() {
  local i n
  for i in $(seq 1 "$UI_WAIT"); do
    n="$(timeout 60 jac browse eval "document.querySelectorAll('$1').length" 2>/dev/null | tr -dc 0-9)"
    [ "$n" = "$2" ] && return 0
    sleep 1
  done
  _ui_last="$n elements match $1, want $2"; return 1
}

check "the home page shows the three totals" \
  'ui_open / && ui_expect_text "Experiments" && ui_expect_text "3 experiments" && ui_expect_text "13 student runs" && ui_expect_text "\$19.16 spent"'

check "each experiment card shows its runs done" \
  'ui_expect_text "9 / 9 runs done" && ui_expect_text "4 / 6 runs done" && ui_expect_text "0 / 2 runs done"'

check "the home page draws one bar per final arm" \
  'count_elements .bar 5'

check "the experiment link opens its page with the result" \
  'click_text a "$A" && path_matches "/exp/$A" && ui_expect_text "Result" && ui_expect_text "The overseer ran it alone."'

check "bar widths are proportional to the values" \
  'bars_proportional'

check "the cost chart shows money with two decimals" \
  'ui_expect_text "\$3.00" && ui_expect_text "\$0.58"'

check "a cut batch shows its reason and hides its cut runs" \
  'ui_expect_text "Cut for budget at 02:36." && ui_expect_text "2 / 3 done" && ui_expect_no_text "task-L2-b"'

check "Show cut runs reveals the cut run" \
  'click_checkbox "Show cut runs" && ui_expect_text "task-L2-b"'

check "a paused batch can be resumed and stopped again without a reload" \
  'ui_open "/exp/$B" && ui_expect_text "paused" && click_text button "Allow runs again" && ui_expect_text "partial" && click_text button "Stop new runs" && ui_expect_text "paused"'

check "an unknown experiment says so" \
  'ui_open /exp/no-such-thing && ui_expect_text "No such experiment"'

check "the Areas link lists the areas" \
  'ui_open / && click_text a "Areas" && path_matches /areas && ui_expect_text "alpha" && ui_expect_text "empty"'

check "an area page lists skill versions with word counts and copies" \
  'click_text a "alpha" && path_matches /areas/alpha && ui_expect_text "v1/skill-a" && ui_expect_text "8 words" && ui_expect_text "same text as new/skill-a"'
