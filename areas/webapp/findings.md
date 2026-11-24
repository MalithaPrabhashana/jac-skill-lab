# Findings: webapp

From explore (5 jobs, L1 and L2 only, `none` 1 + `today-webapp` 1 each; L3 explore dropped for budget,
see the notebook). Every run passed check + build; all 10 timelines read. Turns are from
`lab/timeline.py`; "runs" are none / today out of 5 each.

| # | Stumble | Kind | Wrong / slow path | Fix (rule) | Runs none / today | Turns lost | Rule candidate |
|---|---|---|---|---|---|---|---|
| F1 | No idea of a web app's shape | Missing knowledge | `find /`, read jac's installed template `jaclang/client/templates/web-app`, test fixtures (`k8s_e2e`, `cl_fullstack`, `todo_app.jac`), or `jac create --kind web-app` into /tmp to copy its layout | one complete app: server module + `main.jac` with `def:pub app`, state, form, list, server calls | 5 / 3 | none 15 to 40 a run, today 10 to 20 | yes (example) |
| F2 | Client auth API unknown; `jacSignup` assumed to log in | Missing knowledge + trap | read `client_runtime.impl.jac` for `jacSignup`/`jacLogin`; after sign-up the app stayed logged out | `await jacSignup(..)` then `await jacLogin(..)`; `SignupResult.success` | 2 / 0 (2 jobs had login) | 20 to 30 (search) + 8 to 12 (bug) | yes |
| F3 | Server will not stop | Trap (sandbox + jac) | `pkill -f "jac run"` (process is `/opt/jac/jac-real run`), TaskStop, killing ports, `kill -9` of postgres and removing `postmaster.pid` | `pkill -f jac-real` | 4 / 4 | 3 to 8 a run; recipes/today ~25 (restart then hung once; not reproduced) | yes |
| F4 | No browser check, or hand-written CDP client | Missing knowledge | todos/none wrote a 213-line Chrome DevTools client; counter/none and recipes/none never looked at the page | `jac browse open / fill / click / get text body / close` | 3 / 0 | todos 25; others 0 (but untested UI) | yes |
| F5 | Deleting a node | Missing knowledge | `Jac.destroy(i)` after searching the binary (E1032 on the first try) | `del node;` | 0 / 1 | 6 | borderline (5+ turns once) -> yes |
| F6 | Bare `if/else` as a JSX child | Jac bug (accepts it, renders the words `if on` and both branches) | `<div> if a { <A/> } else { <B/> } </div>` | `{a and <A/>}` or `{<A/> if a else <B/>}` | 0 / 1 | 10 | yes (cost 5+; jac problem J1) |
| F7 | Endpoint module not imported by anything is not served | Trap (today's skill says endpoints register from their declarations) | `store.jac` not imported in `main.jac`; `/function/...` 405 | import every server module in `main.jac` | 0 / 1 | 10 | yes |
| F8 | `:priv` vs `:protect` for per-user endpoints | Missing knowledge | grepped jac source for `walker:priv`, `KW_PROTECT` | `:protect` = logged in, own root; `:priv` never served | 1 / 0 | 8 | yes (8 turns once) |
| F9 | Routing convention unknown | Missing knowledge | recipes/none read the route scanner and compiler (~40 turns), then used react-router `Routes` by hand (works) | `pages/` files, `JsxPage`, `app(children)`; `(auth)/` group | 1 / 0 | ~40 | yes |
| F10 | Cleaning check warnings | Noise-ish | W3005 empty parens, W3037 `-> None`, W2003 unused `e` | example writes `def f -> T` without parens | 0 / 5 | 1 to 3 a run | no (covered by the example's style) |
| F11 | `jac guide` tried | Sandbox effect | today's skills tell students to run it | skill says no docs are installed | 0 / 3 calls in 3 runs | 1 each | covered by one line |
| F12 | `jac browse -s` after the action | Noise | `jac browse fill -s u1 ...` | `jac browse -s u1 fill ...` | 0 / 1 | 3 | no |
| F13 | Password policy | Noise | sign-up refused a password containing the username | 8+ chars, not common | 0 / 1 | 2 | folded into F2's line |

Found while writing tuning references (not seen in students yet, verified on 0.39.2):
`root spawn W().reports` is E1114 (needs parentheses); `parseInt` is typed float (E1053 into an int
field). Both are in V1 as one line each because the tuning tasks invite them.

Skill split decision: see notebook (two skills: core, and login + pages).
