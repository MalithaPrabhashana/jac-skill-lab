# How the skills evolved

Every version is kept in `areas/<area>/skills/<version>/`. Diffs between versions are in `evolution/`.
Scores are on the 3 tuning tasks per area, 2 runs per task (6 runs per row). Every run passed every hidden test.

## Graph

| Version | Words | What it is | Why | Turns/run | Cost/run |
|---|---|---|---|---|---|
| none | 0 | no skill | baseline | 61.5 | $1.32 |
| today | 3,727 | jac-essentials + jac-walker-patterns + jac-node-edge-patterns (0.39.2 export) | baseline | 23.8 | $0.49 |
| V1 | 354 | one line per blind spot seen in explore (endpoints, old syntax, reserved words, bare generics, bool predicate crash, root persistence, ...) | "is a very short skill enough?" | 14.7 | $0.28 |
| V2 | 561 | V1 + one complete worked program (runs as is) | format: does an example help? | 12.5 | $0.22 |
| **V3** | **601** | V2 + 3 rules from V1/V2 failures: commas in edge filters, `-->` in edge declarations, no `;` after `import from` | next tier of findings | **10.3** | **$0.19** |
| V4 | 527 | V3 minus 4 rules seen in fewer than 2 runs | diet: what can go? | 12.2 | $0.20 |

## byLLM

| Version | Words | What it is | Why | Turns/run | Cost/run |
|---|---|---|---|---|---|
| none | 0 | no skill | baseline | 28.3 | $0.57 |
| today | 1,845 | jac-essentials + jac-by-llm (0.39.2 export) | baseline | 7.2 | $0.14 |
| V1 | 354 | API sheet: one compiling example + rules (sem, tools, conversation, errors, MockLLM) | "is a very short skill enough?" | 9.3 | $0.16 |
| V2 | 330 | V1 with the example turned into rules | format: does the example help? | 9.8 | $0.16 |
| **V3** | **455** | V1 + MockLLM output counting (retries use outputs), fill outputs in `with entry`, no `;` after `import from` | from V1/V2 failures | **7.0** | **$0.12** |
| V4 | 390 | V3 minus 4 rules not yet needed (return types, method form, conversation, "no body") | diet | 7.5 | $0.13 |

## Merged

`areas/mixed/skills/v3-merged/jac`: graph V3 + byLLM V3 in one file with one description (998 words).

## Held-out check (tasks the skills never saw, 2 runs per task)

| Area | none | today | new (V3) | new-merged | Words today vs new |
|---|---|---|---|---|---|
| graph turns/run | 47.0 | 45.7 | **12.5** | 15.5 | 3,727 vs 601 |
| byLLM turns/run | 46.3 | 10.0 | **6.7** | 6.8 | 1,845 vs 455 |
| mixed turns/run | 54+ (2/4 timed out) | 14.2 | **8.0** (split) | 7.5 | 5,086 vs 1,056 |
