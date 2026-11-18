# Overseer playbook

You are the overseer. You run one experiment that writes and measures a Jac skill for one area,
from an empty area folder to a tested skill and a report. Students are fresh Sonnet agents started
by the harness; you never write their code. Your job is the judgment: tasks, reading runs, rules,
picking the winner.

Read `docs/method.md` once before you start: it explains the harness, the task kinds and the traps
already found. This file is the procedure. Follow it in order, and write down every decision.

## Inputs

You are given an area (a part of Jac, in a sentence or two), a budget in dollars of student spend,
and an experiment name `<date>-<area>`. If any is missing, pick a sensible one and write it in the notebook.

## Ground rules

1. **State lives in files, not in your head.** Keep `experiments/<exp>/notebook.md`: one dated entry
   per decision, with the reason and the numbers it was based on. If you stop, the next overseer
   resumes from the notebook. Start every session by reading it.
2. **Never open `areas/<area>/heldout/`** until the final batch has finished. Held-out tasks are
   written by a separate agent (Phase 3). After the final batch you may read a held-out grader only to
   explain a failing run.
3. **Budget.** Pass `BUDGET_USD=<budget>` to every batch. `lab/run_one.sh` refuses runs past it.
   Check `lab/spend.sh <exp>` before starting each batch; if the batch would not fit, shrink it
   (fewer arms or tasks, never fewer than 2 runs per cell) and write down what you dropped.
4. **The student setup is fixed.** Do not edit `lab/student.sh`, `MODEL`, `AGENT_TIMEOUT` or
   `PARALLEL` during an experiment. If a harness bug forces a change, log it, move affected runs to
   `results/_discarded/<reason>/`, and rerun them.
5. **Every rule you put in a skill is verified on the pinned jac** before you use it, in the same
   sandbox the students use: write the snippet to a scratch folder under `/tmp/jac-skill-lab/scratch/`,
   then `lab/jacbox.sh <folder> jac check .` and `lab/jacbox.sh <folder> jac run main.jac`
   (`jacbox.sh` runs the command in the student image; with `SANDBOX=host`, use
   `bin/jac-<JAC_VERSION>-<platform>` directly). A rule that is wrong costs more than a missing rule.
6. **Write the selection rule before the version runs.** Default: lowest mean turns on tuning tasks
   among versions where every run passes; if another passing version is within 10% of that lowest value
   (`(its turns - lowest) / lowest <= 0.10`), the one with fewer words wins.
7. **Long batches run in the background.** Start with `BUDGET_USD=<b> lab/start_plan.sh <exp> <plan>`,
   then call `lab/wait_plan.sh <exp> <plan>` until it exits 0 (exit 3 means still running; call it
   again; its default wait is under 3 minutes, so the call is never moved to the background).
   Never put a whole batch in one foreground command.
8. **Stop and ask** (write `BLOCKED: <why>` at the end of the notebook and end your turn) when: a
   reference solution cannot be made to pass on the pinned jac; a quarter of a batch times out; the
   budget is gone before the final batch; or a result makes no sense after reading the runs.

9. **If the Write tool refuses a file** (some agent setups block report-like files), write it with a
   bash heredoc. The files this playbook asks for are required.

## Complexity levels

Every area is tested at three levels so the report can say where a skill stops helping. Define them
for the area in `areas/<area>/AREA.md`. Default meaning:

| Level | Size of a good solution | Example for a code area |
|---|---|---|
| L1 | under 80 lines, 1 to 2 files | one feature, one helper module |
| L2 | 80 to 200 lines, 3 to 5 files | a small app with a package folder |
| L3 | 200 to 400 lines, 6 or more files | several packages that depend on each other |

Give every task a level in its folder name: `<area>-L2-03-<topic>`.

## Web-app areas (client, server, full stack)

Students run in the container sandbox (`SANDBOX=container`, the default), which has a web-app
project's npm packages, embedded Postgres and a headless browser pre-installed, with no network.

- **Starter.** Every web-app task and explore job has `starter/jac.toml` with `kind = "web-app"`
  (copy `/opt/jsl/webapp-skel/jac.toml` from the image: `lab/jacbox.sh <dir> cp /opt/jsl/webapp-skel/jac.toml .`,
  then set `name`). The harness copies the installed packages in. Prompts say the project is set up
  and that no new npm packages can be installed.
- **Grading** (`lab/grade.sh`): `jac check`, then `jac build` instead of `jac run` (it bundles the
  client), then `grader/ui_checks.sh` against the served app if present, then
  `grader/grader_tests.jac`. Server logic is best tested in `grader_tests.jac` by spawning the
  walkers or calling the functions the contract names; UI behaviour in `ui_checks.sh` with the
  helpers in `lab/ui_lib.sh` (read its header). UI checks rely only on what the prompt's contract
  fixes: placeholders, button text, visible text, routes.
- **Reference solutions** are built and checked with `lab/jacbox.sh`; `lab/validate_task.sh`
  grades in the container on its own.
