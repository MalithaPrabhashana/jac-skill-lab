# Package test 2026-12-07-mixed-app

Task: `areas/forge-mixed-app/heldout/mixed-byllm-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| A | `new-all-v3-preload` | 8 | 38% (sd 26%) | 0 of 8 | 8 of 8 | $1.77 |
| B | `forge-2026-12-06-forge-e8-byllm-v3` | 8 | 52% (sd 31%) | 0 of 8 | 8 of 8 | $2.11 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- B vs A: +15 points, p = 0.347; rule (lab/decide.py): inconclusive, B is +15 points with p = 0.174 on 8 runs each; about 24 runs each would settle it

Area items [5, 6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- A: area items 22%, other items 43%
- B: area items 56%, other items 51%
- rule on area items, B vs A: inconclusive, B is +34 points with p = 0.085 on 8 runs each; about 15 runs each would settle it

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | A | B |
|---|---|---|---|
| 1 | Opening the inbox without being logged in does not show any messages; I am asked to log in | 8/8 | 6/8 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 8/8 | 6/8 |
| 3 | I can paste in a customer message and add it to my inbox, and it appears in my list with a | 3/8 | 6/8 |
| 4 | I can paste in a second, different customer message, so I have two messages (call them A a | 3/8 | 6/8 |
| 5 | A I can paste in a message about a billing problem and, separately, a message about a shippi | 2/8 | 4/8 |
| 6 | A I can paste in a message that buries one specific, unusual detail in the middle of several | 2/8 | 4/8 |
| 7 | A I can paste in a message describing being treated badly without using any obviously negati | 1/8 | 4/8 |
| 8 | A I can paste in a plain, factual message with no opinion in it (for example, a shipping con | 2/8 | 6/8 |
| 9 | I can open a saved message and see its full original text together with its title, key poi | 3/8 | 5/8 |
| 10 | After refreshing the browser page, every message I've added is still listed with its corre | 3/8 | 5/8 |
| 11 | I can share message A with a teammate by typing their username, and I see a confirmation t | 3/8 | 3/8 |
| 12 | I can log out and log in as that teammate, and message A appears under "Shared with me" wi | 0/8 | 0/8 |
| 13 | (needs 12) As the teammate, message B - which was never shared with me - does not appear in "Shared w | 0/8 | 0/8 |
| 14 | I can log out and log back in as the first user with the correct password, and messages A  | 3/8 | 6/8 |
| 15 | Logging in as the first user with the wrong password is refused. | 7/8 | 6/8 |
| 16 | (needs 12) I can log out and sign up as a third, unrelated user; my own inbox is empty, and message A | 0/8 | 0/8 |

Skills opened (apps that opened each skill):

| Skill | A | B |
|---|---|---|
| jac-byllm | 6/8 | 0/8 |
| jac-graph | 0/8 | 2/8 |
| jac-webapp | 3/8 | 1/8 |
| jac-webapp-auth-pages | 6/8 | 4/8 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| A | 1 | 10/16 | True | False | - | $1.49 |
| A | 2 | 3/16 | True | False | - | $1.55 |
| A | 3 | 3/16 | True | False | jac-byllm, jac-webapp-auth-pages | $1.85 |
| A | 4 | 3/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.67 |
| A | 5 | 3/16 | True | False | jac-byllm, jac-webapp-auth-pages | $1.62 |
| A | 6 | 13/16 | True | False | jac-byllm, jac-webapp-auth-pages | $2.20 |
| A | 7 | 11/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $2.60 |
| A | 8 | 2/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.20 |
| B | 1 | 12/16 | True | False | jac-graph, jac-webapp-auth-pages | $3.66 |
| B | 2 | 10/16 | True | False | - | $2.13 |
| B | 3 | 12/16 | True | False | jac-graph, jac-webapp-auth-pages | $1.87 |
| B | 4 | 0/16 | True | False | - | $1.08 |
| B | 5 | 9/16 | True | False | jac-webapp-auth-pages | $2.45 |
| B | 6 | 0/16 | True | False | - | $1.69 |
| B | 7 | 13/16 | True | False | jac-webapp, jac-webapp-auth-pages | $1.59 |
| B | 8 | 11/16 | True | False | - | $2.37 |

Total spend (students and judges): $31.04.
