# 2026-11-16: graph + byLLM

First overnight run. jac 0.39.2 release binary, Sonnet students, Opus overseer, MockLLM for byLLM.
174 valid student runs (~$72), plus 4 discarded runs kept in `results/_discarded/`.

| File | What |
|---|---|
| [REPORT.md](REPORT.md) | the write-up; start here |
| [explainer.html](explainer.html) | the same story as a page with diagrams |
| [plan.md](plan.md) | the plan written before the run |
| [notebook.md](notebook.md) | log of every phase and decision, including mistakes and corrections |
| [skill-evolution.md](skill-evolution.md) | skill versions with their scores |
| `plans/*.plan` | exactly what each batch ran (rerun with `lab/run_plan.sh 2026-11-16-graph-byllm <batch>`) |
| `tables/` | tables generated during the run |
| `evolution/*.diff` | diffs between skill versions |
| `results/<batch>/<run>/` | result.json, transcript.jsonl.gz, final/ (the student's code) |

## Batches

| Batch | Phase | Runs |
|---|---|---|
| explore | 1, open jobs, no grader | 32 |
| tune | 2, baseline on tuning tasks | 24 |
| v12 | 3, skill versions 1 and 2 | 24 |
| v34 | 4, skill versions 3 and 4 | 24 |
| final | 5, held-out tasks | 70 |

## Changes made after the run

- 9 tutor runs regraded after a grader fix (apostrophe escaped inside `str(dict)`); the old grade is in
  each result.json as `grade_original`.
- Mixed no-skill turns corrected from 14.0 to 54+: two runs timed out and had been counted as 0 turns.
- Sample projects that no-skill students unpacked with `jac create --awesome` were removed from `final/`
  folders to keep the repo small; a `.REMOVED.txt` marks each.

## Old paths

The notebook and plan were written before the move to this repo. Their paths map like this:

| In the notebook | Here |
|---|---|
| `tasks/<task>` | `areas/<area>/{explore,tuning,heldout}/<task>` |
| `arms/<arm>/skills/` | `arms/<arm>.arm` (lists skill folders) |
| `candidates/<area>/<v>/` | `areas/<area>/skills/<v>/` |
| `candidates/merged/v3/jac` | `areas/mixed/skills/v3-merged/jac` |
| `skills-0392/` | `baselines/jac-0.39.2/skills/` |
| `scripts/` | `lab/` (tune_table.py + rank.py are now `tables.py`) |
| `planning/` | this folder |
| `results/<batch>/` | `results/<batch>/` here; invalid and contaminated runs are in `results/_discarded/` |
| `/tmp/skills-eval-runs` | `/tmp/jac-skill-lab/runs` |
