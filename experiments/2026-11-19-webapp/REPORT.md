# webapp skill: 2026-11-19 experiment

Two short skills (1,084 words together) written from what students got wrong cut the turns Sonnet
students need to build full-stack Jac web apps on unseen tasks from 78.2 to 40.0 against today's
eight skills (11,272 words), and the cost per task from $2.00 to $0.74. Every run of both arms passed
every hidden test and UI check, and the gap held at all three sizes.

The overseer (an Opus agent following `playbook/OVERSEER.md`) ran every phase up to the final batch
alone. A network outage stopped it at 03:35; the operator finished the remaining steps in the
morning (notebook, "Operator notes"): the L1 grader fix and regrade, the `final-extra` batch, and
this report.

## Setup

| Item | Value |
|---|---|
| jac | 0.39.2 release binary, in the container sandbox (`lab/container/`, no network, no Jac docs) |
| Students | Sonnet, 1,500 s timeout (`areas/webapp/agent_timeout`), 3 in parallel |
| Grading | `jac check .`, `jac build`, UI checks in a headless browser against the served app (`grader/ui_checks.sh`), hidden `jac test` tests that call the server endpoints |
| Tasks | explore 7 (3 L1, 2 L2, 2 L3), tuning 3 (one per level), held-out 3 (one per level, written by a separate agent) |
| Arms | none; today-webapp (jac-essentials, jac-fullstack-patterns, jac-cl-components, jac-cl-routing, jac-cl-auth, jac-sv-endpoints, jac-sv-persistence, jac-sv-auth: 11,272 words); v1 (2 skills, 1,084 words); new = v1 |
| Runs and spend | 38 runs, $55.07 (`lab/spend.sh`), plus under $1.50 for 3 explore runs killed mid-run |
| Selection rule | lowest mean tuning turns among versions where every run passes; within 10%, fewer words. Cut for budget to one version: V1 becomes `new` if every V1 tuning run passes |

## Final exam (held-out)

`final` + `final-extra` together, 4 runs per cell:

| Arm | Runs | Pass | Tests + UI checks | Turns/run | Cost/run | Skill words |
|---|---|---|---|---|---|---|
| today-webapp | 12 | 12/12 | 196/196 | 78.2 | $2.00 | 11,272 |
| new-webapp | 12 | 12/12 | 196/196 | **40.0** | **$0.74** | 1,084 |

Per level, turns per run (each run in brackets):

| Level | Task | today | new | today / new |
|---|---|---|---|---|
| L1 (1 to 2 files) | lunch poll | 42.5 (29, 53, 42, 46) | 21.0 (24, 20, 21, 19) | 2.0x |
| L2 (3 to 5 files) | pantry | 76.0 (60, 107, 82, 55) | 44.8 (46, 61, 39, 33) | 1.7x |
| L3 (6+ files, login, pages) | flashcards | 116.0 (103, 97, 113, 151) | 54.2 (90, 41, 44, 42) | 2.1x |

At L1 and L3 every new run used fewer turns than every today run; at L2 one today run (55) beat the
slowest new run (61). Unlike the multifile area, the gap does not narrow as apps grow.

The first grading of `final` failed all 4 L1 runs (4/11) because of a grader bug, not the students:
the grader imported the contract's names from `main`, the students put the server code in a second
file as the prompt allows, and jac problem J4 below makes that import fail. With
`grader/grader_api.jac` (finds the module that defines the names) the task revalidates and all 4
pass; their original grades are kept in `grade_original`.

## What students got wrong (explore, 10 runs: none 5, today 5)

Full table in `areas/webapp/findings.md`.

