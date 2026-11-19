# jac-skill-lab

A lab for writing and measuring agent skills for Jac. Student agents (headless Claude Code) write
real Jac programs in a sandbox. Their transcripts show where they get stuck. An overseer agent
turns those mistakes into skill rules, and hidden tests show whether each new skill version helps.

The goal is a mostly automatic loop that keeps Jac's skills good for every part of the Jaseci stack,
rerun on each jac release.

## Graph and byLLM (experiment 2026-11-16, jac 0.39.2, Sonnet students)

Held-out tasks (never used while writing the skills), turns per task, fewer is better:

| Area | No skill | Today's skills | New skill |
|---|---|---|---|
| graph | 47.0 | 45.7 (3,727 words) | **12.5** (601 words) |
| byLLM | 46.3 | 10.0 (1,845 words) | **6.7** (455 words) |
| mixed | 54+ (2 of 4 timed out) | 14.2 (5,086 words) | **8.0** (1,056 words) |

Today's and the new skills both passed every hidden test; no skill failed 3 of 16 runs.
Full write-up: [experiments/2026-11-16-graph-byllm/REPORT.md](experiments/2026-11-16-graph-byllm/REPORT.md).

## Multi-file projects (experiment 2026-11-17, run by an agent following the playbook)

Held-out tasks at three sizes, turns per task (4 runs per cell; no skill 2 runs):

| Level | No skill | Today's skills (3,958 words) | New skill (602 words) |
|---|---|---|---|
| L1, 2 files | 18.5 | 18.2 | **7.2** |
| L2, 5 files | 60.5 | 58.2 | **31.8** |
| L3, 10 files | 54.0 | 48.2 | **28.8** |

Every run passed every hidden test. The gain narrows as programs grow, partly because the sandbox
denies `mkdir` and `rm`. Rerun in the container sandbox (file commands allowed; 2 runs per cell),
the gap is smaller: none 49.8, today 30.7, new 24.3, so about 1.3x rather than 1.8x
([2026-11-19-container-check](experiments/2026-11-19-container-check/README.md)). Write-ups: [OPERATOR.md](experiments/2026-11-17-multifile/OPERATOR.md)
(start here), [REPORT.md](experiments/2026-11-17-multifile/REPORT.md).

## Web apps (experiment 2026-11-19, container sandbox, browser-checked)

Full-stack Jac web apps: server endpoints, graph persistence, login, components, forms, pages.
Held-out tasks, turns per task, 4 runs per cell; every run passed every hidden test and UI check:

| Level | Today's skills (8 skills, 11,272 words) | New skills (2 skills, 1,084 words) |
|---|---|---|
| L1, one page | 42.5 | **21.0** |
| L2, pages | 76.0 | **44.8** |
| L3, login + pages | 116.0 | **54.2** |
| Cost per task | $2.00 | **$0.74** |

What students got wrong split by feature, not by server and client, so the skill is a core web-app
skill plus one for login and pages. Write-up: [REPORT.md](experiments/2026-11-19-webapp/REPORT.md).

## The loop

```
  explore jobs (no grader)       find stumbles               write skill vN
  students build freely   --->   lab/tables.py --codes  ---> one rule per stumble,
          ^                      + read transcripts          checked on real jac
          |                                                         |
          |                                                         v
   held-out check   <----   pick by a rule fixed      <----   tuning tasks
   (tasks never seen)       in advance                         (hidden tests)
```

More in [docs/method.md](docs/method.md).

To run the loop for a new area, an overseer agent follows [playbook/OVERSEER.md](playbook/OVERSEER.md):
"Read playbook/OVERSEER.md and follow it for area <X>, budget $<N>, experiment <date>-<X>."

## Layout

