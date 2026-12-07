## Now and tonight

<!-- live -->
### Running now

[2026-12-07-mixed-app](#/exp/2026-12-07-mixed-app)

H3 bigger mixed app (extended to 15 a side): finished, $64.34 spent. Updated 11:40.

| Setup | What it is | Runs done | Area checks | Apps fully working | Judge gave no result |
|---|---|---|---|---|---|
| A | `new-all-v3-preload` | 15 of 15 | 22% | 0 of 15 | 0 |
| B | `forge-2026-12-06-forge-e8-byllm-v3` | 15 of 15 | 77% | 0 of 15 | 0 |

Pre-registered questions (area checks after depends, lab/decide.py):

- **Q1 carries over** (B vs A): accept. B beats A by +55 points, p = 0.001
<!-- /live -->

### Morning summary (2026-12-07, 09:50)

**The measuring is trustworthy; the package is uneven; one skill should be replaced.**

| Question | Answer |
|---|---|
| Does the engine's "accept" replicate? | Yes: E8's skill again +75 points on fresh runs (H1) |
| Can it be fooled by useless text? | No: a same-name placebo skill was not accepted (H1) |
| Can it see a skill that teaches a mistake? | Yes: correct beats planted mistake by +66 (H1) |
| Is every package skill pulling its weight? | No: auth pages +45; byllm v5 is worse than no skill; graph unclear (H2) |
| Does a small-test gain carry to a bigger app? | Yes: +55 in a 400-line app (H3); but no app fully works because sharing never works |

New in the engine tonight, each with offline tests that fail on the old code: improve an existing
skill and output a patch (D17), reuse tests to cut about 3 to 4.5 hours a run (D18), require the
area's Jac feature so workarounds do not count (D19), a one-test writer, and a design for judging
non-web Jac. For you to decide: replace the package's `jac-byllm` v5 with E8's v3 (H1 and H2
both point that way). Spend tonight about $197 (H1 $47.55, H2 $77.19, H3 $71.96).

### Finished tonight

**H1 trust checks** ([2026-12-06-h1-controls](#/exp/2026-12-06-h1-controls)), 32 runs, $47.55:

| Setup | Area checks | Apps fully working |
|---|---|---|
| package | 25% | 1 of 8 |
| package + E8's byllm skill | 100% | 8 of 8 |
| package + placebo skill | 44% | 3 of 8 |
| package + planted mistake | 34% | 0 of 8 |

- Replication: E8's skill beats the package again, +75 points, p = 0.001.
- Placebo: not accepted (+19, p = 0.28). Useless text with the same name does not pass the rule.
- Planted mistake: the correct skill beats it by +66 points, p = 0.000. The engine can see a skill
  that teaches a mistake.

**H2a, package minus `jac-byllm`** ([2026-12-07-ablate-byllm](#/exp/2026-12-07-ablate-byllm)), 16 runs, $22.72:

| Setup | Area checks | Apps fully working | Apps using Jac's `by llm` |
|---|---|---|---|
| package | 6% | 0 of 8 | 5 of 8, all broken |
| package minus `jac-byllm` | 56% | 4 of 8 | 0 of 8 |

- The package's `jac-byllm` (v5) does worse than no skill: students use `by llm` but call it in a
  way that crashes. E8's v3 fixes exactly that (100% in H1). Strong case to replace v5 with v3.
- The apps without the skill that work skip Jac's AI feature (OpenAI SDK in Python, hand-written
  HTTP). The test cannot see that: a blind spot. Proposed fix D19: count area checks only in apps
  that use the area's Jac feature.

**H2b, package minus `jac-graph`** ([2026-12-07-ablate-graph](#/exp/2026-12-07-ablate-graph)), 13 runs, $31.00: inconclusive.
Package 29%, without the skill 58%, stopped at the cost cap with 7 and 6 runs (the rule needs 8).
Few apps use walkers either way (2 of 7, 1 of 6), and the test can be passed without them.

**H2c, package minus `jac-webapp-auth-pages`** ([2026-12-07-ablate-auth-pages](#/exp/2026-12-07-ablate-auth-pages)), 16 runs, $23.47: accept.
Package 95% (7 of 8 apps fully working), without the skill 50% (2 of 8): without it apps crash on
load or lose the login on refresh. This skill clearly earns its place.

**H2 in one line:** of three skills, one clearly helps (auth pages, +45), one hurts (byllm v5),
one is too noisy to call at this size (graph). The package is not equally good everywhere.

**H3, bigger mixed app** ([2026-12-07-mixed-app](#/exp/2026-12-07-mixed-app)), 30 runs, $64.34 + $7.62 test: accept.
AI checks 22% without E8's skill, 77% with it (+55, p = 0.001); other checks also rose (41% to
58%). No app fully works on either side: sharing ("the teammate sees the shared message") failed in
all 30 runs. In a bigger app the weakest area (sharing) caps everything.

### Tonight's plan (started 2026-12-06 23:00, budget $150)

The question: can we trust the engine, and does the package hold up beyond byllm? Full reasoning in
[DECISIONS.md](#/exp/2026-12-04-method-day), section "Night of 2026-12-06".

| # | Work | Status |
|---|---|---|
| 1 | H1 trust checks on E8's exam: replication, placebo skill, planted mistake (4 setups, interleaved) | done: all three answers as pre-registered (above) |
| 2 | Each skill's own value: package minus `jac-byllm` / `jac-graph` / `jac-webapp-auth-pages` | done: one skill helps, one hurts, one inconclusive (above) |
| 3 | One bigger mixed app (login + AI + saving + sharing): do small-test gains carry over? | done: the gain carries over (+55); sharing breaks every app (above) |
| 4 | Forge can start from an existing skill and output a change to it (no duplicate names) | done offline (D17: `--improve`, patch output, 13 of 13 offline tests); not yet used on a paid run |
| 5 | Where the 9 hours of a forge run go; reuse tests a run already has | done: half the time is writing tests (E7 57%, E8 47%); `--reuse-tests` (D18) would save 3 to 4.5 h a run; offline tested, not yet used on a paid run |
| 6 | Design for a judge of non-web Jac (CLI, plain programs) | design written: `docs/non-web-judge.md` (3 modes: web, cli, script); not built |
| 7 | Dashboard: this board, sweep page, close stale decisions | done: board, E8 card fixed (area checks, preloaded), 2 stale decisions closed, sweep page shows its table |

### Where the project stands

| Step | Status |
|---|---|
| 1. Find weak areas | done |
| 2. Write fair tests (fakes must fail) | done |
| 3. Improve a skill (tuner proves causes) | done |
| 4. Prove it helps on a hidden exam | done for byllm (+81, replicated tonight +75 with placebo and planted-mistake controls) and js-interop (+24) |
| 5. Prove the whole package gets better, no area drops | per-skill value measured for 3 skills (H2): byllm v5 hurts, auth pages helps, graph unclear |
| 6. Cover each whole area, not 4 abilities | not started |
| 7. Keep it proven every release | baseline saved ([sweep on 0.39.2](#/exp/2026-12-06-sweep-0392)); first real release check pending |

To trust the method it must generalize: many areas (web and non-web), existing and new skills,
bigger apps, more than one student model, and a run time the Jaseci team can accept. Tonight is
the first step: checking that the measuring tool itself is honest.
