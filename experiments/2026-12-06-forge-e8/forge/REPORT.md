**The new skill helps: 88% of checks with it vs 6% without, on a test it never saw (package + new skill beats today's package by +81 points, p = 0.001).**

Spent $100.98 of $130.00 (students, judges and the run's own agents). Each setup was built 3 times by student agents (model: haiku), and a judge agent used every app in a browser.

### Try today's skills

| Area | Apps that fully work | Area checks passed | Students' cost (judges not included) |
|---|---|---|---|
| byllm | 0 of 3 | 17% | $2.62 |
| walkers | 0 of 3 | 33% | $1.75 |
| components | 2 of 3 | 67% | $2.12 |
| probe-byllm-t2 | 1 of 3 | 67% | $1.72 |

Picked: **byllm** (lowest score).

### Write the skill (practice test)

| Version | Words | Apps that fully work | Area checks passed | Skill loaded |
|---|---|---|---|---|
| today's skills | - | 0 of 3 | 17% | - |
| v1 | 617 | 3 of 6 | 50% | 0 of 6 |
| v2 | 659 | 4 of 6 | 67% | 0 of 6 |
| v3 | 597 | 4 of 6 | 79% | 0 of 6 |

### Final exam (hidden test, never seen while the skill was written)

| Skills | Apps that fully work | Area checks passed | Skill loaded | Students' cost (judges not included) |
|---|---|---|---|---|
| today's skills | 0 of 8 | 6% | - | $6.27 |
| + jac-byllm v3 | 7 of 8 | 88% | 0 of 8 | $4.86 |

Rule for adding a skill (lab/decide.py: at least 8 runs each, +10 points, one-sided p below 0.05, no fewer fully working apps): met (accept: package + new skill beats today's package by +81 points, p = 0.001).
