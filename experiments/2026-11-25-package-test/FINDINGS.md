# What the package test found (2026-11-25)

The same skills loaded together scored best (75%). The new streaming skill, read on its own, made apps worse (35%): reject jac-streaming v2.

24 apps of one study-helper app, 8 per setup, Haiku 4.5 students, a Sonnet judge in a browser, $45.13. Full tables in REPORT.md.

| Setup | Checks passed | Spread (sd) | Cost per app |
|---|---|---|---|
| A, today's skills | 58% | 31% | $1.73 |
| B, A plus jac-streaming v2 | 35% | 20% | $1.52 |
| C, B's skills all preloaded | 75% | 15% | $2.39 |

## 1. jac-streaming v2 makes apps worse

B is the lowest (or tied lowest) on all 9 checks. B vs A is -24 points (p = 0.14 at n = 8);
B vs C is -40 points (p = 0.002). Every B student opened the skill and 6 of 8 copied its raw
`fetch` to a server function. That call sends no login token: B2 got 401 while logged in, and
others made the function `def:pub` to dodge it. v2 should be rejected.

## 2. The same skills work when the student has all of them at once

C has exactly B's skills, only preloaded. It is the best and the steadiest setup: login checks
30 of 32 (A 23, B 15), list and reopen 15 of 16 (A 10, B 6), and 6 of 8 C apps really stream (a
generator). So v2's text is not useless; it fails when read alone, without the login and web-app
skills in view. C vs A (+17 points, p = 0.29) is not yet significant at n = 8.

## 3. The hidden exam does not test streaming

None of the 8 A apps streams (no generator, no stream fetch), yet A passes the "answer shown,
saved, listed" checks: the judge saw the whole answer appear at once and passed it. The one
check that needs real streaming (Stop keeps partial words) passed 2 times in 24 apps. One C app
answered with a fixed "This is a test answer for: ..." string and passed too. The test writer's
checklist must include checks only the real feature can pass (text arrives in pieces; the
answer is about the question).

## 4. Three apps per setup is far too few

Single A apps scored 0, 2, 5, 5, 6, 7, 8 and 9 out of 9. The POC's 41% vs 41% (3 apps each) was
inside that noise.

## What this means for the forge

- Judge a new skill inside the package, never alone; report every check and flag regressions.
- Make the test writer add checks that only the real feature passes, and gate on them.
- Use 8 or more apps per setup.
- Bundling (C) is the strongest lever seen so far, at about 40% more cost per app. A task skill
  that opens the right area skills together may get most of that gain for less.

## Not checked

- Why some B and C apps called a protected function with a raw fetch and no token and still
  worked (B3, C3, C6); a session cookie may cover some calls.
- jac-streaming v3 (areas/forge-streaming/skills/v3, arm forge-poc-streaming-v3) adds the token
  to the fetch, verified on jac 0.39.2 with a small protected stream. It has not been run.
