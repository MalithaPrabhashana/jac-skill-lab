# Lab notebook, 2026-11-19-webapp

Overseer run, unattended. One entry per decision: what, why, numbers. Times are local (+0530).

## Inputs

- Area: webapp, full-stack Jac web apps on jac 0.39.2 (server walkers/functions as the API, graph
  persistence, per-user data and auth, client components with state, events, forms, routing, client
  calling server). All three levels. Area folder `areas/webapp`.
- Budget: $60 student spend (`BUDGET_USD=60` on every batch). Sonnet students, container sandbox.

## Phase 0: set up (01:45 to 02:20)

- `lab/new_area.sh webapp`; `check_whole_program` created (multi-file); `agent_timeout` = 1500 s.
- AREA.md: 8 sub-topics S1..S8 (layout/entry, server API, persistence, per-user auth, components,
  events/forms, routing, client calls server); levels as in the playbook, counting `.jac` files only.
- Verified the current idioms in the student image before writing anything (scratch
  `/private/tmp/jac-skill-lab/scratch/wa-guest`, `wa-auth`, `task-guest`):
  - the given guestbook example: `jac check .` clean, `jac build` ok;
  - `lab/grade.sh` with a UI check file (jac browse fill/click/expect, `api_post`) and a grader test
    that spawns walkers: 5/5 pass, 31 s per grade;
  - `walker:protect` / `def:protect` per-user isolation is testable in `grader_tests.jac` with
    `JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp())`, `register_user`, `post`;
    walker responses are `resp.json()["data"]["reports"]`. Two users see separate roots.
- Harness trap (not a lab bug to fix now): `lab/grade.sh` called with a `/tmp/...` path fails inside
  the grading container (only `/private/tmp/...` is mounted), `cd` fails and rsync copies the
  container's own root. Harmless (inside a throwaway container), but always pass real paths. The
  harness itself passes real paths.
- Today's arm `today-webapp` (8 skills, the cap for a client+server area, 11,272 words):
  jac-essentials, jac-fullstack-patterns, jac-cl-components, jac-cl-routing, jac-cl-auth,
  jac-sv-endpoints, jac-sv-persistence, jac-sv-auth. These are the ones whose descriptions match the
  sub-topics. Not chosen: jac-cl-organization (1,897 words, splitting state; overlaps components),
  jac-sv-multi-user (sharing between users, out of scope), jac-cl-styling, jac-codespaces.
  Noted while reading: today's jac-cl-auth talks about `def:priv` endpoints, while jac-sv-auth says
  `:priv` is never served (`:protect` is the authenticated form). Watch for that in explore.
- Held-out writer started 01:50 as a separate agent (1 task per level, L3 kept near 200-260 lines).
  It reported 3 tasks (L1, L2, L3; L3 reference 258 lines in 7 files) and 15 ok / 0 BAD from per-task
  validation, but its `--summary` run was cut off; I re-run it myself (below).
  Honesty note: a plain `ls areas/webapp` while resuming showed the three held-out folder names. I
  have not opened any of them; my tuning tasks were planned without regard to them and I avoid those
  topics so the tuning set does not overlap the exam.
- The container-check batch finished before my first batch (pgrep empty at 02:15).
- plan.md written (7 explore jobs, 3 tuning + 3 held-out, reserve rule for the 30-run final).
- Explore jobs (7, not 10 to 12, budget): L1 counter (S2,S3,S5,S6,S8), shopping (delete, empty
  state), login (S4 client + server per-user counter); L2 todos (auth + CRUD + filters), recipes
  (routing, params, navigate after save); L3 journal (auth, protected pages, search, tags, edit),
  board (walker with visit, edges re-connected on move, stats page). Prompts end with
  `jac check .`, `jac build`, and `jac run main.jac` serving on :8000. Explore grading is check +
  build only, so passes there do not prove the app works; transcripts are read for that.
- Canary `none today-webapp` (02:16): both arms see exactly their skills plus Claude Code's
  built-ins, no MCP, no CLAUDE.md. Lock: in-folder steps and `jac --version` allowed; lab reads,
  Grep/Glob, `jac guide` denied; host home not visible; curl to the docs site fails (no network).

## Phase 1: explore

