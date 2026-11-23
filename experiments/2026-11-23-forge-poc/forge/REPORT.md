# Forge run 2026-11-23-forge-poc

Student model haiku, 3 runs per cell, judged in a browser. Spent $106.48 of $150.0 (students, judges, gates and forge agents).

## Probe: where the current package falls short

| Area | Fully working | Mean checks passed | Student cost |
|---|---|---|---|
| streaming | 0/3 | 0.56 | $2.4 |
| persistence | 0/3 | 0.63 | $2.22 |
| sharing | 0/3 | 0.67 | $2.64 |
| styling | 1/3 | 0.67 | $1.64 |
| python-interop | 1/3 | 0.80 | $2.99 |

Picked: **streaming** (lowest mean).

## Tuning on the practice test

| Version | Words | Fully working | Mean | Skill loaded |
|---|---|---|---|---|
| v1 | 537 | 0/3 | 0.04 | 3/3 |
| v2 | 599 | 0/3 | 0.81 | 3/3 |

## Final exam (written separately, never seen while tuning)

| Setup | Fully working | Mean | Skill loaded | Student cost |
|---|---|---|---|---|
| package | 0/3 | 0.41 | - | $1.93 |
| package + jac-streaming v2 | 0/3 | 0.41 | 3/3 | $2.19 |

Merge rule (no worse on the final exam): met.
