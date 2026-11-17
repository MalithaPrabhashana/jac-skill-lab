# Lab notebook, 2026-11-17-multifile

Overseer run, unattended overnight. One entry per decision: what, why, numbers. Times are local.

## Inputs

- Area: multi-file Jac projects (splitting a program over files and folders, importing between them),
  at three complexity levels. Area folder `areas/multifile`.
- Budget: $60 student spend. Experiment `2026-11-17-multifile`. jac 0.39.2 (pinned), Sonnet students.

## Phase 0: set up

- `lab/new_area.sh multifile`; created `areas/multifile/check_whole_program` (grading runs `jac check .`).
- AREA.md written: 8 sub-topics S1..S8, server-side only. Client, workspaces and archwire are out of scope:
  they are other areas, and including them would split a $60 budget too thin.
- Today's arm `today-multifile` = jac-essentials (486 words), jac-core-cheatsheet (2,344, has the
  "Import forms" section and the dot/no-dot table), jac-impl-files (1,128, has `__init__.jac` barrels
  and `.impl.jac` annexes). 3,958 words. Not chosen: jac-arch-wiring (archwire is opt-in, out of scope),
  jac-project-kinds (no import content), jac-apps (multi-app workspaces, out of scope).
- plan.md written: 3 tuning + 3 held-out tasks (one per level), not 4, so L3 runs fit the budget.
  Selection rule fixed there before any version runs.
- Canary `none today-multifile`: lock passes (1, 2, 9 allowed; 3 to 8 denied). today arm sees exactly its
  3 jac skills plus Claude Code's built-in skills (same for every arm, as in 2026-11-16). No MCP servers.

## Phase 1: explore

- 10 jobs: L1 units (2 files), dice (subfolder + enum), counter (shared module state, S6); L2 library
  (2 packages), metro (graph types + walker across files, S5), shapes (`.impl.jac` in a package + tests/
  folder, S8/S3), textkit (`__init__.jac` barrel, S4); L3 bank (5 packages + tests/), warehouse (graph over
  4 packages), pipeline (nested packages, self-registering stages, barrel, a package named `io` which
  shadows Python's stdlib `io`: kept on purpose, a realistic name an agent would pick or be given).
- Prompts say `jac check .` (not `main.jac`), since that is what grading runs.

## Phase 3: held-out tasks (separate agent, started during explore)

- Writer agent produced 3 tasks (L1 grades 2 files, L2 family 5 files, L3 kitchen 10 files), validator
  all `ok` (3 to 5 wrong solutions each, at least one layout/import/state mistake per task). Not opened.
- It reported two grader traps on 0.39.2: (1) a test file that imports `main.jac`, when neither has
  graph code and main's demo cannot lower to native, fails `jac test` with LinkPlanError
  ("main.jac is not a native unit"); it worked around it with a helper that references `root`.
  (2) Grader files compile with type errors fatal, so a grader reading `.x` off a student's `X | None`
  return fails to compile; it guards with `is not None`. My tuning graders follow both rules
  (and do not import `main.jac` at all). Trap (1) goes on the jac problems list after I reproduce it.

## Phase 1: explore results

- 20/20 passed. none 47.6 turns/run ($0.79), today 25.6 ($0.44). Spend $12.33.
  Per level (none / today): L1 22 / 10, L2 53 / 24, L3 66 / 43. The gap narrows at L3 relative to size.
- Read every timeline (all 20; all none runs and most today runs were over 15 turns). Classified in
  `areas/multifile/findings.md`: 10 rule candidates (F1 to F10), 4 below threshold or noise.
- Main surprise: the import system itself caused little trouble. Barrels, qualified imports, sibling
  relative imports and even circular imports worked first time. The costs are at the seams:
  edges declared in a file apart from their nodes (F1, 4 runs), module state syntax (F2 to F4),
  paths from `tests/` (F5), and stray experiment files that `jac check .` then checks (F6, 5 runs).
- Today's students tried `jac guide` 17 times across 6 runs (denied in the sandbox; their skills tell them
  to). Decision: our skill never refers to `jac guide`.
- Harness note: no-skill students sometimes write to Claude Code's own per-session scratchpad under
  /private/tmp/claude-501/... (allowed by Claude Code by default). It is outside the lab and holds no
  Jac docs, so it is not a leak; same for both arms. Left as is (student setup is fixed).
- Probe on jac 0.39.2: once, `jac check .` in a project without jac.toml gave W1100 "Module not found"
  for a cross-package no-dot import that `jac run` resolved; I could not reproduce it after clearing
  caches (5 tries). Not a rule; listed under jac problems as unconfirmed.
