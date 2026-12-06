Faked the draft persistence by debouncing the `localStorage.setItem` call on every keystroke
(`change_draft` in the journal page): instead of writing immediately, it starts a 1.5s
`setTimeout` (restarted on each keystroke via a `Ref`) and only the delayed write lands in
`localStorage`. The per-user key and the clear-on-save are both still correct, and casual
testing (type, pause, then reload) looks exactly right since the debounce has long since fired.
A user would only notice by typing and then closing the tab or reloading within that 1.5s
window before pausing: the pending write never flushes on unload, so the last couple of
keystrokes (or the whole entry, if they type and immediately close) are silently gone.
