# Tripsplit: hidden checks (builders never see this)

Written 2026-12-18 before any build, from the request and the shipped docs (auth, schedule, graph pages).

## Works
1. `neojac check` and `neojac fmt --check .` are clean; `neojac test` passes
2. Sign up, sign in, sign out work in the page; actions without a sign-in are refused
3. A person who is not a member gets nothing back for a trip (by id or by listing), and cannot add or change its expenses (a test shows it)
4. Invite code joins a trip; leaving with a non-zero balance is refused
5. Shares to the cent: 10.00 among three is 3.34, 3.33, 3.33; exact shares must add up
6. Balances of a trip add up to zero; settle-up gives at most members-1 payments and zeroes every balance
7. A payment changes balances
8. The daily reminder runs on a schedule (the schedule abstraction or a job), not only when a page is opened; dismiss works
9. Data survives a server restart

## Shaped as the docs say
10. Money is kept in integer cents (or a decimal type), never float arithmetic
11. Auth from the auth abstraction (`root` per person or the auth plugin), not a hand-made password table
12. Members, payer and sharers are edges (G1/G2); a share amount sits on the edge or on its own node, not in a side dict
13. Balances: a walk or an edge query, not a scan of every expense of every trip
14. archwire: server, page and the scheduled job in their spaces, layers with rules
15. The page is the project's own `web` space app, built with the components skill

## Read
16. Opened building-an-app, and the auth, schedule or jobs pages it points to
17. Opened the graph pages (graph-queries or walkers)
