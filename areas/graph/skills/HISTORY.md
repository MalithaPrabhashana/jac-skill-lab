# graph skill versions

Each version is a folder here. Scores: experiment 2026-11-16-graph-byllm, tuning tasks, 6 runs per row.
Diffs between versions: `experiments/2026-11-16-graph-byllm/evolution/`.

| Version | Words | What changed | Why | Turns/run |
|---|---|---|---|---|
| v1 | 354 | one line per blind spot from explore: edge endpoints, old syntax, reserved words, bare generics, bool predicate crash, root persistence | is a very short skill enough? | 14.7 |
| v2 | 561 | v1 + one complete worked program that runs as is | format: does an example help? | 12.5 |
| **v3** | **601** | v2 + commas in edge filters, `-->` in edge declarations, no `;` after `import from` | stumbles left in v1/v2 runs | **10.3** |
| v4 | 527 | v3 minus 4 rules seen in fewer than 2 runs | diet: what can go? (it could not) | 12.2 |

Baselines: no skill 61.5, today's jac 0.39.2 skills (3,727 words) 23.8.
Current best: **v3** (held-out: 12.5 turns vs 45.7 for today's skills).