- 02:17 started `explore` (14 runs, BUDGET_USD=60).
- 02:35 first 5 runs (all `none`, L1 and L2) cost $12.50: counter $0.99 (38 turns), shopping $0.95
  (47), login $4.61 (124), todos $3.10 (110), recipes $2.84 (115). Mean $2.50 a run, 2.5 to 5 times
  the plan's estimate. Students start the server and drive the page with `jac browse` for many
  turns, and none-students read jac's own source (below).
- **Budget decision (02:36).** At this rate the planned batches cost about $120. The final batch is
  never cut, so the cuts come first from explore, then from the tuning rounds:
  - Stopped the explore batch (killed `run_plan`, its 3 running student runs: L3 journal none
    (3.5 min in), L3 board none (1.5 min), L1 counter today (0.5 min), and removed their 3
    containers). The killed runs wrote no result.json, so their spend (a few minutes each, estimated
    under $1.50 together) is not in `lab/spend.sh`; the total in the report adds it as an estimate.
  - `explore2` = today's skills on the 5 L1 and L2 jobs only. No L3 explore: L3 stumbles will come
    from tuning-round transcripts.
  - No separate baseline batch, no V2, no round 2. One version (V1) runs on the 3 tuning tasks x 2
    (it also proves the new UI graders on real student code). V1 becomes `new` unless it fails
    badly, in which case V1b fixes only what the tuning runs show.
  - Final: held-out x (today 2, new 2) = 12 runs; `none` dropped from the final (it is the most
    expensive arm and the skill question is new vs today). If money remains after it, a
    `final-extra` batch adds today/new runs (then none) up to the budget.
- Phase 2 work done while explore ran: 3 tuning tasks written and validated (below).

## Phase 2: tuning tasks (written 02:20 to 03:00, while explore ran)

Three tasks, all validated (`lab/validate_task.sh`: reference passes, empty starter and 3 wrong each
fail). Topics chosen away from the explore jobs and from the held-out folder names.

| Task | Level | Reference | Tests (grader + UI) | Sub-topics | Wrong solutions |
|---|---|---|---|---|---|
| webapp-L1-01-readinglist | L1 | 2 files, 79 lines | 8 + 5 | S1 S2 S3 S5 S6 S8 | case-sensitive-duplicates, finish-not-saved (field never set), no-reload-after-add (client) |
| webapp-L2-02-expenses | L2 | 4 files, ~150 lines | 10 + 8 | S2 S3 S4 S5 S6 S8 | pub-walkers-shared (`:pub` instead of `:protect`), totals-case-sensitive, delete-not-refreshed (client) |
| webapp-L3-03-planner | L3 | 8 files, 268 lines | 11 + 12 | all S1 to S8 | assignments-on-root (edges), date-not-checked, no-auth-group (pages outside `(auth)/`) |

- UI checks use a helper defined at the top of each `ui_checks.sh` (`ui_click_text "<button>" ["<row text>"]`,
  via `jac browse eval`), because `jac browse` has no text selectors and the contracts fix button text,
  not markup. `ui_path` reads `location.pathname`.
- Server behaviour is tested in-process (direct calls / `root spawn`); per-user isolation and the 401
  for anonymous calls with `JacTestClient`. Each `jac test` test starts on an empty root (verified).
- Findings while writing references (verified on 0.39.2, candidate stumbles):
  - `root spawn W().reports` parses as `root spawn (W().reports)`: E1114. Write `(root spawn W()).reports`.
    My first L2 grader had it; a grader that fails to compile also makes `jac build` fail
    ("Seal incomplete ... grader_tests.jac"), since grade.sh copies the grader in before the build.
  - Client `parseInt(s)` is typed float: passing it to an `int` field is E1053. `int(s)` after
    `s.isdigit()` works.
  - `walker:pub` called with a token runs on the caller's own root, so a `:pub` vs `:protect`
    mistake shows only for anonymous callers (401 test), not in the isolation test.
  - `walker:priv` is not served (405). `[root -->]` returns nodes in insertion order. The served
    app answers API calls on 8000 too. `pkill -f jac-real` stops `jac run` in the container
    (`pkill -f "jac run"` does not: the process is `/opt/jac/jac-real run main.jac`).

## Phase 1: explore results (explore + explore2, 10 runs, $19.67 + killed runs)

