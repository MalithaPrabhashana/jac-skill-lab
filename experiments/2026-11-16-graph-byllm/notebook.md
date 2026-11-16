# Lab notebook, overnight run 2026-11-16

One entry per decision or experiment: what I expected, what I did, what happened, kept or dropped.
Times are local (Asia/Colombo).

## Setup

- jac 0.39.2 release binary in `bin/`, sha256 verified against the release asset. `config.sh` points at it.
- Skills re-exported from 0.39.2 into `skills-0392/` (45 guides, 56,085 words).
- Pilot arms (0.39.0 skills) moved to `arms-pilot-0390/` so they are not mixed with tonight's arms.
- New arms, built from the 0.39.2 export:

| Arm | Skills | Words |
|---|---|---|
| none | none | 0 |
| today-graph | essentials, walker-patterns, node-edge-patterns | 3,727 |
| today-byllm | essentials, by-llm | 1,845 |
| today-both | essentials, walker-patterns, node-edge-patterns, by-llm | 5,086 |

- Students cannot run `jac guide` (`--disallowedTools "Bash(jac guide:*)"`). The skill file is the only guidance.
  Every attempt is still counted (`guide_attempts`), because it shows what the student wanted to know.
- New `scripts/stumbles.py` counts per run: jac calls by kind, failures, crashes, error and warning codes
  with their first message, checks until the first clean `jac check`, edits, reads, skills loaded.
- `grade.sh` now handles explore jobs, which have no hidden tests: pass = `jac check` clean and `jac run` exits 0.

### Facts checked on 0.39.2

- The bare-bool edge predicate crash from 0.39.0 is still there on 0.39.2:
  `[a ->:M:active:->]` passes `jac check` (only W1051), then `jac run` dies with
  "the kernel jc_compile died with signal 11". `active == True` works. Not filed; for the jac team.
- MockLLM works for str, enum and obj returns, and `module.llm.outputs = [...]` can be reassigned from a test.
- `visit ... by llm()` is tested in the jac repo with a custom RoutingLLM helper, not MockLLM.
  Decision: no visit-by-llm in tonight's jobs; the "both" jobs call `by llm` functions from inside walkers instead.
- Both graph tasks validate on 0.39.2.

## Phase 0: smoke test

- One run, explore-b-tools with today-byllm: passed, 10 turns, $0.29, 48 s, loaded jac-by-llm, 1 clean check.
  Harness, grading without hidden tests, stumble counting and result copying all work.

## Phase 1: explore (started)

- 16 open jobs, no hidden tests: 6 graph (`explore-g-*`), 6 byLLM (`explore-b-*`), 4 mixed (`explore-x-*`).
- Each job runs once with `none` and once with today's skills for its area (32 runs).
- Expectation: `none` stumbles mostly on Jac-specific syntax (edge declarations, walker abilities, `by llm`
  declaration form, MockLLM use); today's skills cut those but cost more reading.

## Phase 1: explore (done), with two harness fixes

- Bug: `stumbles.py` crashed on messages whose content is a plain string, and the fallback value in
  `run_one.sh` was not valid JSON, so 23 of 32 result files were empty. The agent runs themselves were fine.
  Fixed both, added `scripts/rebuild_result.sh`, rebuilt the 23 results from transcript + final code.
- Leak: `jac` on PATH lived in `skills-eval/bin`, and students could `ls`/`cat`/Glob/Grep any path.
  One no-skill student read the skill files from `skills-0392/`; another found jac's bundled docs in an old
  jac cache under `~/Work/Jaseci/pr-verify`. Fix: students' jac now lives in `/tmp/skills-eval-bin`;
  Read/Edit/Write are limited to `/private/tmp/skills-eval-runs/**`; Glob, Grep, ls, cat removed; Bash limited to
  `jac check|run|test|format|--version`. A canary run confirmed every escape is denied.
  The 2 contaminated runs were moved to `results/explore-contaminated/` and rerun under the lock.
