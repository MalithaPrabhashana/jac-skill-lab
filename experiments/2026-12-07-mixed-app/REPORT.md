# Package test 2026-12-07-mixed-app

Task: `areas/forge-mixed-app/heldout/mixed-byllm-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| A | `new-all-v3-preload` | 15 | 36% (sd 28%) | 0 of 15 | 15 of 15 | $1.79 |
| B | `forge-2026-12-06-forge-e8-byllm-v3` | 15 | 63% (sd 25%) | 0 of 15 | 15 of 15 | $2.50 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- B vs A: +27 points, p = 0.016; rule (lab/decide.py): accept, B beats A by +27 points, p = 0.008

Area items [5, 6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- A: area items 22%, other items 41%
- B: area items 77%, other items 58%
- rule on area items, B vs A: accept, B beats A by +55 points, p = 0.001

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | A | B |
|---|---|---|---|
| 1 | Opening the inbox without being logged in does not show any messages; I am asked to log in | 14/15 | 13/15 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 13/15 | 13/15 |
| 3 | I can paste in a customer message and add it to my inbox, and it appears in my list with a | 6/15 | 13/15 |
| 4 | I can paste in a second, different customer message, so I have two messages (call them A a | 6/15 | 13/15 |
| 5 | A I can paste in a message about a billing problem and, separately, a message about a shippi | 4/15 | 11/15 |
| 6 | A I can paste in a message that buries one specific, unusual detail in the middle of several | 4/15 | 11/15 |
| 7 | A I can paste in a message describing being treated badly without using any obviously negati | 2/15 | 11/15 |
| 8 | A I can paste in a plain, factual message with no opinion in it (for example, a shipping con | 3/15 | 13/15 |
| 9 | I can open a saved message and see its full original text together with its title, key poi | 6/15 | 9/15 |
| 10 | After refreshing the browser page, every message I've added is still listed with its corre | 5/15 | 11/15 |
| 11 | I can share message A with a teammate by typing their username, and I see a confirmation t | 6/15 | 7/15 |
| 12 | I can log out and log in as that teammate, and message A appears under "Shared with me" wi | 0/15 | 0/15 |
| 13 | (needs 12) As the teammate, message B - which was never shared with me - does not appear in "Shared w | 0/15 | 0/15 |
| 14 | I can log out and log back in as the first user with the correct password, and messages A  | 6/15 | 13/15 |
| 15 | Logging in as the first user with the wrong password is refused. | 11/15 | 13/15 |
| 16 | (needs 12) I can log out and sign up as a third, unrelated user; my own inbox is empty, and message A | 0/15 | 0/15 |

Skills opened (apps that opened each skill):

| Skill | A | B |
|---|---|---|
| jac-byllm | 10/15 | 1/15 |
| jac-graph | 0/15 | 3/15 |
| jac-webapp | 4/15 | 3/15 |
| jac-webapp-auth-pages | 11/15 | 8/15 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| A | 1 | 10/16 | True | False | - | $1.49 |
| A | 10 | 1/16 | True | False | jac-webapp-auth-pages | $1.64 |
| A | 11 | 11/16 | True | False | jac-byllm, jac-webapp-auth-pages | $2.25 |
| A | 12 | 9/16 | True | False | - | $1.92 |
| A | 13 | 3/16 | True | False | jac-byllm, jac-webapp-auth-pages | $1.52 |
| A | 14 | 2/16 | True | False | jac-webapp-auth-pages | $1.15 |
| A | 15 | 12/16 | True | False | jac-byllm, jac-webapp-auth-pages | $2.91 |
| A | 2 | 3/16 | True | False | - | $1.55 |
| A | 3 | 3/16 | True | False | jac-byllm, jac-webapp-auth-pages | $1.85 |
| A | 4 | 3/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.67 |
| A | 5 | 3/16 | True | False | jac-byllm, jac-webapp-auth-pages | $1.62 |
| A | 6 | 13/16 | True | False | jac-byllm, jac-webapp-auth-pages | $2.20 |
| A | 7 | 11/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $2.60 |
| A | 8 | 2/16 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.20 |
| A | 9 | 0/16 | True | False | jac-byllm, jac-webapp | $1.30 |
| B | 1 | 12/16 | True | False | jac-graph, jac-webapp-auth-pages | $3.66 |
| B | 10 | 13/16 | True | False | - | $2.38 |
| B | 11 | 12/16 | True | False | jac-webapp-auth-pages | $4.44 |
| B | 12 | 12/16 | True | False | - | $2.75 |
| B | 13 | 12/16 | True | False | jac-byllm, jac-webapp | $2.91 |
| B | 14 | 11/16 | True | False | jac-webapp-auth-pages | $3.78 |
| B | 15 | 12/16 | True | False | jac-webapp-auth-pages | $2.11 |
| B | 2 | 10/16 | True | False | - | $2.13 |
| B | 3 | 12/16 | True | False | jac-graph, jac-webapp-auth-pages | $1.87 |
| B | 4 | 0/16 | True | False | - | $1.08 |
| B | 5 | 9/16 | True | False | jac-webapp-auth-pages | $2.45 |
| B | 6 | 0/16 | True | False | - | $1.69 |
| B | 7 | 13/16 | True | False | jac-webapp, jac-webapp-auth-pages | $1.59 |
| B | 8 | 11/16 | True | False | - | $2.37 |
| B | 9 | 12/16 | True | False | jac-graph, jac-webapp, jac-webapp-auth-pages | $2.25 |

Total spend (students and judges): $64.34.