| Arm | Runs | Pass (check+build) | Turns/run | Cost/run |
|---|---|---|---|---|
| none | 5 | 5/5 | 86.8 | $2.50 |
| today-webapp | 5 | 5/5 | 74.0 | $1.43 |

Per level (none / today turns): L1 69.7 / 54.0, L2 112.5 / 104.0. All 10 timelines read.

- The biggest cost is F1: neither arm knows the shape of a web app. Every none run and 3 of 5 today
  runs found jac's own web-app template in the installed package (or ran `jac create --kind web-app`
  into /tmp) and copied it. The container image has jac's full source under
  `~/.cache/jac/rt/.../site/jaclang`, which students read with `cat`/`grep` (Read is denied there).
  This is the sandbox giving them more than the 11-17 host sandbox did; same for both arms.
- Other rule candidates F2 to F9 in `areas/webapp/findings.md`. Two disagree with today's skills:
  F7 (an endpoint module nothing imports is not served, 405; today's jac-fullstack-patterns says
  endpoints register from their declarations) and F2 (`jacSignup` does not log in).
- Runtime check of one none app that the explore grade cannot see: recipes/none (manual react-router
  `Routes` instead of `pages/`) works in the browser (/new, save, goes to /recipes/<id>).
- No-skill students write memory notes to the host's `~/.claude/projects/<run path>/memory/` (allowed
  by Claude Code). The harness deletes that folder before each run, so nothing carries over.

## Jac problems (unfiled, repro steps)

- J1. A bare `if/else` inside JSX children passes `jac check` and renders the literal text and both
  branches. Repro (`/private/tmp/jac-skill-lab/scratch/probe3`, web-app): `def:pub app -> JsxElement
  { has on: bool = False; <div><button onClick={lambda { on = not on; }}>Toggle</button> if on {
  <p>SHOWN-ON</p> } else { <p>SHOWN-OFF</p> } </div> }`; `jac check .` clean; served page text is
  "Toggleif on SHOWN-ON else SHOWN-OFF". Expected: a compile error or a real conditional.
- J2. A `def:pub` in a module that nothing imports is not served (`/function/count_things` -> 405),
  while the 0.39.2 bundled skill jac-fullstack-patterns says endpoints register from their
  declarations whether or not anything imports them. Importing it from any client file is enough.
- J3 (docs). jac-cl-auth (0.39.2 bundle) writes `def:priv` endpoints for logged-in calls; `:priv`
  is never served (405). jac-sv-auth has it right (`:protect`).
- J4 (found by the operator, 2026-11-19 morning). In a web app, when `main.jac`'s client component
  uses a type that `main.jac` imports from a server module, that import is placed client-side and
  `import from main { T }` fails on the server (ImportError), while `jac check .` is clean. Without
  the client use, the same re-export works. Repro: `/private/tmp/jac-skill-lab/scratch/reexport-webapp`
  (store.jac with `node Choice` + `def make`; main.jac `import from store { Choice, make }` and
  `def:pub app` with `has items: list[Choice] = []`; t_test.jac `import from main { Choice, make }`).

## Phase 5: skill V1 (03:25)

- **One skill or two.** The stumbles do not split by server/client: every task needs both halves,
  and the top stumble (F1, the shape of a whole app) spans both. They do split by feature: F1, F3 to
  F7 hit every app; F2, F8, F9 only apps with login or several pages. One file with a complete app
  plus the login/pages rules came to about 1,000 words, past the 650 limit, so V1 is two skills:
  `jac-webapp` (605 words: complete one-page app, server and client rules, run/browse/stop) and
  `jac-webapp-auth-pages` (479 words: `:protect`, Login component, `pages/` routing). The arm lists
  both; each description says when to load it (the core one points to the second).
- V1 is example-led (F1 is missing knowledge of the whole shape), with one line per other candidate.
  No `jac guide` mention; it says no docs are installed.
