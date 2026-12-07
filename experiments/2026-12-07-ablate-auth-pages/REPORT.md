# Package test 2026-12-07-ablate-auth-pages

Task: `areas/forge-persistence/tuning/forge-persistence-practice`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| full | `new-all-v3-preload` | 8 | 98% (sd 7%) | 7 of 8 | 8 of 8 | $1.33 |
| minus | `ablate-minus-auth-pages` | 8 | 56% (sd 44%) | 2 of 8 | 7 of 8 | $1.60 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- minus vs full: -41 points, p = 0.033; rule (lab/decide.py): reject, minus is not better than full (-41 points)

Area items [5, 6, 7, 8, 10] (what a skill for this area is judged on; the other items are a guard):

- full: area items 95%, other items 100%
- minus: area items 50%, other items 63%
- rule on area items, minus vs full: reject, minus breaks other things: the items outside the area fall by 38 points

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | full | minus |
|---|---|---|---|
| 1 | Opening the notes area without being logged in does not show any notes; I am asked to log  | 8/8 | 5/8 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 8/8 | 5/8 |
| 3 | I can add a note with a title and some text, and it appears in my list of notes. | 8/8 | 5/8 |
| 4 | I can add a second note, so I have two notes (call them A and B), and both are listed. | 8/8 | 5/8 |
| 5 | A After refreshing the browser page, both notes A and B are still shown in my list. | 8/8 | 2/8 |
| 6 | A I can open note A, change its text, and save it; after refreshing the page, the updated te | 8/8 | 5/8 |
| 7 | A I can mark note B as a favorite; after refreshing the page, note B is still shown as a fav | 7/8 | 4/8 |
| 8 | A I can delete note A; after refreshing the page, note A no longer appears anywhere. | 8/8 | 5/8 |
| 9 | I can log out and sign up as a second, different user; my notes area is reachable and none | 8/8 | 5/8 |
| 10 | A After logging out, logging in again as the first user with a wrong password is refused; wi | 7/8 | 4/8 |

Skills opened (apps that opened each skill):

| Skill | full | minus |
|---|---|---|
| jac-graph | 0/8 | 2/8 |
| jac-webapp | 0/8 | 4/8 |
| jac-webapp-auth-pages | 4/8 | 7/8 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| full | 1 | 10/10 | True | False | jac-webapp-auth-pages | $1.26 |
| full | 2 | 8/10 | True | False | jac-webapp-auth-pages | $2.23 |
| full | 3 | 10/10 | True | False | - | $1.45 |
| full | 4 | 10/10 | True | False | - | $1.03 |
| full | 5 | 10/10 | True | False | - | $0.97 |
| full | 6 | 10/10 | True | False | jac-webapp-auth-pages | $1.46 |
| full | 7 | 10/10 | True | False | jac-webapp-auth-pages | $1.42 |
| full | 8 | 10/10 | True | False | - | $0.81 |
| minus | 1 | 0/10 | True | False | jac-webapp-auth-pages | $1.00 |
| minus | 2 | 9/10 | True | False | jac-webapp, jac-webapp-auth-pages | $1.79 |
| minus | 3 | 0/10 | True | False | jac-graph, jac-webapp, jac-webapp-auth-pages | $1.61 |
| minus | 4 | 7/10 | True | False | jac-webapp, jac-webapp-auth-pages | $1.93 |
| minus | 5 | 10/10 | True | False | jac-webapp-auth-pages | $1.04 |
| minus | 6 | 9/10 | True | False | jac-webapp | $2.06 |
| minus | 7 | 10/10 | True | False | jac-webapp-auth-pages | $2.25 |
| minus | 8 | 0/0 | False | False | jac-graph, jac-webapp-auth-pages | $1.14 |

Total spend (students and judges): $23.47.
