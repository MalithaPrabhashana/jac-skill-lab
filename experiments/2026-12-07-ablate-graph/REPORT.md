# Package test 2026-12-07-ablate-graph

Task: `areas/forge-walkers/tuning/forge-walkers-practice`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| full | `new-all-v3-preload` | 7 | 46% (sd 35%) | 0 of 7 | 7 of 7 | $2.13 |
| minus | `ablate-minus-graph` | 6 | 74% (sd 15%) | 1 of 6 | 6 of 6 | $2.68 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):

- minus vs full: +28 points, p = 0.136; rule (lab/decide.py): inconclusive, only 6 runs each; the rule needs 8

Area items [5, 6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- full: area items 29%, other items 60%
- minus: area items 58%, other items 87%
- rule on area items, minus vs full: inconclusive, only 6 runs each; the rule needs 8

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | full | minus |
|---|---|---|---|
| 1 | Opening the trip planner without being logged in does not show any places or roads; I am a | 5/7 | 6/6 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 5/7 | 6/6 |
| 3 | I can add three places (call them A, B and C), and all three appear in my list of places. | 5/7 | 6/6 |
| 4 | I can add a road from A to B with a distance, and a road from B to C with a distance, and  | 3/7 | 4/6 |
| 5 | A I can ask for the shortest route from A to C, and it shows the route going through B, list | 2/7 | 4/6 |
| 6 | A I can add a direct road from A to C whose distance is longer than going through B, and ask | 2/7 | 4/6 |
| 7 | A I can remove the road between A and B, and asking for the shortest route from A to C again | 0/7 | 1/6 |
| 8 | A I can ask for the shortest route between two places that have no road connecting them, dir | 4/7 | 5/6 |
| 9 | (needs 3 4) I can log out and sign up as a second, different user; none of the first user's places or  | 3/7 | 4/6 |

Skills opened (apps that opened each skill):

| Skill | full | minus |
|---|---|---|
| jac-webapp | 2/7 | 1/6 |
| jac-webapp-auth-pages | 2/7 | 1/6 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| full | 1 | 0/9 | True | False | - | $1.48 |
| full | 2 | 0/9 | True | False | - | $1.60 |
| full | 3 | 3/9 | True | False | - | $3.23 |
| full | 4 | 8/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.19 |
| full | 5 | 4/9 | True | False | - | $1.93 |
| full | 6 | 6/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.60 |
| full | 7 | 8/9 | True | False | - | $1.88 |
| minus | 1 | 5/9 | True | False | - | $2.20 |
| minus | 2 | 9/9 | True | False | - | $1.45 |
| minus | 3 | 6/9 | True | False | - | $2.83 |
| minus | 4 | 8/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.33 |
| minus | 5 | 6/9 | True | False | - | $2.81 |
| minus | 6 | 6/9 | True | False | - | $4.47 |

Total spend (students and judges): $31.00.
