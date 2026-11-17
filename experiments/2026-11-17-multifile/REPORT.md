# multifile skill: 2026-11-17 experiment

> Operator note: 12 extra held-out runs after this report put the gap over today's skills at 22.6 vs
> 41.6 turns (1.8x, 4 runs per cell), smaller than below, and narrowing with level. See OPERATOR.md.

A 602-word skill written from observed student mistakes cut the turns Sonnet students need to build
multi-file Jac programs on held-out tasks from 44.3 (no skill) and 50.0 (today's skills, 3,958 words) to
20.0, with every run passing every hidden test. It helped at every level: L1 18.5 to 7.0, L2 60.5 to 24.5,
L3 54.0 to 28.5 turns (no skill to new skill; final batch, 2 runs per cell).

## Setup

| Item | Value |
|---|---|
| jac | 0.39.2 release binary (`bin/jac-0.39.2-macos-aarch64`) |
| Students | Sonnet (`claude -p --model sonnet`), 900 s timeout, 3 in parallel; sandbox as in docs/method.md |
| Tasks | explore 10 (L1 3, L2 4, L3 3), tuning 3 (one per level), held-out 3 (one per level, written by a separate agent) |
| Grading | `jac check .` on every file (`check_whole_program`), `jac run main.jac`, hidden `jac test` |
| Arms | none; today-multifile (jac-essentials, jac-core-cheatsheet, jac-impl-files: 3,958 words); v1 to v4; new = v3 |
| Runs and spend | 74 runs, $42.30 of a $60 budget (`lab/spend.sh`) |
| Selection rule | among versions where every tuning run passes, lowest mean turns per run; within 10%, fewer words wins (written in plan.md before any version ran) |

## Final exam (held-out)

`lab/tables.py experiments/2026-11-17-multifile/results/final`:

| Area | Arm | Runs | Pass | Tests passed | Turns/run | Cost/run | Failed checks/run | Silent fails | Skill words |
|---|---|---|---|---|---|---|---|---|---|
| multifile | new-multifile | 6 | 6/6 | 62/62 | 20.0 | $0.37 | 0.5 | 0 | 602 |
| multifile | none | 6 | 6/6 | 62/62 | 44.3 | $0.84 | 1.8 | 0 | 0 |
| multifile | today-multifile | 6 | 6/6 | 62/62 | 50.0 | $0.98 | 1.5 | 0 | 3,958 |

Per level, turns per run (the two runs in brackets):

| Level | Task | none | today | new |
|---|---|---|---|---|
| L1 (2 files) | grades | 18.5 (22, 15) | 20.5 (23, 18) | **7.0** (7, 7) |
| L2 (5 files) | family | 60.5 (61, 60) | 70.0 (82, 58) | **24.5** (25, 24) |
| L3 (10 files) | kitchen | 54.0 (48, 60) | 59.5 (42, 77) | **28.5** (22, 35) |

Every new-skill run used fewer turns than every no-skill and every today run on the same task. Cost per run
fell from $0.84 (none) and $0.98 (today) to $0.37. No run failed and none was a silent fail, so no held-out
grader was opened. Today's skills did not beat no skill on these tasks; with 2 runs per cell that gap is
within noise, but its students made 13 denied `jac guide` calls (the skills point there) in 3 of 6 runs.

## Earlier batches (same arms on other tasks)

| Batch | Arm | Runs | Pass | Turns/run | Cost/run |
|---|---|---|---|---|---|
| explore (open jobs) | none | 10 | 10/10 | 47.6 | $0.79 |
| explore | today-multifile | 10 | 10/10 | 25.6 | $0.44 |
| baseline (tuning) | none | 6 | 5/6 | 44.3 | $0.85 |
| baseline | today-multifile | 6 | 6/6 | 33.7 | $0.60 |

## What students got wrong (explore + baseline)

Full table with wrong code and fixes: `areas/multifile/findings.md`.

| Stumble | Kind | Runs (none / today) | Turns lost | Rule in the skill |
|---|---|---|---|---|
| Edge declared in its own file with no endpoints (`edge Track { ... }`, E2086) | Trap | 4 / 3 | 1 to 3 | import node types, `edge Track: Station --> Station` |
| Experiments left in the project: duplicate package copies (E1053 "Book to Book"), probe files the student cannot delete | Trap | 3 / 2 in explore, most later runs | up to 12 | keep experiments out; try behaviour in a test in `tests/` |
| `jac run` note containing `error[E5092]` on a successful run | Jac oddity | 8 / 8 | 1 to 3 | "a note: the program ran" |
| Module state: `global x;`, bare top-level `x = ...`, multi-line `"..."` (E0002, E0005/E0030, E0100) | Trap | 4 / 1 | 1 to 3 | `glob x: T = v;`, assign directly, `"""..."""` |
| `test name {` instead of `test "name" {` (E0001) | Trap | 1 / 3 | 1 to 4 | yes |
| Edge objects between two nodes (`e.target`, backtick filters) | Missing knowledge | 2 / 1 | 3 to 10 | `[edge a ->:Track:-> b]` |
| Imports from `tests/`: bare name (W1100) or `..` (passes check, fails `jac test`) | Missing knowledge | 1 / 0 | about 10 | no-dot paths start at the root from every folder |
| Bare sibling import inside a package: `jac test` skips everything | Jac bug | 1 / 0 | a failed run | `.item` or `shop.item`, never bare `item` |
| `.impl.jac` annex syntax (E2087) | Missing knowledge | 2 / 0 | 2 to 8 | yes |
| `self` parameter (E0052, E2015); Python lambda (E0022) | Trap | 4 / 1 | 1 to 2 | yes |
| `import from x { y };` (E0030) | Trap | seen in 2 round-1 runs | 1 to 2 | v3: "no `;` after the `}`" |

What did not cause trouble: `__init__.jac` barrels, `import a.b;` with qualified use, sibling `.x` imports,
circular imports (jac accepts them), self-registering modules.

## How the skill changed

| Version | Words | What changed | Tuning turns/run | Pass |
|---|---|---|---|---|
| v1 | 582 | one line per rule candidate, short verified snippets | 19.0 | 6/6 |
| v2 | 602 | v1's rules, snippets replaced by one complete 8-file example project | 19.2 | 6/6 |
| v3 | 602 | v1 + two lines (`};`, test instead of scratch file) | **17.2** | 6/6 |
| v4 | 506 | v3 minus rules seen in fewer than 2 runs | 26.2 | 6/6 |

Round-1 question: a complete example project did not help over rules with snippets (19.2 vs 19.2).
Round-2 question: the diet was worse (26.2), but one 69-turn run drives it and its causes were not rules the
diet removed, so this says little either way. v1, v2 and v3 are within 2 turns of each other; the rule picked
v3 because v1 is 10.5% above it.

## Jac problems found (not filed)

1. A package module importing a sibling by bare name (`import from a { A }` inside `pkg/`) passes check and
   run, but `jac test` of any file importing the package reports "1 skipped" and exits 0. Repro in notebook.md.
2. `sort(key=lambda (w: str) -> tuple { ... })` in a pure module passes check, then `jac run` fails with
   "LLVM IR parsing error" (exit 1); without `-> tuple` it runs. Repro in notebook.md.
3. Successful runs of graph-free programs print `note: ... (error[E5092]: Native lowering failed ...)`. It
   appeared in 16 of 32 explore and baseline runs, and students often reran or investigated after it.
4. Unconfirmed: a one-off W1100 from `jac check .` without jac.toml for an import `jac run` resolves.
5. Unconfirmed (held-out writer): LinkPlanError when a test imports a graph-free `main.jac`.

## What this experiment could not show

- 2 runs per cell and one task per level. The new-skill gain is large and consistent (every run), but the
  ranking among v1, v2, v3 and the today-vs-none gap are inside run-to-run noise.
- Pass rate does not separate arms: Sonnet passed 53 of 54 graded runs (the one fail was jac problem 1), and
  all 20 explore runs passed check and run.
  The measure is effort (turns, cost), not correctness.
- One model (Sonnet), one jac version (0.39.2), server-side programs only. Client code, multi-app workspaces
  and archwire are not covered.
- The sandbox allows only `jac` in the shell, so students cannot delete files; some turns spent on scratch
  files are a sandbox effect, and the skill line about them matters less for agents that can `rm`.
- Today's skills tell students to run `jac guide`, which the sandbox denies; in normal use those calls
  would work, so the sandbox understates today's skills somewhat.
- The held-out writer reported its wrong solutions' names to me (for example `reset-replaces-dicts`), so I
  knew one pitfall it probes; no skill rule was written for it, since no student hit it.

## Files

- Skill: `areas/multifile/skills/new/jac-multifile/SKILL.md`
- Versions and history: `areas/multifile/skills/` (v1 to v4, HISTORY.md)
- Stumbles: `areas/multifile/findings.md`; area definition: `areas/multifile/AREA.md`
- Decisions and repros: `notebook.md`; plan and selection rule: `plan.md`