- Held-out writer's LinkPlanError report (test importing main.jac): my simple repro (helper module + main
  with f-string demo + test importing main) passed. Unconfirmed; listed below.

## Phase 2: tuning tasks

Three tasks, all validated (`lab/validate_task.sh`: reference passes, empty starter and 3 wrong each fail).

| Task | Level | Files / lines (reference) | Tests | Sub-topics | Findings it can trigger | Wrong solutions |
|---|---|---|---|---|---|---|
| multifile-L1-01-tally | L1 | 2 / 50 | 10 | S1, S2, S3, S6 | F2, F3, F4 (multi-line `SAMPLE` glob), F6 | tally-at-root (layout), case-sensitive, top-ties-unsorted |
| multifile-L2-02-transit | L2 | 5 / 85 | 11 | S1, S2, S4, S5 | F1 (edge in its own file), F6, barrel identity | barrel-misses-names, edge-file-at-root (layout), start-not-excluded |
| multifile-L3-03-tickets | L3 | 10 / 160 | 13 | S1 to S4, S6, S7, S8 | F5 (tests/ imports), F7 (test syntax), F9 (impl annex), F10, shared store | booking-own-store (state), impl-at-root (layout), cancel-keeps-seat |

- Decisions in the graders: no grader imports `main.jac` (writer's LinkPlanError report); no attribute reads
  on values a student may type as `X | None`; L3 asserts the layout the prompt fixes (the annex and the
  tests file exist, `core/models.jac` has no `return`), since `jac check .` alone cannot tell an annex
  from inline bodies.
- Two of my own reference drafts failed first: `lambda w: str: ...` (E0022; Jac lambdas are
  `lambda (w: str) { expr; }`, same stumble as textkit none) and `[a ->:Link:->:edge]` (parse error;
  `[edge a ->:Link:-> b]` is the form). Fixed in the references; noted as possible stumbles.

## Phase 5 prep: V1 and V2 written during the baseline (not run until the baseline is read)

- V1 (537 words): one line per rule candidate F1 to F10, grouped by sub-topic, with short verified snippets
  (barrel, glob reset, edge with endpoints, decl/impl pair, string test name). No `jac guide` references.
- V2 (564 words), one question: does one complete example project help? Same rules as V1, but as
  one-liners without snippets, plus one complete project (8 files: package with barrel, impl annex,
  glob state, node and edge in separate files, a tests/ file) that runs as is. Kept under 600 words by
  moving V1's snippets into the example rather than adding to them.
- Verified on the pinned jac 0.39.2: the V1 snippets assembled into a project (check clean, run, 2 tests
  pass); the V2 example extracted verbatim from SKILL.md (check clean, run, 2 tests pass); every quoted
  error code reproduced in /tmp/jac-skill-lab/scratch/trap1, trap2 (W1100, `..` test failure, E0001,
  E2086, E0002 + W2001, E0005 + E0030, E0052 for untyped `self`, E2087, E0100, E0005 for Python import).
  Correction found while verifying: untyped `self` gives E0052 (E2015 is for typed `self: T`); V1 quotes both.
- Selection rule (unchanged from plan.md): among versions with every tuning run passing, lowest mean
  turns/run wins; within 10%, fewer words wins; if none passes all, most passes then turns.

## Phase 4: baseline (12 runs, $8.72; total so far $21.05)

| Arm | Pass | Turns/run | Cost/run |
|---|---|---|---|
| none | 5/6 | 44.3 | $0.85 |
| today-multifile | 6/6 | 33.7 | $0.60 |

Per task (none / today turns): tally 25, 25 / 23, 19; transit 50 (fail), 71 / 38, 43; tickets 59, 36 / 29, 50.

- One silent fail: transit none r1 (check and run clean, 0/11 tests). Read it: not a grader bug. Its
  package files import siblings by bare name (`import from stops { Stop }` inside `transit/`). That passes
  `jac check .` and `jac run`, but `jac test` of any file importing the package reports "1 skipped" and
  exits 0, so no test runs. Minimal repro in /tmp/jac-skill-lab/scratch/skiprepro (pkg/a.jac, pkg/b.jac with
  `import from a { A }`, t.jac importing pkg.b): check ok, run ok, test "1 skipped", exit 0; with `.a`, 1 passed.
  This is a jac bug (jac problems list). The grade stays a fail: any test of that package silently runs
  nothing, which is a real defect of the delivered code on 0.39.2. Added as F15 and as a rule in V1/V2.
- New rule candidates from the baseline: F15 (above), F16 edge objects between two nodes (3 runs),
  F17 lambda syntax (2 runs + 1 explore). Added to V1 and V2 before they run (V1 582 words, V2 602; V2 is 2
  words over the 600 guideline counting frontmatter, accepted).
- Today's skill still costs 1 to 4 turns per run on denied `jac guide` calls (5 of 6 today runs).

## Phase 5: round 1 (v12, 12 runs, $3.77)

| Version | Words | Pass | Turns/run | Cost/run | Failed checks/run |
|---|---|---|---|---|---|
| v1 (rules + snippets) | 582 | 6/6 | 19.0 | $0.30 | 0.7 |
| v2 (rules + one example project) | 602 | 6/6 | 19.2 | $0.33 | 0.3 |

Per task turns (v1 / v2): tally 10, 29 / 12, 19; transit 19, 15 / 33, 11; tickets 21, 20 / 19, 21.

- Both pass everything. Turns within 1% of each other; by the rule, v1 wins (fewer words). Answer to the
  round-1 question: a complete example project does not help over rules with short snippets (same
  turns, fewer failed checks 0.3 vs 0.7, slightly more cost). Same direction as byLLM on 2026-11-16, unlike graph.
- Both cut turns 43% against today's skills (33.7) and 57% against none (44.3) on the same tasks.
- Read every run above the median (19.5): v1 tally r2 (29), v2 transit r1 (33), v1 tickets r1 (21),
  v2 tickets r2 (21). Remaining stumbles:
  - `import from x { ... };` (E0030): 2 runs (v1 tally r2 twice, v1 one more), even though v1 says
    "no `;`". Make it explicit: "no `;` after the `}`".
  - Scratch files the student then cannot delete (only `jac` in the shell): v1 tally r2 spent 12 turns,
    v2 transit r1 8 turns, trying `rm`, `mv`, then emptying the file. Seen in many earlier runs too.
    New line: try behaviour in a test under `tests/` instead of a scratch file.
  - `has visited: set = set();` then E1032 on `.add` (1 run, 4 turns): below threshold.
  - E5092 note still prompts a rerun in 2 runs; already covered.

## Phase 6: round 2 versions

- V3 = V1 + the two lines above (602 words).
- V4 = diet: V3 minus rules for stumbles seen in fewer than 2 runs across explore + baseline + round 1:
  F5 (tests/ paths, 1 run), F15 (bare sibling import, 1 run), F12 (Python import form, 1 run),
  F2 (`global`, 1 run). 506 words. This tells whether those area-central import rules earn their words.
- Selection rule unchanged; the winner is chosen across v1 to v4 on tuning turns.

## Phase 6: round 2 (v34, 12 runs, $4.32; total $29.15)

| Version | Words | Pass | Turns/run | Cost/run | Failed checks/run |
|---|---|---|---|---|---|
| v3 | 602 | 6/6 | 17.2 | $0.29 | 0.2 |
| v4 (diet) | 506 | 6/6 | 26.2 | $0.43 | 0.8 |

Per task turns (v3 / v4): tally 21, 8 / 12, 13; transit 22, 17 / 19, 27; tickets 17, 18 / 69, 17.

- v4's mean is driven by one run (tickets r1, 69 turns): it imported `import store.state;` and then wrote
  `state.next_id` (E1032 "Type is Unknown"), built a `_scratch_test/` package to study module state, then spent
  about 20 turns failing to delete it (rm, mv, rmdir, python all denied). Neither cause is a rule v4 dropped,
  so the diet result is mostly noise from one run; with 2 runs per cell I cannot separate it. v4's median
  (15) is close to v3's (17.5).
- Remaining stumbles in v3: scratch files still made and then emptied in 2 of 6 runs (the new line was not
  followed); one E1030 `self.here` inside a walker (1 run). No stumble left that is seen in 2 or more runs
  and has a rule-shaped fix, and 2 rounds is the limit, so the rounds stop here.
- New jac bug from v3 tally r1: `words.sort(key=lambda (w: str) -> tuple { (-c[w], w); })` in a pure module
  passes `jac check`, but `jac run main.jac` prints the E5092 note, then "Error: LLVM IR parsing error" and
  exits 1. Without `-> tuple` it runs. Repro in /tmp/jac-skill-lab/scratch/llvm. Student lost 2 turns. 1 run, not a rule.

### Selection (rule from plan.md)

All four versions pass 6/6. Lowest turns: v3 17.2. Next: v1 19.0, which is 10.5% above v3, so outside the
10% band (I measure the band relative to the lowest version). Winner: v3, copied to
`areas/multifile/skills/new/jac-multifile`, arm `new-multifile`. HISTORY.md filled.
Honest caveat: v1, v2 and v3 are within 2 turns of each other on 6 runs each; the ranking among them is weak.

## Phase 7: final exam (held-out, 18 runs, $13.15; total $42.30 of $60)

| Area | Arm | Runs | Pass | Tests passed | Turns/run | Cost/run | Failed checks/run | Silent fails | Skill words |
|---|---|---|---|---|---|---|---|---|---|
| multifile | new-multifile | 6 | 6/6 | 62/62 | 20.0 | $0.37 | 0.5 | 0 | 602 |
| multifile | none | 6 | 6/6 | 62/62 | 44.3 | $0.84 | 1.8 | 0 | 0 |
| multifile | today-multifile | 6 | 6/6 | 62/62 | 50.0 | $0.98 | 1.5 | 0 | 3,958 |

Per level (turns per run, 2 runs each; runs in brackets):

| Level | none | today | new |
|---|---|---|---|
| L1 grades | 18.5 (22, 15) | 20.5 (23, 18) | 7.0 (7, 7) |
| L2 family | 60.5 (61, 60) | 70.0 (82, 58) | 24.5 (25, 24) |
| L3 kitchen | 54.0 (48, 60) | 59.5 (42, 77) | 28.5 (22, 35) |

- No failed runs and no silent fails, so no held-out grader was opened. Skills were not changed after the result.
- Read the slowest today run (family r1, 82 turns) and the slowest new run (kitchen r2, 35). today: 4 denied
  `jac guide` calls, E2086 edge endpoints, `test name {` (E0001), then 8 scratch files built to learn the
  impl-annex and test-annex forms that it could not delete and emptied one by one. new: wrote the whole tree
  first, one check round of type fixes, then followed the skill's line and wrote its own `tests/test_kitchen.jac`.
- Today's skills did worse than no skill on the held-out tasks (50.0 vs 44.3), unlike explore and the
  baseline where they helped. The held-out tasks lean on graph, impl annexes and module state; today's arm
  sends students to `jac guide` (13 denied `jac guide` attempts in 3 of the 6 today runs in this batch) and has no
  node/edge guide in it. With 2 runs per cell the today/none gap is within noise; the new-skill gap is not
  (every new run beat every none and every today run at every level).

## Jac problems (unfiled), jac 0.39.2 release binary

1. **Bare sibling import makes `jac test` skip silently.** Layout `pkg/a.jac`: `obj A { has n: int = 1; }`;
   `pkg/b.jac`: `import from a { A }` + `def make -> A { return A(); }`; root `t.jac`:
   `import from pkg.b { make }` + `test "make" { assert make().n == 1; }`. `jac check .` ok, `jac run` of a file
   using it ok, `jac test t.jac` prints "1 skipped", exit 0, no reason. With `import from .a { A }`: 1 passed.
   Cost a baseline run all 11 hidden tests.
2. **LLVM crash at run for an annotated lambda in a pure module.** `glob _counts: dict[str, int] = {};` and
   `def top(n: int) -> list[str] { words = list(_counts.keys()); words.sort(key=lambda (w: str) -> tuple { (-_counts[w], w); }); return words[:n]; }`
   in `counters/t.jac`, called from main. `jac check .` clean; `jac run main.jac` prints the E5092 note, then
   "Error: LLVM IR parsing error ... value doesn't match function result type 'i64'" and exits 1. Without
   `-> tuple` it runs.
3. **Successful runs print an "error" code.** Any pure (graph-free) module gives
   `note: ... preferred native but did not lower; compiled in the server codespace (error[E5092]: Native lowering failed for function 'X')`
   on a run that succeeds. Students reran or investigated in 10 of 12 baseline runs. Not a bug in behaviour,
   but the word "error" in a note misleads.
4. **Unconfirmed: `jac check .` W1100 without jac.toml.** Once, a cross-package no-dot import
   (`svc/c.jac` importing `models.b`, no jac.toml) gave W1100 "Module not found" in `jac check .` while
   `jac run` resolved it; adding jac.toml removed it; after removing it and clearing `.jac` caches I could not
   reproduce it again (5 tries). Needs a cold-cache check before anyone files it.
5. **Unconfirmed (held-out writer's report): LinkPlanError when a test imports `main.jac`.** It said a test
   file importing `main.jac`, with no graph code in either, fails `jac test` with LinkPlanError
   ("main.jac is not a native unit") when main's demo cannot lower. My simple repro (helper module, main with an
   f-string demo, a test importing a function from main) passed. Not confirmed.

## Phase 8: report

- REPORT.md and README.md written. Checklist done; see the end of REPORT.md for limits.
