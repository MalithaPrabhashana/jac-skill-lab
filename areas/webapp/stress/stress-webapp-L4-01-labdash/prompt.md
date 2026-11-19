Build a dashboard web app in Jac for a lab that runs AI students on coding tasks: it reads the lab's
experiment folders and shows each experiment's result, its batches and runs, with bar charts, and
each area's skill versions.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed. A sample lab is in
`labdata/`; do not change it.

## The lab folder

Every server function reads the lab folder at call time: the path in the environment variable
`LAB_DIR`, or `labdata` in the current folder when `LAB_DIR` is unset.

- `experiments/<exp>/`: one folder per experiment (skip names starting with `_`).
  - `plans/<batch>.plan`: one batch per file. Lines starting with `#` are comments, blank lines are
    ignored, every other line is `<task> <arm> <n>` (separated by spaces) and plans runs
    `<task>__<arm>__r1` to `<task>__<arm>__r<n>`.
  - `results/<batch>/<run>/result.json`: a finished run, with keys `task`, `arm`, `run` (int),
    `pass` (bool), `tests_passed`, `tests_total`, `turns` (int) and `cost_usd` (float). A result
    may exist for a run its plan does not list; it still counts.
  - `logs/<batch>.stop`: if present, no new runs start. Its text, stripped, is either exactly
    `stop requested from the dashboard` (the batch is paused) or anything else (the batch was cut
    for good, and the text is the reason).
  - `REPORT.md`, else `README.md`: the experiment's write-up (there may be neither).
- `areas/<area>/skills/<version>/<skill>/SKILL.md`: one skill version.

## Server contract

Hidden tests write `import from lab { ArmStat, Batch, RunRow, ExpSummary, ExpDetail, SkillInfo,
list_experiments, get_experiment, list_areas, list_skills, stop_batch, resume_batch }` and call the
functions directly with `LAB_DIR` set to their own copy of a lab; they also call them over HTTP.
`lab.jac` is at the project root. Every function is a public endpoint (no login).

```
obj ArmStat    { has arm: str, level: str, runs: int, passes: int, turns: float, cost: float; }
obj Batch      { has name: str, about: str, status: str, reason: str, planned: int, done: int,
                     spend: float, arms: list[ArmStat]; }
obj RunRow     { has batch: str, name: str, task: str, arm: str, run: int, status: str,
                     turns: int, cost: float; }
obj ExpSummary { has name: str, summary: str, planned: int, done: int, spend: float,
                     final_arms: list[ArmStat]; }
obj ExpDetail  { has name: str, intro: str, writeup: str, spend: float, batches: list[Batch],
                     runs: list[RunRow], final_arms: list[ArmStat], final_levels: list[ArmStat]; }
obj SkillInfo  { has version: str, name: str, words: int, text: str, same_as: str; }
```

All objects need defaults for every field.

- Runs. A run with a result has status `pass` or `fail` (from `pass`), its `turns` and its cost
  (`cost_usd`). A planned run with no result has status `cut` if its batch was cut, else `queued`,
  with 0 turns and 0 cost. A run's `task`, `arm` and `run` come from its result, or from its name
  when it has none.
- Arm stats (`ArmStat`) cover runs with a result only: `runs`, `passes`, `turns` = mean turns
  rounded to 1 decimal, `cost` = mean cost rounded to 2 decimals. `level` is `L<d>` from the first
  `-L<d>-` in the task name, and is `""` in per-arm stats. Arms are ordered: `none` first, then arms
  starting with `today`, then arms starting with `new`, then the rest; alphabetical within each group.
- `Batch`: `about` = the plan's comment lines without the leading `#` and spaces, joined with one
  space (`""` when none). `planned` = runs in the plan plus results not in the plan. `done` = runs
  with a result. `spend` = their total cost rounded to 2 decimals. `status`: `done` when every
  planned run has a result, else `cut`, `paused`, `partial` (some done) or `not started`, in that
  order of precedence. `reason` = the stop file's stripped text when cut, else `""`. `arms` = arm
  stats of the batch.
- `list_experiments() -> list[ExpSummary]`: newest first (experiment names sorted descending).
  `planned` and `done` sum the batches, except that a cut batch counts only its done runs as
  planned. `spend` = total cost of all results, rounded to 2 decimals. `final_arms` = arm stats over
  every batch whose name starts with `final`, together. `summary` = the first paragraph of the
  intro (below) with all whitespace runs collapsed to one space.
- `get_experiment(name: str) -> ExpDetail | None`: `None` for an unknown experiment or a name that is
  not only letters, digits, `.`, `_` and `-`. `writeup` = the write-up's text (`""` when none).
  `intro` = the write-up's lines before the first line starting with `## `, without lines starting
  with `# `, stripped; if a later section's heading starts with `## Result`, add a blank line and
  that section (its heading line up to the line before the next `## ` heading), stripped. Batches
  are sorted by name; `runs` holds every run of every batch (done, queued and cut), sorted by batch
  then run name. `final_arms` as above; `final_levels` = the same runs grouped by level, then arm
  (runs whose task has no level are left out), sorted by level then arm order.
- `list_areas() -> list[str]`: area folder names, sorted.
- `list_skills(area: str) -> list[SkillInfo]`: every `SKILL.md`, sorted by version then skill name;
  `words` = number of whitespace-separated words; `same_as` = `<version>/<name>` of the first
  earlier entry in this order with exactly the same text, else `""`. Unknown area: `[]`.
- `stop_batch(exp: str, batch: str) -> bool`: writes `logs/<batch>.stop` containing
  `stop requested from the dashboard` (creating `logs/`) and returns `True`; returns `False` and
  writes nothing if the experiment has no such batch (no plan and no results folder).
- `resume_batch(exp: str, batch: str) -> bool`: removes the stop file and returns `True` only if the
  batch is paused; a cut batch's stop file is never removed (`False`).

## Pages

`main.jac` imports the server API and exports the client `def:pub app`; the client uses file-based
routing in `pages/`. Every page has a header with links `Experiments` (to `/`) and `Areas` (to
`/areas`). Money is shown as `$` and 2 decimals (`$13.00`).

- `/`: heading `Experiments`, and three totals with the texts `<n> experiments`, `<n> student runs`
  (all done runs) and `$<x> spent`. One card per experiment, newest first: a link whose text is the
  experiment name, to `/exp/<name>`; its summary; `<done> / <planned> runs done`; and when it has
  final arms, a bar chart of their turns.
- `/exp/<name>`: the name as a heading and a `Result` section with the intro text, then, when there
  are final arms, bar charts of turns per run and cost per run per arm, and one chart of turns per
  run for each level. Then each batch: name, status, `<done> / <planned> done`, its `about`, its
  reason when cut, a `Stop new runs` button when it is `partial` or `not started`, and an
  `Allow runs again` button when it is `paused`. The buttons call the server and the batch's status
  updates without a page reload. Then a table of runs (batch, task, arm, run, status, turns, cost);
  cut runs are hidden unless a checkbox labelled `Show cut runs` is checked. An unknown experiment
  shows `No such experiment`.
- `/areas`: a link per area, with the area name as its text, to `/areas/<area>`.
- `/areas/<area>`: each skill as `<version>/<name>` and `<words> words`, with `same text as <x>`
  when `same_as` is set, and a way to show its text.
- Bar charts: each bar is an element with class `bar` whose width is proportional to its value
  (the largest value in a chart is the full width), labelled with the arm name and the value as
  text next to it.

No top-level code may run when another file imports any of these modules.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
