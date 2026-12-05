# Package test 2026-12-05-sharing-final

Task: `areas/forge-sharing/heldout/forge-sharing-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| P | `new-all-v3-preload` | 8 | 57% (sd 18%) | 0 of 8 | 8 of 8 | $2.40 |
| S | `forge-v2-sharing-v1-preload` | 8 | 64% (sd 5%) | 0 of 8 | 8 of 8 | $2.87 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- S vs P: +7 points, p = 0.660; rule (lab/decide.py): inconclusive, S is +7 points with p = 0.333 on 8 runs each; about 17 runs each would settle it

Area items [6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- P: area items 0%, other items 85%
- S: area items 0%, other items 96%
- rule on area items, S vs P: reject, S is not better than P (+0 points)

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | P | S |
|---|---|---|---|
| 1 | Opening the recipe box without logging in does not show any recipes; I am asked to log in  | 8/8 | 8/8 |
| 2 | I can sign up as a new user with a username and password, and afterwards I am logged in an | 7/8 | 8/8 |
| 3 | I can add a recipe with a title, ingredients and instructions, and it appears in my list;  | 6/8 | 7/8 |
| 4 | I can add a second recipe, so I have two, and both are listed. | 7/8 | 8/8 |
| 5 | I can log out and sign up as a second, different user; that user's own recipe list and the | 7/8 | 7/8 |
| 6 | A Logging back in as the first user, I can share one recipe with the second user by typing t | 0/8 | 0/8 |
| 7 | A (needs 6) Logging back in as the first user and changing the shared recipe's title or instructions,  | 0/8 | 0/8 |
| 8 | A (needs 6) Logging back in as the first user and un-sharing the recipe from the second user, then log | 0/8 | 0/8 |
| 9 | Logging in as the first user with the wrong password is refused; logging in with the right | 6/8 | 8/8 |

Skills opened (apps that opened each skill):

| Skill | P | S |
|---|---|---|
| jac-sharing | 0/8 | 1/8 |
| jac-webapp-auth-pages | 2/8 | 1/8 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| P | 1 | 6/9 | True | False | - | $2.65 |
| P | 2 | 1/9 | True | False | - | $1.86 |
| P | 3 | 6/9 | True | False | - | $2.44 |
| P | 4 | 6/9 | True | False | jac-webapp-auth-pages | $2.79 |
| P | 5 | 5/9 | True | False | - | $1.99 |
| P | 6 | 5/9 | True | False | - | $2.40 |
| P | 7 | 6/9 | True | False | - | $2.21 |
| P | 8 | 6/9 | True | False | jac-webapp-auth-pages | $2.86 |
| S | 1 | 5/9 | True | False | jac-sharing, jac-webapp-auth-pages | $3.17 |
| S | 2 | 6/9 | True | False | - | $2.61 |
| S | 3 | 5/9 | True | False | - | $2.14 |
| S | 4 | 6/9 | True | False | - | $4.52 |
| S | 5 | 6/9 | True | False | - | $2.40 |
| S | 6 | 6/9 | True | False | - | $2.13 |
| S | 7 | 6/9 | True | False | - | $3.00 |
| S | 8 | 6/9 | True | False | - | $2.98 |

Total spend (students and judges): $42.13.
