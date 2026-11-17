# multifile skill versions

Tuning tasks: multifile-L1-01-tally, multifile-L2-02-transit, multifile-L3-03-tickets; 2 runs per task per
version (6 runs). Experiment 2026-11-17-multifile, jac 0.39.2, Sonnet students. Baselines on the same
tasks: none 44.3 turns/run (5/6 pass), today-multifile (3,958 words) 33.7 (6/6).

| Version | Words | What changed | Why (which stumbles) | Pass | Turns/run on tuning |
|---|---|---|---|---|---|
| v1 | 582 | first version: one line per rule candidate, grouped by sub-topic, short verified snippets | F1 to F10 (explore), F15 to F17 (baseline) | 6/6 | 19.0 |
| v2 | 602 | v1's rules as one-liners, snippets replaced by one complete 8-file example project | question: does one complete example help? (no: same turns) | 6/6 | 19.2 |
| v3 | 602 | v1 + "no `;` after the `}`" (E0030) + "try behaviour in a test in `tests/`, not a scratch file" | E0030 in 2 v1 runs; undeletable scratch files in 2 round-1 runs (8 to 12 turns) | 6/6 | **17.2** (winner) |
| v4 | 506 | v3 minus rules for stumbles seen in fewer than 2 runs (tests/ paths, bare sibling import, Python import form, `global`) | question: can it be shorter? (no: 26.2, one 69-turn run) | 6/6 | 26.2 |

Winner by the rule fixed in plan.md: v3 (lowest turns among all-pass versions; v1 is 10.5% above it,
outside the 10% band). Copied to `skills/new/jac-multifile`, arm `arms/new-multifile.arm`.
