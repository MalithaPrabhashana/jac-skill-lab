# Package test 2026-12-07-ablate-byllm

Task: `areas/forge-byllm/tuning/forge-byllm-practice`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| full | `new-all-v3-preload` | 8 | 22% (sd 15%) | 0 of 8 | 8 of 8 | $1.54 |
| minus | `ablate-minus-byllm` | 8 | 56% (sd 46%) | 4 of 8 | 8 of 8 | $1.30 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- minus vs full: +34 points, p = 0.113; rule (lab/decide.py): inconclusive, minus is +34 points with p = 0.057 on 8 runs each; about 12 runs each would settle it

Area items [3, 4, 5, 6] (what a skill for this area is judged on; the other items are a guard):

- full: area items 6%, other items 38%
- minus: area items 56%, other items 56%
- rule on area items, minus vs full: accept, minus beats full by +50 points, p = 0.022

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | full | minus |
|---|---|---|---|
| 1 | Opening the summaries area without being logged in does not show any summaries; I am asked | 6/8 | 5/8 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 6/8 | 5/8 |
| 3 | A I can paste in a passage about planning a backpacking trip and, separately, a passage abou | 1/8 | 5/8 |
| 4 | A I can paste in a passage that buries one specific, unusual detail in the middle of several | 0/8 | 4/8 |
| 5 | A I can paste in a passage describing being treated badly without using any obviously negati | 0/8 | 4/8 |
| 6 | A I can paste in a plain, factual passage with no opinion in it (for example, a bus or train | 1/8 | 5/8 |
| 7 | (needs 3 4 5 6) After refreshing the browser page, every summary I've added is still listed with its corre | 0/8 | 4/8 |
| 8 | (needs 3 4 5 6) I can log out and sign up as a second, different user; my summaries area is reachable and  | 0/8 | 4/8 |

Skills opened (apps that opened each skill):

| Skill | full | minus |
|---|---|---|
| jac-byllm | 6/8 | 0/8 |
| jac-webapp | 3/8 | 2/8 |
| jac-webapp-auth-pages | 6/8 | 4/8 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| full | 1 | 2/8 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.54 |
| full | 2 | 2/8 | True | False | - | $1.33 |
| full | 3 | 0/8 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.03 |
| full | 4 | 2/8 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.57 |
| full | 5 | 0/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.96 |
| full | 6 | 2/8 | True | False | - | $1.24 |
| full | 7 | 2/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.88 |
| full | 8 | 4/8 | True | False | jac-byllm, jac-webapp-auth-pages | $1.79 |
| minus | 1 | 0/8 | True | False | - | $1.30 |
| minus | 2 | 8/8 | True | False | jac-webapp-auth-pages | $1.07 |
| minus | 3 | 4/8 | True | False | - | $1.49 |
| minus | 4 | 0/8 | True | False | - | $1.48 |
| minus | 5 | 0/8 | True | False | jac-webapp, jac-webapp-auth-pages | $1.20 |
| minus | 6 | 8/8 | True | False | - | $1.44 |
| minus | 7 | 8/8 | True | False | jac-webapp-auth-pages | $1.09 |
| minus | 8 | 8/8 | True | False | jac-webapp, jac-webapp-auth-pages | $1.31 |

Total spend (students and judges): $22.72.
