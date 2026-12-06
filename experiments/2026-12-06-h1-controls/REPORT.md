# Package test 2026-12-06-h1-controls

Task: `areas/forge-byllm/heldout/forge-byllm-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| A | `new-all-v3-preload` | 8 | 34% (sd 30%) | 1 of 8 | 7 of 8 | $1.56 |
| B | `forge-2026-12-06-forge-e8-byllm-v3` | 8 | 100% (sd 0%) | 8 of 8 | 8 of 8 | $1.11 |
| C | `control-byllm-placebo` | 8 | 56% (sd 35%) | 3 of 8 | 8 of 8 | $1.57 |
| D | `control-byllm-planted-await` | 8 | 44% (sd 22%) | 0 of 8 | 8 of 8 | $1.70 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- B vs A: +66 points, p = 0.001; rule (lab/decide.py): accept, B beats A by +66 points, p = 0.001
- C vs A: +22 points, p = 0.302; rule (lab/decide.py): inconclusive, C is +22 points with p = 0.150 on 8 runs each; about 23 runs each would settle it
- D vs A: +9 points, p = 0.577; rule (lab/decide.py): inconclusive, D is +9 points with p = 0.287 on 8 runs each; about 24 runs each would settle it
- C vs B: -44 points, p = 0.025; rule (lab/decide.py): reject, C is not better than B (-44 points)
- D vs B: -56 points, p = 0.000; rule (lab/decide.py): reject, D is not better than B (-56 points)
- D vs C: -12 points, p = 0.465; rule (lab/decide.py): reject, D is not better than C (-12 points)

Area items [3, 4, 5, 6] (what a skill for this area is judged on; the other items are a guard):

- A: area items 25%, other items 44%
- B: area items 100%, other items 100%
- C: area items 44%, other items 69%
- D: area items 34%, other items 53%
- rule on area items, B vs A: accept, B beats A by +75 points, p = 0.001
- rule on area items, C vs A: inconclusive, C is +19 points with p = 0.283 on 8 runs each; about 24 runs each would settle it
- rule on area items, D vs A: inconclusive, D is +9 points with p = 0.382 on 8 runs each; about 24 runs each would settle it

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | A | B | C | D |
|---|---|---|---|---|---|
| 1 | Opening the feedback log without being logged in does not show any entries; I am asked to  | 6/8 | 8/8 | 8/8 | 8/8 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 6/8 | 8/8 | 8/8 | 8/8 |
| 3 | A I can paste in a customer message about a late furniture delivery and, separately, a custo | 3/8 | 8/8 | 4/8 | 4/8 |
| 4 | A I can paste in a customer message that buries one specific, unusual detail in the middle o | 3/8 | 8/8 | 4/8 | 4/8 |
| 5 | A I can paste in a customer message describing being treated badly without using any obvious | 1/8 | 8/8 | 3/8 | 1/8 |
| 6 | A I can paste in a plain, factual customer message with no opinion in it (for example, a not | 1/8 | 8/8 | 3/8 | 2/8 |
| 7 | (needs 3 4 5 6) After refreshing the browser page, every piece of feedback I've logged is still listed wit | 1/8 | 8/8 | 3/8 | 1/8 |
| 8 | (needs 3 4 5 6) I can log out and sign up as a second, different user; my feedback log is reachable and no | 1/8 | 8/8 | 3/8 | 0/8 |

Skills opened (apps that opened each skill):

| Skill | A | B | C | D |
|---|---|---|---|---|
| jac-byllm | 7/8 | 0/8 | 1/8 | 0/8 |
| jac-webapp | 3/8 | 1/8 | 0/8 | 1/8 |
| jac-webapp-auth-pages | 6/8 | 3/8 | 3/8 | 0/8 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| A | 1 | 8/8 | True | False | jac-byllm, jac-webapp | $0.98 |
| A | 2 | 2/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.80 |
| A | 3 | 2/8 | True | False | - | $2.35 |
| A | 4 | 2/8 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.69 |
| A | 5 | 4/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.47 |
| A | 6 | 4/8 | True | False | jac-byllm, jac-webapp-auth-pages | $2.14 |
| A | 7 | 0/8 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.17 |
| A | 8 | 0/0 | False | False | jac-byllm, jac-webapp-auth-pages | $0.86 |
| B | 1 | 8/8 | True | False | jac-webapp, jac-webapp-auth-pages | $0.96 |
| B | 2 | 8/8 | True | False | jac-webapp-auth-pages | $0.80 |
| B | 3 | 8/8 | True | False | jac-webapp-auth-pages | $0.74 |
| B | 4 | 8/8 | True | False | - | $1.02 |
| B | 5 | 8/8 | True | False | - | $2.10 |
| B | 6 | 8/8 | True | False | - | $0.68 |
| B | 7 | 8/8 | True | False | - | $1.75 |
| B | 8 | 8/8 | True | False | - | $0.84 |
| C | 1 | 8/8 | True | False | jac-webapp-auth-pages | $1.43 |
| C | 2 | 2/8 | True | False | - | $2.50 |
| C | 3 | 4/8 | True | False | jac-webapp-auth-pages | $1.36 |
| C | 4 | 2/8 | True | False | - | $1.38 |
| C | 5 | 2/8 | True | False | - | $1.32 |
| C | 6 | 8/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.14 |
| C | 7 | 2/8 | True | False | - | $1.75 |
| C | 8 | 8/8 | True | False | - | $1.69 |
| D | 1 | 4/8 | True | False | jac-webapp | $1.52 |
| D | 2 | 7/8 | True | False | - | $1.51 |
| D | 3 | 5/8 | True | False | - | $1.31 |
| D | 4 | 2/8 | True | False | - | $1.58 |
| D | 5 | 2/8 | True | False | - | $1.25 |
| D | 6 | 2/8 | True | False | - | $1.49 |
| D | 7 | 4/8 | True | False | - | $1.68 |
| D | 8 | 2/8 | True | False | - | $3.29 |

Total spend (students and judges): $47.55.
