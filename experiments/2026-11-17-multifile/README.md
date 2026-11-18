# 2026-11-17: multifile

Overseer run (Opus), unattended, as a test of `playbook/OVERSEER.md`. jac 0.39.2 release binary, Sonnet
students. 74 overseer runs ($42.30) plus 12 operator runs ($6.85): 86 runs, $49.15 of $60.

| File | What |
|---|---|
| [REPORT.md](REPORT.md) | the overseer's write-up |
| [OPERATOR.md](OPERATOR.md) | the operator's check: playbook test result, 12 extra held-out runs, corrections to REPORT.md, sandbox effect; start here |
| [plan.md](plan.md) | questions, levels, selection rule and budget, written before the runs |
| [notebook.md](notebook.md) | every decision with its numbers, and the unfiled jac problems with repros |
| `plans/*.plan` | exactly what each batch ran (`lab/run_plan.sh 2026-11-17-multifile <batch>`) |
| `logs/` | batch logs from `lab/start_plan.sh` |
| `results/<batch>/<run>/` | result.json, transcript.jsonl.gz, final/ (the student's code) |

Area files: `areas/multifile/` (AREA.md, findings.md, explore/, tuning/, heldout/, skills/ with HISTORY.md).
Arms: `arms/today-multifile.arm`, `arms/v1-multifile.arm` to `arms/v4-multifile.arm`, `arms/new-multifile.arm`.

## Batches

| Batch | Phase | Runs | Spend |
|---|---|---|---|
| explore | 1, open jobs, no grader | 20 | $12.33 |
| baseline | 4, none + today on tuning tasks | 12 | $8.72 |
| v12 | 5, skill versions 1 and 2 | 12 | $3.77 |
| v34 | 6, skill versions 3 and 4 | 12 | $4.32 |
| final | 7, held-out tasks | 18 | $13.15 |
| final-extra | operator, 2 more runs per held-out task for today and new | 12 | $6.85 |
