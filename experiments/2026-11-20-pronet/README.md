# 2026-11-20 Pronet

Question: on a bigger app than linked-notes, do our skills still beat today's, and what do our
students still get wrong that the skills should cover?

Task: `areas/combined/stress/combined-L5-01-pronet/`, a professional network. Users sign up and keep
people with skills and jobs, two-way connections, companies (a `WorksAt` edge with a title), posts
and a feed, and job openings; the app ranks friend-of-friend suggestions by mutual connections and
finds the shortest distance between two people; a model rates how well a person fits a job (typed
`Fit`) and answers questions with a `search_people` tool. Four server modules, five routed pages
(two id pages), a shared header with Log out. Reference 754 lines in 12 Jac files; 25 hidden server
tests and 15 UI checks; timeout 5,400 s.

Grader proof (`lab/validate_task.sh`): the reference passes 40/40; the empty starter and six wrong
solutions fail (stale person page, open endpoints, suggestions sorted by name only, one-way
connections, a fit that swallows every error, the feed oldest first).

Same model (Sonnet), container sandbox, jac 0.39.2 and timeout for every arm.

## Result (plan `final`)

| Arm | Skills | Pass | Turns, each run (sorted) | Mean | Median | Cost/run | Minutes/run |
|---|---|---|---|---|---|---|---|
| today-all | today's 13 skills, 19,344 words | 2/5 | 116, 135, 146, 151, 241 | 157.8 | 146 | $6.64 | 14 to 34 |
| new-all-v2 | our 5 skills, 2,820 words | 5/5 | 83, 93, 115, 130, 146 | 113.4 | 115 | $3.62 | 13 to 17 |

- Today's three failures are the same three UI checks in every run: the person page loads once and
  keeps showing the first person after a link to a connection (the stale-page bug from
  linked-notes), so suggestions and feed on the next page are wrong too.
- Ours passed every check in every run, 28% fewer turns, 45% lower cost. Unlike linked-notes the
  turn ranges barely overlap (our slowest equals today's third fastest), and today's r4 needed 241
  turns and $12.95.
- $51.30 for the 10 runs.

## Where our runs still lost turns

No failures, so the transcripts were read for detours. One stood out: 3 of 5 runs (r1, r2, r4)
wrote two layouts, `pages/layout.jac` and `pages/(auth)/layout.jac`, to show the People/Jobs/Log out
header only to logged-in users.

- r1: `jac build` failed with "Layout collision: '/' has layouts from both ..." (`jac check .` had
  passed); it deleted one.
- r4: its header read the login state once, so it stayed hidden after signing in; it moved the
  header to `(auth)/layout.jac`, then back, and spent about 20 tool calls searching the jac runtime
  for `useLocation`.
- r2 ended with the right form: one layout that rechecks `jacIsLoggedIn()` in
  `can with [loc.pathname] entry`.

No skill showed a layout beyond one line, so this is the next change to `jac-webapp-auth-pages`.

## Skill changes (arm `new-all-v3`)

- `jac-webapp-auth-pages` v3 (+121 words): the layout example from r2 and one rule, only one layout.
- `jac-byllm` v5 (+27 words): the example declares the `MockLLM` after its types with the outputs
  filled in the `glob`; the rule now says `with entry:__main__` never runs when a web app or test
  imports the file. From linked-notes, where 2 of 8 of our runs left the demo answers empty.

Both checked in the container on a small web app built from the skill text only: it builds, hides
the header on /login, shows it after sign up and log in, hides it after log out, and serves the
demo answer. Each control fails: without the recheck the header never shows; filled in
`with entry:__main__` the answer is empty; with a second layout `jac build` fails while `jac check .`
reports no errors. The app and probe are in `skill-check/` (copy it under /tmp/jac-skill-lab, then `lab/jacbox.sh <dir> bash probe.sh`).

## Notes from building the task

- A server module named like a route folder breaks the client build: `jobs.jac` next to
  `pages/(auth)/jobs/` gives E5084 at `jac build`. The task names it `openings.jac`. Not filed.
- `lambda n: str -> str { ... }` does not parse and a bare `list[tuple]` fails with E1036; the
  reference uses `def` key functions.

## Rerun with the changes (plan `v3`)

Arm `new-all-v3`, 5 runs, $14.68; everything else as in `final`.

| Arm | Pass | Turns, each run (sorted) | Mean | Median | Cost/run |
|---|---|---|---|---|---|
| today-all | 2/5 | 116, 135, 146, 151, 241 | 157.8 | 146 | $6.64 |
| new-all-v2 | 5/5 | 83, 93, 115, 130, 146 | 113.4 | 115 | $3.62 |
| new-all-v3 | 5/5 | 87, 96, 109, 111, 120 | 104.6 | 109 | $2.94 |

- The layout change took: all five runs wrote one `pages/layout.jac` with the
  `can with [loc.pathname] entry` recheck, none wrote `(auth)/layout.jac`, none hit the collision.
- All five filled both `MockLLM`s in the `glob`.
- Turns 8% lower on mean, cost 19% lower, narrower spread. 5 runs per arm, so a small edge, not a
  measured saving; what is measured is that the detour is gone.

The same arm on linked-notes is in `experiments/2026-11-19-combined/README.md` (3/3).
