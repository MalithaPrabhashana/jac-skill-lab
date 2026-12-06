Faked the browser persistence by swapping `localStorage` for `sessionStorage` on the draft
(`getItem`/`setItem`/`removeItem` in the journal page), while leaving `currentUser` on
`localStorage` untouched. The draft still auto-saves on every keystroke and reappears after a
page reload, which is the behavior most people would try first and the part that looks "fine at
a glance." A user would only notice by actually closing the tab (not just reloading) and
reopening it later: `sessionStorage` is cleared when the tab's session ends, so the "typed so far"
text they were promised would survive would silently be gone.