| Stumble | Kind | Runs (none / today) | Turns lost | In the skill |
|---|---|---|---|---|
| No idea of a web app's shape: searched jac's install for templates and test fixtures | Missing knowledge | 5 / 3 | 10 to 40 a run | one complete one-page app |
| Client auth: `jacSignup` assumed to log in | Missing knowledge + trap | 2 / 0 | 30 to 40 | sign up, then log in |
| Server will not stop (`pkill -f "jac run"` misses `jac-real`) | Trap | 4 / 4 | 3 to 8 a run | `pkill -f jac-real` |
| No browser check, or a hand-written CDP client | Missing knowledge | 3 / 0 | up to 25 | `jac browse` steps |
| Deleting a node | Missing knowledge | 0 / 1 | 6 | `del node;` |
| Bare `if/else` as a JSX child renders as text | Jac bug (J1) | 0 / 1 | 10 | conditional expression form |
| Endpoint module nobody imports is not served | Trap (today's skill says otherwise) | 0 / 1 | 10 | import every server module |
| `:priv` vs `:protect` | Missing knowledge | 1 / 0 | 8 | `:protect` = logged in, own root |
| Routing convention unknown | Missing knowledge | 1 / 0 | about 40 | `pages/` files, `app(children)` |

**One skill or two.** The stumbles did not split by server and client: every task needs both halves,
and the biggest stumble (the shape of a whole app) spans both. They split by feature instead: what
every app needs, and what only apps with login or several pages need. So V1 is two skills:
`jac-webapp` (605 words: a complete one-page app, server and client rules, run, browse, stop) and
`jac-webapp-auth-pages` (479 words: `:protect`, a login component, `pages/` routing). Students loaded
the second only when the task had login or pages.

## How the skill changed

| Version | Words | What changed | Tuning turns/run | Pass |
|---|---|---|---|---|
| v1 | 605 + 479 | first version, from the explore stumbles plus two traps met while writing references | 41.0 (L1 and L3 tasks only) | 4/4 |
| new | 1,084 | copy of v1 (the cut selection rule: every V1 tuning run passed) | | |

No baseline batch, no V2 and no second round: web-app runs without a skill cost $2.50 each (2.5 to 5
times the plan), so the overseer cut those to keep money for a full final. One stumble remained in
all 4 V1 tuning runs and is the next change: `jac browse click` takes CSS selectors only, not
`text=...` (2 to 5 turns a run).

## Jac problems found (not filed)

Repros in `notebook.md`, "Jac problems".

1. J1: a bare `if/else` inside JSX children passes `jac check` and renders the words and both branches.
2. J2: a `def:pub` in a module nothing imports is not served (405), while the 0.39.2 bundled skill
   jac-fullstack-patterns says endpoints register from their declarations.
3. J3 (docs): the bundled jac-cl-auth writes `def:priv` endpoints for logged-in calls; `:priv` is never
   served. jac-sv-auth has it right (`:protect`).
4. J4: when `main.jac`'s client component uses a type that `main.jac` imports from a server module,
   that import becomes client-placed and `import from main { T }` fails on the server, with
   `jac check .` clean.

## What this experiment could not show

- One version only, so nothing here says whether a different skill would do better; the selection
  rule had nothing to choose between.
- No `none` arm in the final (cut for cost), so the gain over no skill on held-out tasks is not
  measured; in explore, no-skill runs took 86.8 turns and $2.50 against 74.0 and $1.43 for today.
- One task per level and 4 runs per cell; one model (Sonnet); jac 0.39.2.
- UI checks cover what each prompt's contract fixes (placeholders, button text, visible text), not
  styling or every interaction.
- The sandbox has no network and no Jac docs. Today's skills point students at `jac guide`: 12 tries
  in 12 today runs, about one turn each, so this understates today's skills only slightly.
- Explore covered L1 and L2 only (L3 explore was cut); L3 stumbles came from tuning transcripts.

## Files

- Skills: `areas/webapp/skills/new/jac-webapp/SKILL.md`, `areas/webapp/skills/new/jac-webapp-auth-pages/SKILL.md`
- History: `areas/webapp/skills/HISTORY.md`; stumbles: `areas/webapp/findings.md`; area: `areas/webapp/AREA.md`
- Decisions, repros and the operator notes: `notebook.md`; plan and selection rule: `plan.md`
