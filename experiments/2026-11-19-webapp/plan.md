# Plan: 2026-11-19-webapp

## Questions

1. Where do Sonnet students go wrong building a full-stack Jac web app on 0.39.2 (server API,
   graph persistence, per-user auth, components, forms, routing, client-server calls)?
2. Does a short skill written from those stumbles cut effort (turns) and failures against no skill
   and against today's 8 skills (11,272 words)?
3. At which level (L1, L2, L3) does it stop helping?
4. Should the skill be one file or split by part (server / client)? Decided from explore findings.
5. Round-1 question (V2 vs V1): does one complete example app help on top of the rules?

## Levels

From `areas/webapp/AREA.md`: L1 under 80 lines in 1 to 2 `.jac` files; L2 80 to 200 lines in 3 to 5;
L3 200 to 400 lines in 6 or more.

## Selection rule (fixed before any version runs)

Among versions where every tuning run passes, lowest mean turns per run on the tuning tasks wins.
If another passing version is within 10% of that lowest value, the one with fewer words wins. If no
version passes every run, the one with the most passing runs wins, ties broken by mean turns.

## Task counts

- Explore: 7 jobs (3 L1, 2 L2, 2 L3), `none 1` + `today-webapp 1` = 14 runs. Below the playbook's
  10 to 12 jobs because web-app runs cost about twice a server-only run and $60 must cover a 30-run final.
- Tuning: 3 tasks, one per level. Held-out: 3, one per level (separate agent).

## Run budget ($60)

Per-run estimates: 2026-11-17 multifile runs were $0.44 to $0.85; container-check held-out runs
$0.67. Web-app runs taken as about 2x: none ~$1.6, skilled ~$0.9 to $1.1.

| Batch | Runs | Estimate |
|---|---|---|
| explore: 7 jobs x 2 arms x 1 | 14 | $14 to $18 |
| baseline: 3 tasks x today 2 (+ none 2 if affordable) | 6 to 12 | $6 to $13 |
| round 1 (v1, v2): 3 x 2 x 2 | 12 | $9 to $12 |
| round 2 (v3, v4): 3 x 2 x 2 | 12 | only if the reserve below allows |
| final: 3 held-out x (none 2, today 4, new 4) | 30 | $25 to $30 |

Reserve rule: before every batch, spent + this batch + final estimate (30 x observed mean cost per
skilled run x 1.2) must be at most $60; otherwise shrink the batch (drop the none arm, then round 2).
The final batch is never cut.
