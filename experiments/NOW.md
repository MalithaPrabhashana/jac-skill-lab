## Now and tonight

<!-- live -->
### Running now

[2026-12-06-forge-e8](#/exp/2026-12-06-forge-e8)

test: finished, $61.66 spent. Updated 23:45.

| Setup | What it is | Runs done | Area checks | Apps fully working | Judge gave no result |
|---|---|---|---|---|---|
| final-base | `new-all-v3-preload` | 8 of 8 | 6% | 0 of 8 | 1 |
| final-best | `forge-2026-12-06-forge-e8-byllm-v3` | 8 of 8 | 88% | 7 of 8 | 0 |

Pre-registered questions (area checks after depends, lab/decide.py):

- **Q** (final-best vs final-base): accept. final-best beats final-base by +81 points, p = 0.001
<!-- /live -->

### Tonight's plan (started 2026-12-06 23:00, budget $150)

The question: can we trust the engine, and does the package hold up beyond byllm? Full reasoning in
[DECISIONS.md](#/exp/2026-12-04-method-day), section "Night of 2026-12-06".

| # | Work | Status |
|---|---|---|
| 1 | H1 trust checks on E8's exam: replication, placebo skill, planted mistake (4 setups, interleaved) | running |
| 2 | Each skill's own value: package minus `jac-byllm` / `jac-graph` / `jac-webapp-auth-pages` | queued: starts by itself when 1 ends (pre-registered as H2, about 4 hours, $75 cap) |
| 3 | One bigger mixed app (login + AI + saving + sharing): do small-test gains carry over? | queued after 2 (pre-registered as H3): write the test through the gate, then 8 runs a side, about $75 |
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
| 4. Prove it helps on a hidden exam | done for byllm (+81) and js-interop (+24); being re-checked tonight (H1) |
| 5. Prove the whole package gets better, no area drops | not started (tonight: per-skill value is the first step) |
| 6. Cover each whole area, not 4 abilities | not started |
| 7. Keep it proven every release | baseline saved ([sweep on 0.39.2](#/exp/2026-12-06-sweep-0392)); first real release check pending |

To trust the method it must generalize: many areas (web and non-web), existing and new skills,
bigger apps, more than one student model, and a run time the Jaseci team can accept. Tonight is
the first step: checking that the measuring tool itself is honest.
