# Package test 2026-12-05-forge-v3

Task: `areas/forge-sharing/heldout/forge-sharing-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| final-base | `new-all-v3-preload` | 16 | 51% (sd 25%) | 0 of 16 | 16 of 16 | $2.22 |
| final-best | `forge-2026-12-05-forge-v3-sharing-v2` | 16 | 65% (sd 14%) | 0 of 16 | 16 of 16 | $2.67 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- final-best vs final-base: +14 points, p = 0.081; rule (lab/decide.py): accept, final-best beats final-base by +14 points, p = 0.040

Area items [6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- final-base: area items 0%, other items 76%
- final-best: area items 6%, other items 94%
- rule on area items, final-best vs final-base: inconclusive, final-best is +6 points with p = 0.243 on 16 runs each; about 20 runs each would settle it

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | final-base | final-best |
|---|---|---|---|
| 1 | Opening the recipe box without logging in does not show any recipes; I am asked to log in  | 14/16 | 16/16 |
| 2 | I can sign up as a new user with a username and password, and afterwards I am logged in an | 13/16 | 16/16 |
| 3 | I can add a recipe with a title, ingredients and instructions, and it appears in my list;  | 11/16 | 14/16 |
| 4 | I can add a second recipe, so I have two, and both are listed. | 12/16 | 15/16 |
| 5 | I can log out and sign up as a second, different user; that user's own recipe list and the | 12/16 | 14/16 |
| 6 | A Logging back in as the first user, I can share one recipe with the second user by typing t | 0/16 | 2/16 |
| 7 | A (needs 6) Logging back in as the first user and changing the shared recipe's title or instructions,  | 0/16 | 0/16 |
| 8 | A (needs 6) Logging back in as the first user and un-sharing the recipe from the second user, then log | 0/16 | 1/16 |
| 9 | Logging in as the first user with the wrong password is refused; logging in with the right | 11/16 | 15/16 |

Skills opened (apps that opened each skill):

| Skill | final-base | final-best |
|---|---|---|
| jac-graph | 2/16 | 0/16 |
| jac-webapp | 0/16 | 4/16 |
| jac-webapp-auth-pages | 5/16 | 5/16 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| final-base | 1 | 6/9 | True | False | - | $2.65 |
| final-base | 10 | 0/9 | True | False | - | $1.27 |
| final-base | 11 | 6/9 | True | False | - | $2.06 |
| final-base | 12 | 0/9 | True | False | - | $1.46 |
| final-base | 13 | 6/9 | True | False | - | $2.23 |
| final-base | 14 | 6/9 | True | False | jac-webapp-auth-pages | $2.69 |
| final-base | 15 | 6/9 | True | False | jac-graph, jac-webapp-auth-pages | $1.76 |
| final-base | 16 | 2/9 | True | False | - | $2.28 |
| final-base | 2 | 1/9 | True | False | - | $1.86 |
| final-base | 3 | 6/9 | True | False | - | $2.44 |
| final-base | 4 | 6/9 | True | False | jac-webapp-auth-pages | $2.79 |
| final-base | 5 | 5/9 | True | False | - | $1.99 |
| final-base | 6 | 5/9 | True | False | - | $2.40 |
| final-base | 7 | 6/9 | True | False | - | $2.21 |
| final-base | 8 | 6/9 | True | False | jac-webapp-auth-pages | $2.86 |
| final-base | 9 | 6/9 | True | False | jac-graph, jac-webapp-auth-pages | $2.57 |
| final-best | 1 | 6/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.10 |
| final-best | 10 | 6/9 | True | False | - | $2.20 |
| final-best | 11 | 6/9 | True | False | jac-webapp, jac-webapp-auth-pages | $3.45 |
| final-best | 12 | 6/9 | True | False | - | $2.34 |
| final-best | 13 | 6/9 | True | False | jac-webapp-auth-pages | $2.09 |
| final-best | 14 | 6/9 | True | False | - | $2.82 |
| final-best | 15 | 6/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.80 |
| final-best | 16 | 6/9 | True | False | - | $3.04 |
| final-best | 2 | 6/9 | True | False | - | $4.41 |
| final-best | 3 | 6/9 | True | False | - | $2.62 |
| final-best | 4 | 2/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.45 |
| final-best | 5 | 6/9 | True | False | - | $2.51 |
| final-best | 6 | 7/9 | True | False | - | $3.00 |
| final-best | 7 | 4/9 | True | False | - | $1.47 |
| final-best | 8 | 8/9 | True | False | - | $2.01 |
| final-best | 9 | 6/9 | True | False | - | $3.45 |

Total spend (students and judges): $78.29.
