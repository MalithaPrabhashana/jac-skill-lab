# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan in one
JSON file and answers questions about chains of waits: what holds an item up, what slips if an item
slips, and when the whole plan can finish.

## Build, run, test

```sh
neojac build planboard -o dist/planboard --release   # the program
neojac run planboard -- items                         # build and run in one step
neojac test                                           # every test
```

`planboard --help` lists the commands; `planboard COMMAND --help` explains one.

## Commands

| Area | Commands |
|---|---|
| The plan | `init NAME START`, `add-person`, `add-team`, `join PERSON TEAM`, `leave`, `add-task NAME --estimate N`, `add-approval NAME --approver P`, `add-milestone`, `add-holiday DATE`, `done`, `reopen`, `items [--open]`, `people`, `teams`, `show ITEM` |
| Who and what | `assign ITEM PERSON --lead/--helper/--approver`, `unassign`, `wait ITEM ON [--gap N] [--reason TEXT]`, `unwait`, `person NAME`, `team NAME` |
| Chains | `blocked-by ITEM`, `impact ITEM`, `ready`, `unowned ITEM` |
| Schedule | `schedule [--if ITEM+N]` |
| Bad plans | `check` |

Every command takes `--file PATH` (default `plan.json` in the current folder), before or after the
command name. Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command
line is wrong.

## The plan file

```json
{
  "planboard": 1,
  "project": {"name": "Apollo", "start": "2027-01-04"},
  "holidays": ["2027-01-18"],
  "people": ["ann", "bo"],
  "teams": [{"name": "eng", "members": ["ann", "bo"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "lead": "ann", "helpers": ["bo"]},
    {"name": "signoff", "kind": "approval", "approver": "bo", "done": true,
     "waits_for": [{"item": "design", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "launch", "kind": "milestone", "waits_for": ["signoff"]}
  ]
}
```

A wait can be written as a bare item name or as an object with `item`, `gap` and `reason`.

## How the answers are worked out

- **Done.** Tasks and approvals are marked by hand. A milestone is done once everything it waits for
  is done; one that waits for nothing counts as done.
- **Chains.** `blocked-by` and `impact` are breadth-first walks over the waits. Each item appears
  once, at its nearest distance, with ties sorted by name. `blocked-by` lists done items too, marked
  as done. `impact` lists only open items, because a done item does not move.
- **`unowned`.** This returns the nearest open item with no lead. For an approval, it looks for no
  approver. The search goes through done items and milestones, since nobody is ever assigned to a
  milestone.
- **Schedule.** Working days are Monday to Friday, minus holidays. If the start date is not a
  working day, work begins on the next one. A task takes its estimate, an approval takes 1 day and a
  milestone takes 0. An item starts on the first working day after everything it waits for has
  finished, plus the gap. Done items are left out, and their gaps do not delay anything. A
  milestone's date is the day it is reached. The `*` items have zero slack. Slack is how many
  working days an item can slip before the finish moves.
- **Loops.** `wait` refuses a wait that would make a loop and names the loop. If a hand-edited file
  has loops, `check` names each one. The chain commands still answer, because each walk records the
  items it has reached. `schedule` refuses and names a loop.
- **Bad files.** `check` lists every problem. Other commands refuse a file they cannot read safely:
  bad JSON, unknown names, duplicates, or wrong value types. They still run on a file whose only
  problems are rule breaks, such as loops, an approval with an estimate, or a milestone with people
  on it.

## Layout

| Module | What it owns |
|---|---|
| `plan.jac` | The graph (nodes for items, people and teams; edges for waits and roles), loading, saving, validation and edits |
| `chains.jac` | Walkers for `blocked-by`, `impact` and `unowned`, plus `ready` |
| `schedule.jac` | The working-day calendar and the earliest-dates and slack calculation |
| `main.jac` | The command line |

The function bodies are in `impl/`. The tests are in `plan.test.jac` and `main.test.jac`. The chain
and schedule tests are in `main.test.jac` because main is the one module wired to all the others.