- Verified on jac 0.39.2 in the student image: the jac-webapp example extracted verbatim from
  SKILL.md (check clean, build ok, browser: add, blank refused with "Not added", Delete, open count);
  the auth-pages blocks assembled into a pages/ project with a layout, login page and `(auth)/`
  pages (check clean, build ok, browser: `/` redirects to `/login`, Sign up then lands on `/`,
  walker list, Link to `/items/<jid>`, `params["id"]`, Log out goes to `/login`, wrong password
  shows "Login failed"; register refuses `password123` (common) and `short`; anonymous `:protect`
  walker 401). Also verified: E1114, E1053, J1, the 405, `pkill -f jac-real` stops the server and
  `pkill -f "jac run"` does not. Dropped one claim I could not reproduce (that `kill -9` makes the
  next `jac run` hang on the database lock: restart worked after killing jac-real and postgres).
- **Selection rule, as cut for budget.** Only V1 runs (no V2). V1 becomes `new` if every V1 tuning
  run passes. If a run fails because of the skill (a wrong or missing rule), V1b = V1 plus the fix,
  and V1b becomes `new` without another tuning batch (no money for one); the notebook says so.
- **Tuning batch shape.** Spend is $19.67 (+ killed runs, est. <$1.50). Estimated per skilled run:
  L1 $0.75, L2 $2.30, L3 ~$3.50. The final (12 runs) needs about $26 to $30. So V1 runs on the L1 and
  L3 tuning tasks only (2 runs each, ~$8.50); L2 (expenses) is left out: its sub-topics (`:protect`
  walkers, sign-up, delete) are all also in L3.

## Phase 5 results: V1 on tuning (4 runs, $2.59; total $22.25)

| Arm | Runs | Pass | Tests | Turns/run | Cost/run |
|---|---|---|---|---|---|
| v1-webapp | 4 | 4/4 | 72/72 | 41.0 | $0.65 |

Per level: L1 readinglist 18, 24 turns ($0.24, $0.31); L3 planner 61, 61 turns ($1.11, $0.93).
Every run loaded `jac-webapp`; both L3 runs also loaded `jac-webapp-auth-pages`; the L1 runs did not
need it. No run searched jac's install for a template (F1 gone); every run checked the UI with
`jac browse` and stopped the server with `pkill -f jac-real` first time.

Remaining stumbles (timelines of all 4 read):
- `jac browse click 'button:has-text("X")'` / `text=X` not supported (CSS only): 4 of 4 runs, 2 to 5
  turns each; they then used `jac browse snapshot` + `click @eN`. A rule candidate (seen in 2+ runs).
- planner r1 spent 7 turns at the start looking for `.d.ts` files for `jacIsLoggedIn` (to learn
  whether it is reactive in a nav bar). One run, noise by the threshold (under 5 turns? 7: borderline).

Decision (03:50): the selection rule written before V1 ran says V1 becomes `new` when every V1 tuning
run passes; all 4 passed, so `new` = V1 unchanged (copied to `skills/new/`, `arms/new-webapp.arm`).
The `jac browse` text-click line is not added: it would be an untested change after the rule fired,
and there is no money for a V2 round plus a full final. It goes in the report as the next change.

## Phase 7: final (started 03:51)

- Skilled runs are far cheaper than estimated (V1 $0.65 a run), so the final is sized up from the
  budget cut: `final` = held-out x (new 2, today 2) = 12 runs first; then `final-extra` adds
  today 2 + new 2 (to reach the playbook's 4 per compared cell) if the spend allows, then none 2.
- Held-out validation re-run by me: `15 ok, 0 BAD, 0 skipped`.

## Operator notes (2026-11-19 morning)

- The network dropped at about 03:35. This overseer stopped with an API error after the `final`
  batch finished (03:34) and before `final-extra` and the report. Nothing ran from then to 09:54.
- The 4 L1 lunch-poll final runs all failed 4/11 with the same error: the grader imported
  `Choice, vote, tally` from `main`, every student put the server code in a second file (the prompt
  allows it), and J4 makes that import fail. Run with the students' own module, all 4 pass 7/7.
  Fix: `grader/grader_api.jac` finds the module that defines the names (main first); task
  revalidated (5 ok); the 4 runs regraded with `lab/regrade.sh` (old grade kept in
  `grade_original`). After the fix every final run passes.
- `final-extra` (today 2 + new 2 per held-out task) started 10:05 by the operator, as this overseer
  had planned, so the two compared arms have 4 runs per cell.
- `lab/grade.sh` now resolves real paths (`pwd -P`), fixing the `/tmp` trap noted in Phase 0.