- Remaining route that cannot be closed without breaking `jac run`: a student can write a Jac program that
  reads files (byLLM's own source via `inspect`). 5 of 6 no-skill byLLM students did exactly this.
  Both arms have the same route, so comparisons stay fair; it is also what real agents do.
- Result: every run passed (32/32). Skills cut turns 2.4x (graph), 4.6x (byLLM), 2.0x (mixed).
- Surprise: the two areas fail differently. Graph = syntax (compile loops). byLLM = API knowledge (reading source).
  Hypothesis for phase 4: a graph skill needs "do this, not that" syntax rules; a byLLM skill needs a
  compact API sheet with one worked example. Findings in `findings-graph.md`, `findings-byllm.md`.

## Phase 3: tuning tasks

- Pass rate does not separate arms on open jobs, so tuning tasks prescribe exact names and have hidden tests,
  including ones that only pass if the code is built the right way (descriptions reach the model, tools offered
  by reference, edges filtered by field, reverse traversal, cycles).
- Tuning set: graph-01-reachable-friends (7 tests), graph-02-mentorship (11), graph-03-deps (10),
  byllm-01-triage (9), byllm-02-tools (6), byllm-03-reviews (5). Each validated: reference passes,
  empty starter and every wrong solution fail.
- Dropped one test from byllm-03 that depended on how many retries the student configures (fragile).
- graph-03: one "wrong" solution turned out equivalent to the reference; replaced with no-cycle-guard.

## Phase 4a: baselines, false start

- First baseline run (graph-01, none) failed 0/7 in 11 turns: the student's `jac --help`, `pip`, `python3`
  were refused, it never ran `jac check`, and it ended by asking for approval. The stricter lock
  (only `jac check|run|test|format|--version`) caused this; explore had allowed all `jac` subcommands.
- Fix, same for every arm: allow `Bash(jac:*)` again (still deny `jac guide`), and give each student a one-line
  sandbox note via `--append-system-prompt` ("unattended, only `jac` is available, no approvals").
- The partial baseline results were moved to `results/invalid/tune-no-jac-help/` and the baselines restarted.

## Phase 3b: held-out tasks (written by a separate agent)

- A fresh agent read the findings and the tuning tasks' structure, and wrote 8 held-out tasks:
  3 graph, 3 byLLM, 2 mixed (`tasks/heldout-*`), 7 to 8 hidden tests each, every one validated
  (reference passes, starter and 3 to 4 wrong solutions fail).
- I have not opened these tasks. Its report to me listed only folder names, test counts and validator lines.
  Honest caveat: the folder and wrong-solution names leak a little (for example "no-cycle-guard",
  "swallows-all-errors"), so I know roughly which pitfalls they probe. I will not tune toward them.

## Phase 4b: baselines and V1/V2 on the tuning tasks (12 runs per arm-area, 2 per task)

| Area | Arm | Words | Pass | Turns/run | Cost/run | Failed checks/run |
|---|---|---|---|---|---|---|
| graph | none | 0 | 6/6 | 61.5 | $1.32 | 4.7 |
| graph | today-graph | 3,727 | 6/6 | 23.8 | $0.49 | 0.5 |
| graph | v1-graph (rules) | 354 | 6/6 | 14.7 | $0.28 | 0.8 |
| graph | v2-graph (rules + worked example) | 561 | 6/6 | 12.5 | $0.22 | 0.7 |
| byllm | none | 0 | 6/6 | 28.3 | $0.57 | 0.8 |
| byllm | today-byllm | 1,845 | 6/6 | 7.2 | $0.14 | 0.3 |
| byllm | v1-byllm (example + rules) | 354 | 6/6 | 9.3 | $0.16 | 1.0 |
| byllm | v2-byllm (rules only) | 330 | 6/6 | 9.8 | $0.16 | 0.8 |

- Every run passed every hidden test, again. On Sonnet the signal is effort, not correctness.
- Graph: a 354-word skill written from observed failures beats today's 3,727 words by 38% fewer turns;
  adding one worked example (V2) cuts another 15%. V1/V2 had 0 runtime crashes; today-graph had 2 and none had 4,
  all the bare-bool predicate crash. Kept V2 as the base for V3.
- byLLM: today's skill wins. V1 vs V2 (example vs no example) is within noise. My versions miss practical
  MockLLM facts: 6 runs ran out of queued outputs (they did not know a failed conversion is retried 3 times,
  each retry using an output), 2 runs put obj instances in the glob above the obj declaration (NameError).
- Remaining graph stumbles with V1/V2: `and` inside edge filters (needs commas), `A -> B` in edge declarations
  (needs `-->`), `import from main { ... };` trailing semicolon.
- Baselines also show the bare-bool predicate crash hit 6 of 12 graph runs (4 none, 2 today-graph):
  a frequent jac trap, made worse by W2075 recommending the crashing form.

## Phase 4c: V3 and V4

- V3 graph = V2 + comma filters + `-->` + import semicolon (601 words). Rules verified on 0.39.2.
- V3 byLLM = V1 + output counting (verified: one failed conversion uses exactly 4 outputs) + fill the queue
  inside `with entry:__main__` + import semicolon (455 words).
- V4 = diet: V3 minus rules whose stumble appeared in fewer than 2 runs so far.
  Graph drops: here/self/visit-strings, `with Root entry`, lambda form, Optional narrowing.
  byLLM drops: return-type list, method form, multi-turn `conversation=`, "no body".
  Selection rule decided now, before seeing results: the final "new" skill per area is the V-version with
  the lowest tuning turns/run among those that pass everything.

## Phase 4c results (tuning tasks, 2 runs per task)

| Area | Arm | Words | Turns/run | Cost/run | Failed checks/run |
|---|---|---|---|---|---|
| graph | v3-graph | 601 | 10.3 | $0.19 | 0.2 |
| graph | v4-graph (diet) | 527 | 12.2 | $0.20 | 0.0 |
| byllm | v3-byllm | 455 | 7.0 | $0.12 | 0.5 |
| byllm | v4-byllm (diet) | 390 | 7.5 | $0.13 | 0.3 |

- All 24 passed. By the pre-set rule the finalists are V3 graph and V3 byLLM.
- The diet did not help in either area: the cut rules (here/self, Root entry, lambda, Optional; method form,
  conversation, return types) cost a little when missing, or the difference is noise (2 runs per task).
- byLLM V3 now matches today's skill (7.0 vs 7.2 turns) at a quarter of the words.

## Phase 5: final check on held-out tasks (started)

| Tasks | Arms (2 runs each) |
|---|---|
| 3 graph | none, today-graph, new-graph (V3, 601 w), new-merged (998 w) |
| 3 byLLM | none, today-byllm, new-byllm (V3, 455 w), new-merged |
| 2 mixed | none, today-both, new-split (V3 graph + V3 byLLM as two files), new-merged (one file) |
| 3 graph + 3 byLLM | new-split, 1 run each: does having the other area's skill around hurt? |

70 runs. new-merged is the two V3 skills in one file with one description (`candidates/merged/v3/jac`).

## Phase 5 results: held-out tasks (70 runs)

Full tables: `final-table.md`, `final-rank.md`.

| Area | Arm | Words | Pass | Turns/run | Cost/run | Failed checks/run |
|---|---|---|---|---|---|---|
| graph | none | 0 | 5/6 | 47.0 | $1.09 | 4.5 |
| graph | today-graph | 3,727 | 6/6 | 45.7 | $1.06 | 2.0 |
| graph | **new-graph (V3)** | 601 | 6/6 | **12.5** | **$0.27** | 0.2 |
| graph | new-merged | 998 | 5/6 | 15.5 | $0.35 | 0.3 |
| graph | new-split (1 run/task) | 1,056 | 3/3 | 11.3 | $0.25 | 0.3 |
| byllm | none | 0 | 6/6 | 46.3 | $1.02 | 1.0 |
| byllm | today-byllm | 1,845 | 6/6 | 10.0 | $0.20 | 0.7 |
| byllm | **new-byllm (V3)** | 455 | 6/6 | **6.7** | **$0.13** | 0.2 |
| byllm | new-merged | 998 | 6/6 | 6.8 | $0.14 | 0.2 |
| byllm | new-split (1 run/task) | 1,056 | 3/3 | 7.0 | $0.13 | 0.3 |
| both | none | 0 | 2/4 | 54+ (2 timed out, counted 0 by mistake; see note) | $0.30+ | 2.0 |
| both | today-both | 5,086 | 4/4 | 14.2 | $0.30 | 0.2 |
| both | **new-split** | 1,056 | 4/4 | 8.0 | $0.15 | 0.0 |
| both | new-merged | 998 | 4/4 | 7.5 | $0.18 | 0.2 |

- The tuning result holds on tasks the skills were never tuned on: V3 graph uses 3.7x fewer turns than today's
  graph skills, V3 byLLM 1.5x fewer than today's byLLM skill, at a sixth and a quarter of the words.
- Today's graph skills barely beat no skill on held-out turns (45.7 vs 47.0) but halve failed checks and
  pass everything. They spend the turns on debugging runs (one run: 28 `jac run` calls, 88 turns).
  Blocked `jac guide` calls (they point to it) cost at most ~3 turns a run, so that is not the cause.
- Merged (one file) vs split (two files): no real difference on byLLM or mixed tasks; merged is a bit worse
  on graph-only tasks (15.5 vs 12.5, within noise). Having the other area's skill loaded did not hurt.
- First correctness failures of the night: the no-skill arm failed 2 of 4 mixed runs (compile/run errors).

### Grader bug found and fixed (tutor task)

4 runs "failed" `correct is described to the model`. The code was right: students who also wrote
`sem Tutor.correct.sentence = "The learner's ..."` made the request text contain both quote kinds, so
`str(m.seen[0])` escaped the apostrophe as `learner\'s` and the substring check missed. Fixed the assert
(`.replace("\\'", "'")`), re-validated reference and 3 wrong solutions, regraded all 9 tutor runs: 9/9 pass.
Originals kept in each result.json as `grade_original`; new grades in `regrade.json`.

### New jac bug: untyped edge traversal breaks importers

Both wiki "failures" (none r2, new-merged r2) pass `jac check` and `jac run main.jac`, but any file that
imports `main.jac` (the hidden tests, or a plain `jac run imp.jac`) dies with
`LinkPlanError: main.jac is not a native unit ... lowering produced no native interface`.
Trigger: `for e in [edge a --> b] { ... e.anchor ... }` with `edge Link: Page --> Page { has anchor: str; }`.
The typed form `[edge a ->:Link:-> b]` works. new-merged r2 hit it via `e.__jac__.target.archetype`
(E5092 native lowering failed). Repro in scratchpad `native.hljN/` (main.jac, imp.jac, t.jac). Not filed.
These are real failures of the contract, caused by jac, not by wrong logic.

### Silent wrong answers

Across 142 graded tuning + held-out runs, only 2 passed check and run but failed hidden tests: both are the
jac import bug above. With these models, skills change effort, not correctness, except where jac itself traps.

Totals: 174 valid student runs (+6 discarded: contaminated, invalid, canary, smoke), ~$72.50 student cost.

### Correction (morning of 11-16)

The mixed no-skill average (14.0 turns) was wrong. Both citations runs hit the 900 s agent timeout; their
result.json has no `turns`, and tune_table.py counted that as 0. Transcripts show 72 and 89 tool calls before
the cutoff, so the true average is at least (72 + 89 + 26 + 30) / 4 = 54 turns. Cost is also an undercount.
No other run in any batch timed out.

### Found while moving to jac-skill-lab: no-skill students unpack sample projects

17 runs, all in the `none` arm (4 explore, 6 tune, 7 final), ran `jac create --awesome` (or `jac create <name> --awesome`).
That unpacks a large sample Jac project (a website, a "ninjaclaw" agent, docs pages) into the student's folder.
The students then grepped it for real examples of `by llm`, `sem`, edges and walkers. It is allowed (`Bash(jac:*)`,
and grep inside the work folder), and a real user's agent can do the same. Effect on results: it makes the
no-skill baseline easier, so the measured skill gains are, if anything, understated. Students with skills never
did it. The unpacked projects were stripped from the saved `final/` folders (a `.REMOVED.txt` marks each).
Open question for the next experiment: block `jac create` for students, or keep it as a realistic resource.
