# Overnight skill experiment, 2026-11-16: report

jac 0.39.2 (released binary), students = Claude Sonnet via headless `claude -p`, overseer = Opus.
Two areas: graph (nodes, edges, walkers) and byLLM. Jac scripts only. Every solution was compiled, run,
and graded by hidden tests. 174 valid student runs, about $72.50 of student cost.

## One-page summary

**Short skills written from what agents actually got wrong beat today's skills by a wide margin, on
tasks they were never tuned on.**

| Area (held-out tasks) | No skill | Today's skills | New skill | New vs today |
|---|---|---|---|---|
| Graph: turns per task | 47.0 | 45.7 (3,727 words) | **12.5** (601 words) | 3.7x fewer turns, 1/6 the words |
| byLLM: turns per task | 46.3 | 10.0 (1,845 words) | **6.7** (455 words) | 1.5x fewer turns, 1/4 the words |
| Mixed: turns per task | 54+, 2 of 4 timed out | 14.2 (5,086 words) | **8.0** (1,056 words) | 1.8x fewer turns, 1/5 the words |
| Cost per task (graph) | $1.09 | $1.06 | **$0.27** | 4x cheaper |

What we learned about the three open questions:

1. **Format.** One line per known trap, plus one complete program that runs as is. The worked example
   helped for graph (syntax area, 15% fewer turns), and was neutral for byLLM (API area). An API sheet
   with one compiling example is the best byLLM shape.
