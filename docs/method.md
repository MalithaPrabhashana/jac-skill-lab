# Method

The step-by-step procedure for an overseer is [playbook/OVERSEER.md](../playbook/OVERSEER.md). This file
explains the parts it uses.

## Roles

| Role | Who | Does |
|---|---|---|
| Overseer | a strong model (Opus) or a person | writes tasks and skill versions, reads transcripts, decides |
| Student | headless `claude -p --model sonnet`, fresh every run | writes `main.jac` from a prompt, with one arm's skills |
| Grader | `lab/grade.sh` | `jac check`, then `jac run`, then hidden `jac test` |

A student runs in an empty folder under `/tmp/jac-skill-lab/runs`. It can read and write only inside
that folder. Its shell commands run in a no-network Linux container (`SANDBOX=container`, the default
since 2026-11-19; `lab/container/`), where normal file commands work and jac's bundled docs are removed.
In the older host sandbox (`SANDBOX=host`) its only shell command was `jac` (not `jac guide`).
`lab/canary.sh` proves the isolation for either mode.

## Kinds of tasks

| Kind | Has hidden tests | Used for | Overseer may read it |
|---|---|---|---|
| explore | no (check + run only) | finding where students get stuck | yes |
| tuning | yes | comparing skill versions | yes |
| heldout | yes | the final score, once | no, not before the final check |

Tuning tasks are the practice questions; held-out tasks are the exam. Skills can end up fitted to the
tuning tasks, so only held-out results count as the score.

A graded task has a prompt with an exact contract (names the tests import), hidden tests, a reference
solution, and 2 or 3 realistic wrong solutions. `lab/validate_task.sh` must show the reference passing
and every wrong solution failing before the task is used.

## Phases of one experiment

| Phase | Arms | Tasks | Output |
|---|---|---|---|
| 1 explore | none, today | explore | stumble list (`tables.py --codes` + reading transcripts) → `areas/<area>/findings.md` |
| 2 baseline | none, today | tuning | the score to beat |
| 3..n versions | v1, v2, ... | tuning | each version adds rules only for stumbles seen in the previous round |
| final | none, today, best version(s) | heldout | the result |

Write the selection rule before the version runs. In 2026-11-16 it was: lowest tuning turns/run among
versions that pass everything.

## What to measure

- **Pass**: check clean, run exits 0, every hidden test passes.
- **Turns and cost**: on strong students nearly every run passes, so effort is the main signal.
- **Failed checks, crashes**: where effort goes.
- **Silent fails**: check and run pass, tests fail. Read every one. In 2026-11-16 they were a jac bug
  (2 runs) and a grader bug (4 runs), not wrong answers.
- **Skills loaded**: whether the student actually opened the skill.

## Writing a skill version

- One line per observed trap, written as "write this, not that", with the jac error code if there is one.
- Check every rule on the pinned jac binary before using it.
- One complete program that runs as is, when the area is syntax-heavy.
- Do not add rules for things no student got wrong.
- If a stumble is a jac bug, write the workaround and note the bug in the experiment's notebook.

## Known traps

- Permission rules like `Read(//path/**)` do not limit Glob or Grep; those are denied outright.
- A too-strict jac allowlist (only check/run/test) made a student give up waiting for approval.
  The student note in `lab/student.sh` tells it it runs unattended.
- A run cut off by the timeout has no turn count. `tables.py` shows a lower bound ("54+"), never 0.
- Graders written by an agent had bugs: one depended on byLLM's retry count, one matched text inside
  `str(dict)` where apostrophes get escaped. Fix with `lab/regrade.sh`, which keeps the old grade.
- Students without skills unpack sample projects with `jac create --awesome` and read them.
- `jac check main.jac` reads imported modules as interfaces only and does not report errors inside them
  (jac 0.39.2). Multi-file areas need a `check_whole_program` file so `lab/grade.sh` runs `jac check .`.
