# 2026-11-19 container check

Question: how much did the host sandbox (only `jac` allowed, so `mkdir`/`rm` denied) cost the
multifile students on 2026-11-17? Same held-out tasks, arms and jac 0.39.2, with students in the
container sandbox (`SANDBOX=container`, lab/container/). 18 runs, 2 per cell, $12.53.

## Result

Held-out turns per task, every run passed every hidden test:

| Arm | Host sandbox, 2026-11-17 (4 runs/cell; none 2) | Container, this experiment (2 runs/cell) |
|---|---|---|
| none | 44.3 | 49.8 |
| today-multifile (3,958 words) | 41.6 | 30.7 |
| new-multifile (602 words) | 22.6 | 24.3 |
| today / new | 1.8x | 1.26x |

Per level, container (`lab/tables.py results/final`):

| Level | new | none | today |
|---|---|---|---|
| L1 | 9.5 | 42.5 | 13.5 |
| L2 | 37.0 | 48.0 | 39.5 |
| L3 | 26.5 | 59.0 | 39.0 |

Each run's turns: L1 new 10, 9 / today 12, 15; L2 new 30, 44 / today 31, 48; L3 new 25, 28 / today 35, 43.

## What it means

The host sandbox hurt today's skills more than the new skill. Shell calls the host sandbox denied
(`lab/filecmds.py` over the transcripts):

| Arm | Denied calls per run, host (2026-11-17) | Denied, container |
|---|---|---|
| none | 6.2 | 0 |
| today-multifile | 5.2 | 0 |
| new-multifile | 1.8 | 0 |

So the 1.8x headline of 2026-11-17 is partly a sandbox effect. In a realistic sandbox the new
skill still wins (fewer turns in every cell, cost $0.42 vs $0.61 a run, 1/6 the words), but by
about 1.3x, and at L2 the two are within noise. 2 runs per cell: treat the size of the gap as rough.

## Notes

- Three today-multifile runs (L2 r1, r2; L3 r1) were killed when the operator edited
  lab/run_one.sh in place mid-batch (bash reads scripts as it runs them). They were rerun in the
  same batch (`logs/final-rerun.log`). Since then lab scripts are only replaced by an atomic rename.
- A no-skill student ran `jac create`, which writes an AGENTS.md pointing at `jac guide`; that is
  jac's own behaviour and is the same in both sandboxes.
