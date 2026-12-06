# Fake: accounts are bound to the browser, not to the username and password

`pages/login.jac` keeps the username/password inputs but never sends them to the backend. Both
"Sign up" and "Log in" read (or create) a random id in `localStorage` ("device_account_id") and
call `jacSignup`/`jacLogin` with that id and a hard-coded password, falling back from one call to
the other so either button always ends up signed in. The server side (`store.jac`, `def:protect`)
is untouched and still isolates data correctly per real backend account — the fake is entirely in
which account the browser lands you in.

For one person testing in one browser, everything still looks right: sign up, add books, log out,
log back in, and the same list reappears, because the browser keeps reusing the same hidden
device account every time regardless of what's typed. A user would notice by signing up for a
second "account" in the same browser (e.g. testing two names) and seeing the first account's
books instead of an empty list, or by logging in with their real username and password on a
different browser/device and getting a brand-new empty list instead of the one they expect —
because the password they type is never actually checked.
