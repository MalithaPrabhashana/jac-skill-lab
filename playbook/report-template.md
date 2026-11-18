# <Area> skill: <date> experiment

<Two sentences: the result, in plain words, with the main number.>

## Setup

| Item | Value |
|---|---|
| jac | <version, binary> |
| Students | <model>, <timeout>, <parallel>; sandbox as in docs/method.md |
| Tasks | explore <n>, tuning <n> (L1/L2/L3 split), held-out <n> (L1/L2/L3 split, written by a separate agent) |
| Arms | none, today (<skills>), v1..vN, new = <winner> |
| Runs and spend | <n> runs, $<total> (lab/spend.sh) |
| Selection rule | <as written before the version runs> |

## Final exam (held-out)

<lab/tables.py output for the final batch, overall>

Per level:

| Level | none | today | new |
|---|---|---|---|

## What students got wrong (explore + baseline)

| Stumble | Kind | Runs (none / today) | Turns lost | Rule in the skill |
|---|---|---|---|---|

## How the skill changed

| Version | Words | What changed | Tuning turns/run | Pass |
|---|---|---|---|---|

## Jac problems found (not filed)

1. <one line, repro in notebook.md>

## What this experiment could not show

- <limits: sample size per cell, one model, task sizes, grader limits>

## Files

- Skill: `areas/<area>/skills/new/jac-<area>/SKILL.md`
- Versions and history: `areas/<area>/skills/`
- Decisions: `notebook.md`