- **Run time.** Write `areas/<area>/agent_timeout` (seconds; 1500 is a good start): web-app
  students start servers and look at pages, and take longer than 900 s.
- **Several skills.** If the stumbles split cleanly by part (for example server and client), write
  one skill per part, each within the size limit, and list both folders in every version's arm file.
  Decide this from the explore findings, not in advance, and write the reason in the notebook.

## Phase 0: set up (no runs)

1. `lab/new_area.sh <area>`. If grading must look at more than `main.jac` (any multi-file area),
   create an empty file `areas/<area>/check_whole_program`: `lab/grade.sh` then checks every `.jac` file.
2. Write `areas/<area>/AREA.md`: what the area covers, as a list of sub-topics, and what each level
   means for it. This list is your coverage map; every later task names the sub-topics it touches.
3. Pick today's skills. List `baselines/jac-<JAC_VERSION>/skills/*/SKILL.md` descriptions
   (`head -5`), choose the ones an agent would load for this area (at most 4, or 8 for an area that
   spans client and server; always `jac-essentials`), write `arms/today-<area>.arm`, and note why
   in the notebook.
4. `mkdir -p experiments/<exp>/plans` and write `experiments/<exp>/plan.md`: the questions, the
   levels, the selection rule, and a run budget table (use the costs from the last experiment's
   `lab/spend.sh` output; a no-skill run costs 2 to 4 times a skilled one).
5. `lab/canary.sh none today-<area>`: proves students cannot leave their folder. Do not continue if it fails.

## Phase 1: explore (find what students get wrong)

1. Write 10 to 12 explore jobs in `areas/<area>/explore/explore-L<n>-<letter>-<topic>/prompt.md`,
   spread over the sub-topics and all three levels (about 4 per level). A prompt asks for a real
   program in plain words, says which files to create when the area is about files, and ends with
   the check and run commands that must succeed. It never mentions skills. Delete `_template`.
2. Plan `explore.plan`: every job with `none 1` and `today-<area> 1`. Run it.
3. Read the results, in this order:
   - `lab/tables.py experiments/<exp>/results/explore --codes`: which error codes each arm hit.
   - `lab/timeline.py <run_dir>` for **every** run with more than 15 turns, every failed run, and
     at least two passing runs per level. Read what the student tried, what failed, and what it
     changed to get past it.
4. Classify every stumble into one of four kinds, in `areas/<area>/findings.md`:

   | Kind | Test | What you do with it |
   |---|---|---|
   | Trap | the student wrote something reasonable that Jac rejects or treats differently | rule candidate |
   | Missing knowledge | the student searched, guessed, or read jac's own source to learn an API | rule candidate (an API line or a short example) |
   | Jac bug | jac accepts what it should reject, crashes, or contradicts its own message; reproduce it in a scratch folder | workaround rule + entry in the notebook's "jac problems" list; never file it |
   | Noise | a one-off slip that cost under 3 turns | ignore |

   Write each row with: the exact wrong code, the fix, the error code if any, how many runs hit it
   per arm, and the turns it cost. A stumble is a rule candidate if it was seen in 2 or more runs,
   cost 5 or more turns once, or made any run fail.

## Phase 2: tuning tasks (the practice exam)

Write 3 or 4 tuning tasks covering all three levels, in `areas/<area>/tuning/`. Copy `_template`.

- `prompt.md` is a contract: exact file paths, names and signatures the tests import, and the
  behaviour checked, including edge cases. Say where files go when the area is about files.
- `grader/grader_tests.jac`: one test per behaviour, plus cases the prompt implies but does not
  spell out. The grader is copied to the project root, so it imports with the student's paths.
- Grader rules: assert on values, never on printed text or `str()` of containers (escaping
  differs); never on internals the prompt does not fix (retry counts, ordering the prompt does not
  promise, float formatting); no test depends on another test's state.
- `reference/`: a correct solution in the required layout. `starter/`: what the student starts
  with (often empty). `wrong/<mistake>/`: 2 or 3 solutions with mistakes a real student would make,
  preferably ones seen in Phase 1.
- `lab/validate_task.sh areas/<area>/tuning/*` must print only `ok` lines. Fix the task, not the
  expectation, until it does.
- Mark which stumbles from findings.md each task can trigger, so the practice exam actually tests them.

## Phase 3: held-out tasks (the final exam, written by someone else)

Start a separate agent with the Agent tool as soon as `AREA.md` exists (during explore is fine; it
costs no time). Tell it only: read `playbook/TASK-WRITER.md`, the area, the path of `AREA.md`, the level
split (same number of tasks per level as tuning) and the area folder. It reports back counts only.
Do not read its tasks or its notes file. Check its tasks with
`bash lab/validate_task.sh --summary areas/<area>/heldout/*`, which prints counts and no names; it must
show 0 BAD.

## Phase 4: baseline

`baseline.plan`: tuning tasks with `none 2` and `today-<area> 2`. Run it. Read every failed run and
every silent fail (check and run pass, tests fail) with `lab/timeline.py`; a silent fail is either a
real wrong answer, a jac bug or a grader bug. Grader bug: fix the grader, revalidate, then
`lab/regrade.sh "<reason>" <run dirs>`. Add new stumbles to findings.md.

