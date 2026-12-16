# Planboard

A project planner for the terminal. It keeps a plan (work items, the people and teams who do them,
and which item waits for which) and answers questions about it: what holds an item up, what moves if
it slips, and when the whole thing can finish.

## Build, run, test

Planboard is built with neojac 0.6.7. The binary is in `.tools/` here and is not committed; get it
from the [v0.6.7 release](https://github.com/jaseci-labs/neojac/releases/tag/v0.6.7).

```sh
.tools/neojac build planboard -o dist/planboard --release
dist/planboard --help
.tools/neojac test
```

## A short tour

```sh
planboard init Garage --start 2026-01-05
planboard add-holiday 2026-01-07
planboard add-team Build
planboard add-person Ann --team Build
planboard add-task Dig --estimate 3 --lead Ann
planboard add-task "Pour slab" --estimate 2
planboard add-approval Inspect --approver Ann
planboard add-milestone Shell
planboard wait "Pour slab" Dig
planboard wait Inspect "Pour slab" --gap 2 --reason "needs 2 days to cure"
planboard wait Shell Inspect
planboard blocked-by Shell
planboard unowned Shell
planboard schedule --if "Pour slab+3"
```

Every command takes `--file PLAN`; without it the plan is `plan.json` in the current folder. The exit
status is 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## How it decides

- **Done work holds nothing up.** `blocked-by`, `impact` and `unowned` follow open items only: once an
  item is done, what is behind it no longer matters to what waits for it.
- **An item may be marked done before what it waits for.** `done` says so in a note.
- **A milestone that waits for nothing counts as done**, until it is given something to wait for.
- **`unowned` looks for tasks.** An approval has its approver, and a milestone can have nobody.
- **`ready` does not know when an item was finished**, so it lists an item whose gap may still be
  running, with a reminder of the gap.
- **In the schedule, done work keeps its planned days and gaps**, so dates do not jump as items are
  finished. It starts at the project start date, not at today. The project finishes with its last
  open item.
- **A milestone is dated the day the last thing it waits for finishes** (after its gap).
- **Room** is how many working days an item can slip before the project finish moves. No room means it
  is on the longest chain, marked `*`.

## The plan file

```json
{
  "project": "Garage",
  "start": "2026-01-05",
  "holidays": ["2026-01-07"],
  "teams": ["Build"],
  "people": [{"name": "Ann", "teams": ["Build"]}],
  "items": [
    {"name": "Dig", "kind": "task", "estimate": 3, "lead": "Ann", "helpers": [], "done": false},
    {"name": "Inspect", "kind": "approval", "approver": "Ann", "done": false,
     "waits_for": [{"item": "Dig", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "Shell", "kind": "milestone", "waits_for": [{"item": "Inspect"}]}
  ]
}
```

There is no command to rename, remove or reassign: edit the file, then run `planboard check`, which
reports every problem at once. Other commands refuse a plan with problems, except one whose only
problem is a loop: everything but `schedule` still works on it.

## The code

| Module | Holds |
|---|---|
| `plan` | The plan as a graph: nodes for items, people and teams, edges for who and what waits |
| `loops` | Finding loops, and adding a wait that makes none |
| `chains` | Walkers for `blocked-by`, `impact` and `unowned`; `ready` |
| `workdays`, `schedule` | The calendar, and the walker that dates every item and finds its room |
| `store` | Reading, checking and writing the plan file |
| `report`, `cli`, `main` | The text printed, the command line, the entry point |

Bodies are in `impl/`, tests in `test/`, and `archwire.jac` says which module may use which.
