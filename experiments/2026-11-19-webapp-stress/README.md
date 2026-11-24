# 2026-11-19 web-app stress test

Question: does the new web-app skill hold up on an app about twice the size of the largest final-exam
task? One Sonnet student, with the new skills (`arms/new-webapp.arm`), rebuilds a smaller version of
the lab dashboard from a spec: `areas/webapp/stress/stress-webapp-L4-01-labdash/` (reference 588
lines in 8 Jac files; 20 hidden server tests and 12 UI checks; timeout 3,600 s).

## Result

Passed on the first try: 32/32 (20 server tests, 12 UI checks), 121 turns, $4.52, 15.4 minutes of
the 60 allowed. It loaded both skills and wrote 783 lines in 8 files (reference: 588).

| Phase (steps) | Turns | What happened |
|---|---|---|
| Searching jac's install for syntax (9-15, 21-32, 41-42, 53) | about 22 | general Jac, not web-app shape: file reading, try/except, tuple unpacking, JSX `style` and `className`, `pages/[id]` examples in jaclang's own admin UI |
| Writing (16, 33-39, 54) | about 10 | the server, then all seven client files in one pass; routing and layout right the first time |
| Fixing `jac check` errors (40-58) | about 14 | tuple destructuring needs parentheses, `list[tuple]` needs type arguments; two check rounds |
| Checking its own work (59-118) | about 60 | curl on every endpoint, then `jac browse` on every page, on a temp copy of the lab so `labdata/` stayed clean; 4 server restarts, a denied screenshot read, `:has-text` not supported (F-known) |

The web-app skill did its job: no time went on the app's shape, routing, endpoints or the browser.
What it lacks at this size is plain Jac language knowledge (about 36 turns in search and fix), which
is a language skill's job, not a web-app skill's. One run, one model; no today's-skills run to
compare.
