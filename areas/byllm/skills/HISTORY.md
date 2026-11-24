# byllm skill versions

Each version is a folder here. Scores: experiment 2026-11-16-graph-byllm, tuning tasks, 6 runs per row.
Diffs between versions: `experiments/2026-11-16-graph-byllm/evolution/`.

| Version | Words | What changed | Why | Turns/run |
|---|---|---|---|---|
| v1 | 354 | API sheet: one compiling example + rules (sem, tools, conversation, errors, MockLLM) | is a very short skill enough? | 9.3 |
| v2 | 330 | v1 with the example turned into rules | format: does the example help? (no difference) | 9.8 |
| **v3** | **455** | v1 + MockLLM output counting (a failed conversion retries 3 times, using 4 outputs), fill outputs inside `with entry`, no `;` after `import from` | stumbles left in v1/v2 runs | **7.0** |
| v4 | 390 | v3 minus 4 rules not yet needed (return types, method form, conversation, "no body") | diet (it could not) | 7.5 |
| v5 | 482 | v3 with the MockLLM declared after the types, outputs filled in the `glob` itself; the rule now says `with entry:__main__` never runs when a web app or test imports the file | 2026-11-19 combined experiment: 2 of 8 `new-all-v2` runs copied `MockLLM(outputs=[])` and filled it in `with entry:__main__` (or not at all), so the app showed no demo answer. Checked in the container: the example serves the demo answer through a web app; filled in `with entry:__main__` it shows nothing | combined tasks (`experiments/2026-11-20-pronet`, plan v3) |

Baselines: no skill 28.3, today's jac 0.39.2 skills (1,845 words) 7.2.
Current best: **v3** (held-out: 6.7 turns vs 10.0 for today's skills).
Combined tasks: v5 (2026-11-20, `arms/new-all-v3.arm`).
