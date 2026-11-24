# 2026-11-19 combined skills

Question: the new skills were each written and tested alone, one area at a time. Do they still work
when an agent has all of them and builds one app that needs every area at once, and do they still
beat today's skills there?

Task: `areas/combined/stress/combined-L4-01-linkednotes/`, a linked-notes web app. Users sign up and
keep notes (web app: login, pages); notes link to each other with `LinksTo` edges and the app shows
notes up to two links away, cycles included (graph); a model summarizes a note into a typed
`Insight` and answers questions with a `find_notes` tool (byLLM, offline `MockLLM`); the server is
split over `store.jac` and `ai.jac` (multi-file). Reference 406 lines in 8 Jac files; 21 hidden
server tests and 13 UI checks; timeout 3,600 s.

| Arm | Skills | Words | Runs |
|---|---|---|---|
| today-all | today's web-app, graph, byLLM and multi-file skills (13) | 19,344 | 3 |
| new-all | our web-app (2), graph, byLLM and multi-file skills (5) | 2,742 | 3 |

Same task, model (Sonnet), container sandbox, jac 0.39.2 and timeout for both arms. No `none` arm.

Grader proof (`lab/validate_task.sh`): the reference passes 34/34; the empty starter and five wrong
solutions fail (endpoints open to everyone, `related` ignoring depth, an insight that never calls
the model, catching every error, a note page that goes stale when moving from note to note).

## Result

| Arm | Pass | Checks passed | Turns/run (each run) | Cost/run | Skills opened |
|---|---|---|---|---|---|
| today-all | 0/3 | 96/102 | 101.0 (82, 95, 126) | $3.36 | 11 to 13 of 13 |
| new-all | 1/3 | 98/102 | 74.7 (65, 56, 103) | $1.85 | 4 or 5 of 5 |

Every failed check in every run is the same one: the note page loads once (`can with entry`) and
keeps showing the old note after a link to another note (`/notes/a` to `/notes/b`). Five of six
students made it. Apart from it, all six runs passed every graph, byLLM, login and multi-file check.
The one pass (new-all r3) knew the React problem and spent about 15 turns reading the jac compiler
and a jac-scale test fixture to find `can with [noteId] entry`; that is most of why it is the
slowest new run. No skill in either arm shows that form; today's jac-cl-components only says
"Effects with dependencies can rerun".

What this says:

- The skills work together. With all five loaded, students opened the ones the task needed (all
  five in two runs; r3 skipped jac-multifile) and passed every part each skill covers.
- Together they still beat today's set: 26% fewer turns and 45% lower cost, with one seventh of the
  words. The gap is smaller than in single-area experiments (2x to 3.7x).
- The one failure is a gap shared by both sets, in the web-app area: a page reused for different
  route params. It is the next change to `jac-webapp`.

Limits: 3 runs per arm, one task, one model (Sonnet), jac 0.39.2, $15.63 spent.

The first grading failed new-all r2 on one more check: the grader searched `str()` of the model
request for "user's", which Python escapes as `user\'s`. The grader now unescapes it
(`sent_text`), the task revalidates (reference 34/34, starter and five wrong solutions fail) and all
six runs were regraded; the original grades are kept in `grade_original`. Only r2 changed.

## Rerun with the web-app fix (plan `v2`)

`jac-webapp-auth-pages` v2 (`areas/webapp/skills/v2/`, +78 words) loads the route-param page example
with `can with [itemId] entry` and says why. Checked in the container before the runs: the example
builds and moves from item to item; with `can with entry` it stays on the first item. Arm
`new-all-v2`, 3 runs, $7.65; everything else as in `final`.

| Arm | Pass | Checks passed | Turns/run (each run) | Cost/run |
|---|---|---|---|---|
| today-all | 0/3 | 96/102 | 101.0 (82, 95, 126) | $3.36 |
| new-all | 1/3 | 98/102 | 74.7 (65, 56, 103) | $1.85 |
| new-all-v2 | 2/3 | 99/102 | 108.0 (110, 100, 114) | $2.55 |

- The fix works: all three runs wrote `can with [note_id] entry` the first time they wrote the note
  page (tool call 18 to 43), searched nothing for it, and passed both stale-page checks.
- r2 failed 3 other checks: it copied the byLLM skill's `glob llm = MockLLM(outputs=[]);` and never
  filled in the demo answers the prompt asks for, so the app shows no demo summary or answer. A spec
  miss in the byLLM part, unrelated to the change; all six `final` runs got it right.
- Turns went up, not down. The extra calls are more checking of their own work (34 to 43 `jac
  browse` calls against 23 to 38, 6 to 15 `jac check` rounds against 2 to 7), not errors from the new
  rule; no `jac check` error in the v2 runs involves it. With 3 runs per arm and per-run spreads of
  50 turns, this is not a measured cost of the change; it is not a measured saving either.

## Five more runs per arm (plan `more`)

Same task and settings; 5 more runs of `today-all` and `new-all-v2`, so each has 8 (3 earlier + 5
here). $32.80 for the 10 runs.

| Arm | Pass | Turns, each run (sorted) | Mean | Median | Cost/run |
|---|---|---|---|---|---|
| today-all | 2/8 | 70, 82, 95, 111, 125, 126, 142, 148 | 112.4 | 118 | $3.85 |
| new-all-v2 | 6/8 | 73, 75, 100, 108, 110, 110, 114, 127 | 102.1 | 109 | $2.47 |

- Pass rate separates the arms: 6/8 against 2/8. Today's six failures are all the stale note page
  (two runs found the dependency form on their own); ours never had it.
- Our two failures are the same byLLM miss: `MockLLM(outputs=[])` copied from the skill's example and
  never filled with the demo answers. Two of 8 runs is a pattern, not chance; it is the next change
  to `jac-byllm`.
- Turns: ours are lower on mean and median and have a narrower spread, but the ranges overlap
  (70 to 148 against 73 to 127). A small edge, not a clear win.
- Cost: 36% lower per run.

## Note on `skills_loaded`

`today-all` r2 lists `jac-scaffold`, which is not in its arm. It is not a leak: today's skills name
`jac-scaffold` in their "see also" lines, the student called it, and got `Unknown skill:
jac-scaffold`. `skills_loaded` counts Skill calls, including failed ones.

## Notes from building the task

- A server module named like a route folder breaks the client build: `notes.jac` next to
  `pages/(auth)/notes/` makes `import from notes { ... }` in a page resolve to the folder (E5084
  at `jac build`, while `jac check .` passes). The task names the module `store.jac` so this trap
  does not decide the result. Not filed.
- A page reused for different route params (`/notes/a` to `/notes/b`) keeps its old data unless its
  effect names the param: `can with [note_id] entry { ... }`. The UI checks test this on purpose.

## Rerun with web-app v3 and byLLM v5 (plan `v3`)

Arm `new-all-v3` (see `experiments/2026-11-20-pronet/README.md` for the changes), 3 runs, $4.76,
to check the changes break nothing here.

| Arm | Pass | Turns, each run (sorted) | Mean | Cost/run |
|---|---|---|---|---|
| new-all-v2 | 6/8 | 73, 75, 100, 108, 110, 110, 114, 127 | 102.1 | $2.47 |
| new-all-v3 | 3/3 | 57, 63, 99 | 73.0 | $1.59 |

All three passed every check, each with one layout and the demo answers filled in the `glob`. Only
3 runs, so the lower turns are a hint, not a result.
