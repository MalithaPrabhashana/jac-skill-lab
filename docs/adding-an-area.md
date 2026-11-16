# Adding an area

Example: `plugins`. Budget: about 100 student runs (~$40) and one night.

## 1. Scaffold

```bash
lab/new_area.sh plugins
```

This creates `areas/plugins/` with explore/, tuning/, heldout/, skills/, a findings.md, and a template
task in each of explore/ and tuning/.

## 2. Explore jobs (10 to 15)

Copy `areas/plugins/explore/_template` once per job and name it `explore-<letter>-<topic>`.
Each prompt asks for a small, real program in plain words and must not mention skills.
Cover the area broadly: the point is to let students wander and show their mistakes.
Delete `_template` when done.

## 3. Tuning tasks (3) and held-out tasks (3)

Copy `areas/plugins/tuning/_template` and fill in:

- `prompt.md`: an exact contract (names, signatures, behaviour the tests check).
- `grader/grader_tests.jac`: one test per behaviour, including cases the prompt does not spell out.
  Never assert on internals the prompt does not fix (retry counts, message formatting).
- `reference/main.jac`: a correct solution.
- `wrong/<mistake>/main.jac`: 2 or 3 mistakes a real agent could make.

Then:

```bash
lab/validate_task.sh areas/plugins/tuning/*      # only ok lines
```

Have a different agent (or person) write the held-out tasks in `areas/plugins/heldout/`, validate them
the same way, and do not open them yourself until the final check.

## 4. Grading that `jac test` cannot do

`lab/grade.sh` runs check, run and `jac test`. Areas that need a running server or a browser
(serving, client UI) need an extra grading step. Add it to `grade.sh` behind a file in the task
(for example `grader/http_check.sh`), so other areas are unaffected.

## 5. Arms

```bash
printf '%s\n' baselines/jac-0.39.2/skills/jac-essentials baselines/jac-0.39.2/skills/<plugin skill> > arms/today-plugins.arm
```

Each skill version gets an arm when you write it: `arms/v1-plugins.arm` → `areas/plugins/skills/v1/jac-plugins`.

## 6. Experiment

```bash
mkdir -p experiments/<date>-plugins/plans
```

Write `plan.md` (questions, the selection rule, the run budget), then one plan file per batch, following
`experiments/2026-11-16-graph-byllm/plans/`. Run them in order:

```bash
lab/canary.sh none today-plugins
lab/run_plan.sh <date>-plugins explore
lab/tables.py experiments/<date>-plugins/results/explore --codes
```

Read the transcripts, fill `areas/plugins/findings.md`, write v1, run the baseline and version plans,
pick the winner by the rule in plan.md, then run the held-out plan. Log every decision in `notebook.md`
as you go, and write `REPORT.md` at the end.
