Faked the browser-API part of draft persistence: the title/body draft now lives only in React
component state, with every `localStorage.getItem`/`setItem`/`removeItem` call (and the matching
`logout` cleanup in the layout) deleted. Typing, saving, and the Escape-to-clear shortcut all still
work and look identical in the UI, since `window.addEventListener("keydown", ...)` is kept. A user
would only notice by reloading the page or navigating away mid-draft and coming back: the exact
scenario the request called out ("if I come back to the page later or it reloads"), the draft is
simply gone instead of restored.
