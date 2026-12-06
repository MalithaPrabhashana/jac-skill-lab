## Now and tonight

<!-- live -->
### Running now

[2026-12-07-ablate-byllm](#/exp/2026-12-07-ablate-byllm)

H2 per-skill value: package minus byllm: 0 of 16 runs done, 2 running (full r1, minus r1), $0.00 spent. Updated 02:48.

| Setup | What it is | Runs done | Area checks | Apps fully working | Judge gave no result |
|---|---|---|---|---|---|
| full | `new-all-v3-preload` | 0 of 8 | - | 0 of 0 | 0 |
| minus | `ablate-minus-byllm` | 0 of 8 | - | 0 of 0 | 0 |

Pre-registered questions (area checks after depends, lab/decide.py):

- **Q skill carries its area** (full vs minus): waiting for runs
<!-- /live -->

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

### Tonight's plan (started 2026-12-06 23:00, budget $150)

The question: can we trust the engine, and does the package hold up beyond byllm? Full reasoning in
[DECISIONS.md](#/exp/2026-12-04-method-day), section "Night of 2026-12-06".

| # | Work | Status |
|---|---|---|
| 1 | H1 trust checks on E8's exam: replication, placebo skill, planted mistake (4 setups, interleaved) | done: all three answers as pre-registered (above) |
| 2 | Each skill's own value: package minus `jac-byllm` / `jac-graph` / `jac-webapp-auth-pages` | running (H2, 3 experiments in turn, about 4 hours, $75 cap) |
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
| 4. Prove it helps on a hidden exam | done for byllm (+81, replicated tonight +75 with placebo and planted-mistake controls) and js-interop (+24) |
| 5. Prove the whole package gets better, no area drops | not started (tonight: per-skill value is the first step) |
| 6. Cover each whole area, not 4 abilities | not started |
| 7. Keep it proven every release | baseline saved ([sweep on 0.39.2](#/exp/2026-12-06-sweep-0392)); first real release check pending |

To trust the method it must generalize: many areas (web and non-web), existing and new skills,
bigger apps, more than one student model, and a run time the Jaseci team can accept. Tonight is
the first step: checking that the measuring tool itself is honest.