```
lab/                     the harness (area-agnostic)
  config.sh              pinned jac version, model, timeouts, parallelism
  get_jac.sh             downloads + sha256-checks the pinned jac release into bin/
  run_plan.sh            runs one batch of an experiment from its plan file
  start_plan.sh          starts a batch in the background (for agents)
  wait_plan.sh           waits up to ~3 minutes on a background batch; call again until done
  spend.sh               student spend per batch; run_one.sh refuses runs past BUDGET_USD
  run_one.sh             one student run: sandbox, skills, claude -p, grade, keep evidence
  student.sh             the one definition of how a student is started (flags, sandbox)
  container/             the student sandbox image (Dockerfile, build.sh) and the shell bridge
  jacbox.sh              run a command in the student image (check rules, build references)
  dashboard.sh           start the dashboard on http://localhost:8800
  grade.sh               jac check -> jac run (web apps: jac build + UI checks) -> hidden jac test
                         (areas with a check_whole_program file check every .jac file)
  ui_lib.sh              helpers for a web-app task's grader/ui_checks.sh (headless browser)
  validate_task.sh       a task's reference must pass, starter + wrong/* must fail
  regrade.sh             re-grade kept runs after a grader fix (keeps the old grade)
  tables.py              area x arm tables, failing runs, jac codes (--codes)
  timeline.py            one run as numbered steps with the errors it hit, for reading runs
  stumbles.py            per-run counts of errors, crashes, guide attempts, edits
  canary.sh              isolation check: what a student can see and reach
  new_area.sh            scaffolds a new area
  templates/             task + explore templates
playbook/                the overseer procedure, the held-out task writer brief, a report template
dashboard/               the dashboard, a Jac web app (server functions + client components)
arms/<arm>.arm           which skill folders a student gets, one path per line
baselines/jac-0.39.2/    today's skills, exported from jac 0.39.2 (`jac guide --export`)
areas/<area>/
  explore/<job>/         open prompts, no grader
  tuning/<task>/         prompt.md, starter/, grader/, reference/, wrong/<mistake>/
  heldout/<task>/        same shape; the overseer never opens these before the final check
  skills/<version>/      every skill version, plus HISTORY.md
  findings.md            what students got wrong and why
experiments/<date-name>/
  plan.md, notebook.md, REPORT.md
  plans/<batch>.plan     exactly what each batch ran
  results/<batch>/<task>__<arm>__r<n>/   result.json, transcript.jsonl.gz, final/
docs/                    method, adding an area
```

## Quick start

Needs: Claude Code logged in (`claude`), `jq`, `rsync`, `python3`, Docker, macOS arm64 or Linux.
On macOS, Docker comes from Colima; the runs folder must be shared with its VM:

```bash
colima start --cpu 6 --memory 9 --mount "$HOME:w" --mount /private/tmp/jac-skill-lab:w
lab/container/build.sh                           # student image: pinned jac, no docs, offline web apps
lab/dashboard.sh                                 # http://localhost:8800, live view of every experiment
lab/get_jac.sh                                   # fetch the pinned jac into bin/
lab/validate_task.sh areas/graph/tuning/*        # every line must say ok
lab/canary.sh                                    # check the sandbox before a big batch
lab/run_plan.sh 2026-11-16-graph-byllm tune      # rerun a batch (24 runs, ~$10)
lab/tables.py experiments/2026-11-16-graph-byllm/results/tune --codes
```

To rerun on a new jac release: `JAC_VERSION=0.40.0 lab/get_jac.sh`, export that release's skills to
`baselines/jac-0.40.0/`, add `today-*` arms for it, then copy an experiment's `plans/` into a new
experiment folder and run it.

To add an area (plugins, client, serving, ...): [docs/adding-an-area.md](docs/adding-an-area.md).

## Rules that keep results honest

- Students' shell commands run in a no-network container that holds only their own folder and the
  pinned jac with its docs removed; `jac guide` and `jac mcp` are blocked. (Experiments before
  2026-11-19 used the host sandbox: only `jac` in the shell. `result.json` records which.)
- Graders are validated against a reference and realistic wrong solutions before use.
- Choose how the winner will be picked before seeing the results.
- Held-out tasks are not opened until the final check.
- Read every "silent fail" (check and run pass, tests fail) by hand. It is a wrong answer, a jac bug,
  or a grader bug, and the table cannot tell which.