2. **How much to say.** About 450 to 600 words per area. Going longer (today's skills) costs turns
   because agents read it and still miss the traps. Going shorter (V4 "diet") also cost turns:
   every rule we cut came back as a stumble.
3. **Layout.** One file per area, or both areas in one file, made no real difference. Having the
   other area's skill loaded did not hurt. Separate files are easier to maintain and measure, so
   that is the recommendation.

Where the effort goes without skills is different per area:

- **Graph is a syntax area.** Agents write old Jac (backtick filters, edges without endpoints,
  reserved words as names). The cost is compile-fix loops.
- **byLLM is an API-knowledge area.** Agents almost never fail `jac check`. They spend 30+ turns
  discovering the API, mostly by writing Jac programs that print byLLM's own source with `inspect`.

Correctness barely moved: on Sonnet nearly every run ended with working code. **Skills change effort,
not correctness**, except where jac itself traps the agent. Two such traps were found (section 6).

How the loop worked, which is the part we can turn into a system:

```
  explore jobs (no grader)      cluster stumbles        write skill vN
  agents build freely   ---->   from transcripts  ---->  (rules + example)
          ^                                                     |
          |                                                     v
   held-out check  <----  pick by rule set in advance  <----  tuning tasks
   (tasks never seen)     (lowest turns, all pass)           (hidden tests)
```

## 1. Setup

| Piece | What it is |
|---|---|
| Students | `claude -p --model sonnet`, one fresh folder per run, only `jac` allowed in the shell, no web, no `jac guide`, no reading outside the folder |
| Grading | `jac check`, then `jac run`, then hidden `jac test` (grader file copied in after the student finishes) |
| byLLM without a real model | `MockLLM` from `jaclang.byllm.lib`; graders swap `main.llm` and assert on what the model was sent |
| Explore jobs | 16 open jobs, no grader; used only to find stumbles |
| Tuning tasks | 6 tasks (3 graph, 3 byLLM), each with a reference solution and 2 to 3 wrong solutions that the grader must reject |
| Held-out tasks | 8 tasks (3 graph, 3 byLLM, 2 mixed) written by a separate agent; I did not open them before the final check |
| Arms | none, today (0.39.2 exported skills), V1 to V4 per area, merged (both in one file), split (both, two files) |

Selection rule, fixed before results: the final skill per area is the version with the lowest tuning
turns per run among versions that pass everything.

## 2. What agents know and don't

### Graph (12 explore runs, then 72 tuning runs)

| Stumble without skills | Example | Cause |
|---|---|---|
| Edge declared without endpoints | `edge Follows {}` gives E2086 | model's prior is pre-0.39 Jac |
| Old or invented traversal syntax | `[here-->:Follows:-->(\`?User)]` | old Jac in training data |
| Reserved words as names | `walker = ...`, `for root, dirs, files in ...` | not told |
| Bare generics | `has visited: list = [];` gives E1036 | not told |
| `and` inside edge filters | needs commas | not told |
| `A -> B` in edge declarations | needs `-->` | not told |
| `import from main { ... };` | trailing `;` is an error | not told |
| `with root entry` | must be `Root` | not told |
| Graph persists across `jac run` | duplicate nodes on second run | surprising behaviour |
| Bare-bool edge filter | `[a ->:E:active:->]` crashes the compiler | **jac bug**, see section 6 |

What they already know: Python-like control flow, objects, comprehensions, the idea of walkers.

### byLLM (12 explore runs, then 72 tuning runs)

| Unknown without skills | How they found out |
|---|---|
| `MockLLM` constructor and how outputs are used | read the library source via `inspect` |
| Failed conversions retry 3 times, each using an output | not found; caused "outputs exhausted" in 6 runs |
| `sem` syntax for functions, params, fields | trial and error; `sem X = ("a" "b");` fails |
| `conversation=` for multi-turn | library source |
| Which exception means "could not convert" | library source |
| Filling outputs before the obj is declared | NameError in 2 runs |

## 3. Score against skill length

Tuning tasks, 6 runs per row. Every row passed every test.

| Graph version | Words | Turns/run | byLLM version | Words | Turns/run |
|---|---|---|---|---|---|
| none | 0 | 61.5 | none | 0 | 28.3 |
| V1 rules | 354 | 14.7 | V1 example + rules | 354 | 9.3 |
| V2 + worked example | 561 | 12.5 | V2 rules only | 330 | 9.8 |
| **V3** + 3 rules | **601** | **10.3** | **V3** + output counting | **455** | **7.0** |
| V4 diet | 527 | 12.2 | V4 diet | 390 | 7.5 |
| today | 3,727 | 23.8 | today | 1,845 | 7.2 |

The curve is not "shorter is better". It is "the right 500 words". Each version added only rules for
stumbles seen in the previous round, and each cut rule cost turns again.

## 4. Format: example vs rules

| Area | Rules only | Rules + one full example | Verdict |
|---|---|---|---|
| Graph | 14.7 | 12.5 | example helps (syntax is easier to copy than to describe) |
| byLLM | 9.8 | 9.3 | no real difference; keep one compiling example as the API sheet |

## 5. Split vs merged, alone vs together (held-out)

| Tasks | new (one area) | new-split (both, 2 files) | new-merged (both, 1 file) |
|---|---|---|---|
| Graph | 12.5 | 11.3 (3 runs) | 15.5 |
| byLLM | 6.7 | 7.0 (3 runs) | 6.8 |
| Mixed | n/a | 8.0 | 7.5 |

All within noise. Recommendation: one skill per area, all loaded together.

## 6. Jac problems for the team (none filed)

1. **Bare-bool edge filter crashes the compiler.** `[a ->:E:active:->]` passes `jac check`, then
   `jac run` dies with "kernel jc_compile died with signal 11". Warning W2075 tells you to write
   exactly this form. Hit 6 of 12 baseline graph runs. Workaround: `active == True`.
2. **Untyped edge traversal breaks every importer.** With `edge Link: Page --> Page { has anchor: str; }`,
   `for e in [edge a --> b] { e.anchor }` passes `jac check` and `jac run main.jac`, but any other
   file that imports `main.jac` (a test, or a plain script) fails with `LinkPlanError: main.jac is not a
   native unit ... lowering produced no native interface`. The typed form `[edge a ->:Link:-> b]` works.
   Caused both graph failures on held-out tasks.
3. **Skills and diagnostics point at `jac guide`.** Today's skills send agents there. That's fine when
   it exists, but our blocked students spent up to 3 turns per run on it.

## 7. The new skill files

- Graph: `areas/graph/skills/v3/jac-graph/SKILL.md` (601 words)
- byLLM: `areas/byllm/skills/v3/jac-byllm/SKILL.md` (455 words)
- Merged: `areas/mixed/skills/v3-merged/jac` (998 words)
- Every version: `areas/<area>/skills/v1..v4/`, diffs in `evolution/`

They are experiment files, not ready to ship as is. Before putting them in the jac repo, merge them with
the parts of today's skills that cover ground these tasks didn't reach.

## 8. What the run could not show

- **One student model.** Sonnet only. A weaker model may show correctness gaps we didn't see.
- **Small samples.** About 2 runs per cell. Differences under about 20% are noise.
- **MockLLM only.** No real model calls, so prompt quality (does the `sem` text help a real model) is untested.
  visit-by-llm was left out because the repo tests it with a different helper.
- **Held-out tasks were written by an agent.** They use the same contract style as tuning tasks,
  and a few names overlap. A human-written held-out set would be stronger.
- **Students could still read library source** by writing Jac that prints it. I left this open
  because a real user's agent can do the same.
- **No-skill students could unpack sample code.** 17 no-skill runs used `jac create --awesome` to unpack a
  large sample Jac project and grep it for examples. That makes the no-skill baseline easier, so the
  measured gains are, if anything, understated.
- **Two grader mistakes were caught and fixed during the run** (a retry-count test in byllm-03,
  an apostrophe-escaping test in the tutor task). Originals are kept in each result. Graders written
  by agents need a check on real student code, not only on hand-written wrong solutions.

## 9. Toward a system

What worked and can be automated as is:

1. Open explore jobs with no grader find blind spots without anyone guessing them.
2. A script (`lab/stumbles.py`) turns transcripts into error codes and first messages per run.
3. The overseer writes one rule per stumble cluster, verifies the rule on the real jac binary, and
   runs the next round on tuning tasks.
4. A selection rule fixed in advance, then a held-out check, keeps the overseer honest.

What still needs a person or a better design:

- Writing graders. The two grader bugs were found only because I read failing runs by hand.
- Deciding when a stumble is a jac bug instead of a skill gap (2 of the biggest wins here are workarounds).
- More areas (plugins, codebase conversion, client apps) need their own explore jobs and graders.

Data: `notebook.md` (every phase), `tables/final-table.md`, `tables/final-rank.md`,
`results/<batch>/<run>/` (transcript, result, final code).
