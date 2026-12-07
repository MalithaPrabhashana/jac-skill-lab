# Package test 2026-12-07-mixed-app

Task: `areas/forge-mixed-app/heldout/mixed-byllm-exam`. Each run is one student building the app from the user's request, then a judge using it in a browser.

| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |
|---|---|---|---|---|---|---|
| A | `new-all-v3-preload` | 0 | - | - | - | - |
| B | `forge-2026-12-06-forge-e8-byllm-v3` | 0 | - | - | - | - |

Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):


Area items [5, 6, 7, 8] (what a skill for this area is judged on; the other items are a guard):


Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):

| # | Check | A | B |
|---|---|---|---|
| 1 | Opening the inbox without being logged in does not show any messages; I am asked to log in | 0/0 | 0/0 |
| 2 | I can sign up with a new username and password, and afterward I am logged in and can reach | 0/0 | 0/0 |
| 3 | I can paste in a customer message and add it to my inbox, and it appears in my list with a | 0/0 | 0/0 |
| 4 | I can paste in a second, different customer message, so I have two messages (call them A a | 0/0 | 0/0 |
| 5 | A I can paste in a message about a billing problem and, separately, a message about a shippi | 0/0 | 0/0 |
| 6 | A I can paste in a message that buries one specific, unusual detail in the middle of several | 0/0 | 0/0 |
| 7 | A I can paste in a message describing being treated badly without using any obviously negati | 0/0 | 0/0 |
| 8 | A I can paste in a plain, factual message with no opinion in it (for example, a shipping con | 0/0 | 0/0 |
| 9 | I can open a saved message and see its full original text together with its title, key poi | 0/0 | 0/0 |
| 10 | After refreshing the browser page, every message I've added is still listed with its corre | 0/0 | 0/0 |
| 11 | I can share message A with a teammate by typing their username, and I see a confirmation t | 0/0 | 0/0 |
| 12 | I can log out and log in as that teammate, and message A appears under "Shared with me" wi | 0/0 | 0/0 |
| 13 | (needs 12) As the teammate, message B - which was never shared with me - does not appear in "Shared w | 0/0 | 0/0 |
| 14 | I can log out and log back in as the first user with the correct password, and messages A  | 0/0 | 0/0 |
| 15 | Logging in as the first user with the wrong password is refused. | 0/0 | 0/0 |
| 16 | (needs 12) I can log out and sign up as a third, unrelated user; my own inbox is empty, and message A | 0/0 | 0/0 |

Skills opened (apps that opened each skill):

| Skill | A | B |
|---|---|---|

Per run:

| Setup | Run | Checks | Served | Timed out | Opened | Cost |
|---|---|---|---|---|---|---|

Total spend (students and judges): $0.00.
