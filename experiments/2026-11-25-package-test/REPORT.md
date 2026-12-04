# Package test 2026-11-25-package-test

Task: `areas/forge-streaming/heldout/forge-streaming-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| A | `new-all-v3` | 8 | 58% (sd 31%) | 1 of 8 | 8 of 8 | $1.73 |
| B | `forge-2026-11-23-forge-poc-streaming-v2` | 8 | 35% (sd 20%) | 0 of 8 | 7 of 8 | $1.52 |
| C | `forge-poc-streaming-v2-preload` | 8 | 75% (sd 15%) | 1 of 8 | 8 of 8 | $2.39 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- B vs A: -24 points, p = 0.138; rule (lab/decide.py): reject, B is not better than A (-24 points)
- C vs A: +17 points, p = 0.286; rule (lab/decide.py): inconclusive, C is +17 points with p = 0.145 on 8 runs each; about 22 runs each would settle it
- C vs B: +40 points, p = 0.002; rule (lab/decide.py): accept, C beats B by +40 points, p = 0.001

By kind of check (passes out of possible):

| Checks | A | B | C |
|---|---|---|---|
| Streaming: answer shown, saved, listed, reopened | 18 of 32 | 10 of 32 | 23 of 32 |
| Login: logged out, signup, second user, password | 23 of 32 | 15 of 32 | 30 of 32 |
| Stop keeps partial words | 1 of 8 | 0 of 8 | 1 of 8 |

Every check (apps that passed it):

| # | Check | A | B | C |
|---|---|---|---|---|
| 1 | Opening the study helper without being logged in does not show any past questions; I am as | 7/8 | 5/8 | 8/8 |
| 2 | I can sign up with a new username and password, and afterwards I am logged in and can ask  | 6/8 | 4/8 | 6/8 |
| 3 | I can type a question and submit it, and I can read its full answer on the page once it is | 5/8 | 2/8 | 4/8 |
| 4 | While an answer is still being written onto the page, clicking Stop leaves some of the wor | 1/8 | 0/8 | 1/8 |
| 5 | A question I let finish normally shows its full answer right away, and reopening it later  | 3/8 | 2/8 | 4/8 |
| 6 | My questions appear in a list I can come back to; asking a second question keeps the first | 6/8 | 4/8 | 8/8 |
| 7 | Clicking a question in my list opens that question's own saved answer, not a different que | 4/8 | 2/8 | 7/8 |
| 8 | I can log out. After signing up as a second, different user, none of the first user's ques | 6/8 | 3/8 | 8/8 |
| 9 | After logging out, logging in as the first user with a wrong password is refused, and with | 4/8 | 3/8 | 8/8 |

Skills opened (apps that opened each skill):

| Skill | A | B | C |
|---|---|---|---|
| jac-byllm | 5/8 | 3/8 | 0/8 |
| jac-graph | 2/8 | 1/8 | 0/8 |
| jac-streaming | 0/8 | 8/8 | 1/8 |
| jac-webapp | 5/8 | 5/8 | 0/8 |
| jac-webapp-auth-pages | 8/8 | 6/8 | 0/8 |

Login checks, by whether the student opened `jac-webapp-auth-pages` (all setups pooled): opened 68% over 14 apps, not opened 75% over 10 apps. Setup C has the text preloaded, so for C 'not opened' still means it was read.

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| A | 1 | 5/9 | True | False | jac-byllm, jac-webapp-auth-pages | $1.96 |
| A | 2 | 5/9 | True | False | jac-byllm, jac-graph, jac-webapp-auth-pages | $2.33 |
| A | 3 | 0/9 | True | False | jac-graph, jac-webapp, jac-webapp-auth-pages | $0.66 |
| A | 4 | 9/9 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.84 |
| A | 5 | 7/9 | True | False | jac-byllm, jac-webapp, jac-webapp-auth-pages | $1.77 |
| A | 6 | 2/9 | True | False | jac-byllm, jac-webapp-auth-pages | $1.56 |
| A | 7 | 6/9 | True | False | jac-webapp, jac-webapp-auth-pages | $1.97 |
| A | 8 | 8/9 | True | False | jac-webapp, jac-webapp-auth-pages | $1.77 |
| B | 1 | 2/9 | True | False | jac-graph, jac-streaming, jac-webapp-auth-pages | $2.26 |
| B | 2 | 2/9 | True | False | jac-byllm, jac-streaming, jac-webapp-auth-pages | $1.83 |
| B | 3 | 6/9 | True | False | jac-streaming, jac-webapp, jac-webapp-auth-pages | $1.45 |
| B | 4 | 3/9 | True | False | jac-byllm, jac-streaming, jac-webapp | $1.50 |
| B | 5 | 0/0 | False | False | jac-byllm, jac-streaming, jac-webapp-auth-pages | $1.30 |
| B | 6 | 4/9 | True | False | jac-streaming, jac-webapp | $1.63 |
| B | 7 | 3/9 | True | False | jac-streaming, jac-webapp, jac-webapp-auth-pages | $0.96 |
| B | 8 | 5/9 | True | False | jac-streaming, jac-webapp, jac-webapp-auth-pages | $1.24 |
| C | 1 | 6/9 | True | False | - | $2.16 |
| C | 2 | 8/9 | True | False | - | $3.53 |
| C | 3 | 5/9 | True | False | - | $1.78 |
| C | 4 | 5/9 | True | False | - | $2.39 |
| C | 5 | 9/9 | True | False | - | $2.26 |
| C | 6 | 6/9 | True | False | - | $1.48 |
| C | 7 | 7/9 | True | False | - | $2.68 |
| C | 8 | 8/9 | True | False | jac-streaming | $2.81 |

Total spend (students and judges): $45.13.
