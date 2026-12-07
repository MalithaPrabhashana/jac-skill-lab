# Package test 2026-12-06-sweep-0392

Task: `areas/forge-walkers/tuning/forge-walkers-practice`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| forge-walkers-practice | `new-all-v3-preload` | 3 | 63% (sd 19%) | 0 of 3 | 3 of 3 | $2.73 |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):


Area items [5, 6, 7, 8] (what a skill for this area is judged on; the other items are a guard):

- forge-walkers-practice: area items 50%, other items 73%

Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | forge-walkers-practice |
|---|---|---|
| 1 | Opening the trip planner without being logged in does not show any places or roads; I am a | 3/3 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 3/3 |
| 3 | I can add three places (call them A, B and C), and all three appear in my list of places. | 3/3 |
| 4 | I can add a road from A to B with a distance, and a road from B to C with a distance, and  | 1/3 |
| 5 | A I can ask for the shortest route from A to C, and it shows the route going through B, list | 2/3 |
| 6 | A I can add a direct road from A to C whose distance is longer than going through B, and ask | 0/3 |
| 7 | A I can remove the road between A and B, and asking for the shortest route from A to C again | 1/3 |
| 8 | A I can ask for the shortest route between two places that have no road connecting them, dir | 3/3 |
| 9 | (needs 3 4) I can log out and sign up as a second, different user; none of the first user's places or  | 1/3 |

Skills opened (apps that opened each skill):

| Skill | forge-walkers-practice |
|---|---|
| jac-webapp | 2/3 |
| jac-webapp-auth-pages | 2/3 |

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|
| forge-walkers-practice | 1 | 5/9 | True | False | - | $1.96 |
| forge-walkers-practice | 2 | 4/9 | True | False | jac-webapp, jac-webapp-auth-pages | $3.43 |
| forge-walkers-practice | 3 | 8/9 | True | False | jac-webapp, jac-webapp-auth-pages | $2.81 |

Total spend (students and judges): $8.20.
