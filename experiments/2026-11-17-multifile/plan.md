# Plan: 2026-11-17-multifile

## Questions

1. Where do Sonnet students go wrong when a Jac program must span several files and folders?
2. Does a short skill written from those stumbles cut effort (turns) against no skill and against
   today's skills (essentials + core-cheatsheet + impl-files, 3,958 words)?
3. At which level (L1, L2, L3) does a skill stop helping?
4. Round-1 question (V2 vs V1): does one complete example project tree with its import lines help,
   on top of the rules?

## Levels

From `areas/multifile/AREA.md`: L1 under 80 lines in 1 to 2 files; L2 80 to 200 lines in 3 to 5
files; L3 200 to 400 lines in 6 or more files.

## Selection rule (fixed before any version runs)

Among versions where every tuning run passes, lowest mean turns per run on the tuning tasks wins.
If two are within 10% of each other, the one with fewer words wins. If no version passes every run,
the one with the most passing runs wins, ties broken by mean turns.

## Task counts

- Explore: 10 jobs (3 L1, 4 L2, 3 L3), `none 1` + `today-multifile 1`.
- Tuning: 3 tasks, one per level. Held-out: 3 tasks, one per level (written by a separate agent).
  Three, not four, to keep L3 runs (the expensive ones) inside the budget.

## Run budget ($60 student spend)

Per-run costs from 2026-11-16 (`lab/spend.sh`): explore $0.57, tune $0.63, versions $0.16 to $0.21,
final $0.43. Multi-file L3 tasks are larger, so estimates are padded about 1.5x.

| Batch | Runs | Estimate |
|---|---|---|
| explore: 10 jobs x 2 arms x 1 | 20 | $12 to $16 |
| baseline: 3 tasks x 2 arms x 2 | 12 | $6 to $10 |
| round 1 (v1, v2): 3 x 2 x 2 | 12 | $3 to $5 |
| round 2 (v3, v4): 3 x 2 x 2 | 12 | $3 to $5 |
| final: 3 held-out x 3 arms x 2 | 18 | $9 to $14 |
| total | 74 | $33 to $50 |

If spend runs ahead of this, round 2 is dropped first (the final batch is never cut).
