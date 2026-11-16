# byllm skill versions

Each version is a folder here. Scores: experiment 2026-11-16-graph-byllm, tuning tasks, 6 runs per row.
Diffs between versions: `experiments/2026-11-16-graph-byllm/evolution/`.

| Version | Words | What changed | Why | Turns/run |
|---|---|---|---|---|
| v1 | 354 | API sheet: one compiling example + rules (sem, tools, conversation, errors, MockLLM) | is a very short skill enough? | 9.3 |
| v2 | 330 | v1 with the example turned into rules | format: does the example help? (no difference) | 9.8 |
| **v3** | **455** | v1 + MockLLM output counting (a failed conversion retries 3 times, using 4 outputs), fill outputs inside `with entry`, no `;` after `import from` | stumbles left in v1/v2 runs | **7.0** |
| v4 | 390 | v3 minus 4 rules not yet needed (return types, method form, conversation, "no body") | diet (it could not) | 7.5 |

Baselines: no skill 28.3, today's jac 0.39.2 skills (1,845 words) 7.2.
Current best: **v3** (held-out: 6.7 turns vs 10.0 for today's skills).