## Phase 5: skill versions, round 1

V1 covers every rule candidate in findings.md, from explore **and** baseline.

Write two versions, each in `areas/<area>/skills/v<N>/jac-<area>/SKILL.md`, plus an arm file
`arms/v<N>-<area>.arm` that lists `areas/<area>/skills/v<N>/jac-<area>`.

**V1, rules:** one line per rule candidate, written as "write this, not that", with the jac error
code where there is one. Group lines by sub-topic. Nothing for stumbles nobody hit.

**V2, one open question.** Change exactly one thing from V1 to answer a question the area raises.
Default question: does one complete example program help? For a file-layout area the example is a
small project tree plus the import lines. If V1 is already example-heavy, V2 tests the reverse.

Skill rules for both:

- Frontmatter `name: jac-<area>` and a `description` that says when to load it ("Load before ...").
  Students only load a skill whose description matches the task, so name the situations.
- 300 to 600 words, as `lab/tables.py` counts them (Skill words column: the whole file, frontmatter
  included). Up to 650 is fine. Past that, split by sub-topic into a second skill instead of growing one file.
- Every code line verified on the pinned jac (ground rule 5). An example program must run as is.
- No prose history, no "note that", no explanations of why Jac is designed this way.

Write the selection rule in the notebook, then run `v12.plan`: tuning tasks with `v1-<area> 2` and
`v2-<area> 2`.

## Phase 6: read round 1, then round 2

For each version, list the stumbles that still happened (`tables.py --codes`, then `timeline.py`
on runs above the median turns). Then:

- **V3 = the better of V1/V2 plus one line per remaining stumble** (same threshold as Phase 1).
- **V4 = one more question.** Default: a diet, V3 minus the rules for stumbles seen in fewer than 2
  runs, counted over every batch so far (explore, baseline, round 1). It tells you whether the skill
  can be shorter.

Run `v34.plan` the same way. Stop the rounds early if the best version left no stumble seen in 2 or
more runs; do not run more than 2 rounds in one experiment unless the budget plainly allows it
and the notebook says why.

Apply the selection rule. The winner is copied to `areas/<area>/skills/new/jac-<area>` and gets
`arms/new-<area>.arm`. Fill `areas/<area>/skills/HISTORY.md`: one row per version with words, what
changed, which stumbles it answered, and turns per run on tuning.

## Phase 7: final exam

`final.plan`: held-out tasks with `none 2`, `today-<area> 4`, `new-<area> 4`. Run it. Four runs
per cell for the two arms you compare: with two, the 2026-11-17 headline was 2.5x and fell to 1.8x
once more runs came in. This result is
the score; do not change any skill after seeing it.

Then read every failed run and every silent fail. You may now open the failing held-out grader to
judge it, and read `experiments/<exp>/heldout-writer-notes.md`. A grader bug: fix, revalidate, regrade,
and report both numbers. `lab/tables.py` prints a per-level table when task names carry `-L<n>-`;
report it next to the overall table.

## Phase 8: report

Write `experiments/<exp>/REPORT.md` from `playbook/report-template.md`, and
`experiments/<exp>/README.md` listing the files. Tables come from `lab/tables.py`; copy them, do not
retype numbers. Every claim names the batch and run count behind it. Say what the experiment could
not show, including the sandbox effects (`result.json` records `sandbox` per run):

- Container sandbox: no network, and jac's bundled docs (`jac guide`, `jac mcp`, the docs files)
  are removed. Today's skills tell students to run `jac guide`; count those calls, they understate
  today's skills.
- Host sandbox (experiments up to 2026-11-17): students could only run `jac`, so `mkdir`, `rm` and
  other file commands were denied; turns spent on that are a sandbox effect.

## Budget guide (Sonnet students, jac 0.39.2, 2026-11)

| Batch | Runs | Typical cost |
|---|---|---|
| explore, 12 jobs x 2 arms x 1 | 24 | $10 to $18 (no-skill runs are long) |
| baseline, 4 tasks x 2 arms x 2 | 16 | $6 to $12 |
| round 1, 4 tasks x 2 versions x 2 | 16 | $3 to $6 |
| round 2, same | 16 | $3 to $6 |
| final, 4 tasks x 3 arms x 2 | 24 | $8 to $15 |

Bigger tasks (L3) cost more per run, and web-app runs cost about twice a server-only run. If money
runs short, drop explore runs first, never final runs.

## Checklist before you end

- [ ] notebook.md has every decision, and a "jac problems" list (unfiled) with repro steps
- [ ] findings.md has every stumble with counts per arm
- [ ] HISTORY.md has every version with its tuning score
- [ ] REPORT.md has overall and per-level held-out tables, spend, and limits
- [ ] `lab/spend.sh <exp>` total is within budget
- [ ] scratch files and `/tmp` runs are not referenced from the report (results are copied into `experiments/`)
