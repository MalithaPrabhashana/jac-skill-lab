# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan in one
JSON file (`plan.json` in the current folder, or the file given with `--file PATH`) and answers
questions about chains of work: what holds an item up, what slips if it slips, and when the project
can finish.

## Build, test, run

```sh
neojac build planboard -o dist/planboard
neojac test
./dist/planboard --help
```

## Commands

| Command | What it does |
|---|---|
| `init NAME --start DATE` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams; a person can be in several teams |
| `add-task NAME --estimate DAYS` | A task, taking that many working days |
| `add-approval NAME --approver PERSON` | An approval: always 1 working day, exactly one approver |
| `add-milestone NAME` | A milestone: no time, nobody on it, done when everything it waits for is done |
| `done ITEM`, `reopen ITEM` | Mark a task or approval done or open; a milestone cannot be marked |
| `holiday DATE`, `holidays` | Weekdays that are not working days |
| `items`, `people`, `teams` | Lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | One item, person or team, with everything known about it |
| `assign PERSON TASK [--as lead\|helper]`, `unassign PERSON TASK` | One lead at most, any number of helpers |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]`, `unwait ITEM ON` | ITEM waits for ON; refused, with the loop named, if it would make one |
| `blocked-by ITEM` | Everything that must finish before ITEM starts, nearest first, with steps away |
| `impact ITEM` | Everything that moves if ITEM slips |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on with no owner (no lead, or an approval with no approver); milestones are passed through |
| `schedule [--if ITEM+N]` | Earliest start and finish of every open item, the project finish, the longest chain (`*`) and each other item's slack; with `--if`, how far the finish moves |
| `check` | Every problem in a hand-edited plan file, loops included |

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Scheduling rules

- Working days are Monday to Friday, minus the plan's holidays. Day 0 is the first working day on
  or after the start date.
- An item that starts on day `s` and takes `n` days finishes at the end of day `s + n - 1`. What
  waits for it with a gap of `g` starts on day `s + n + g`.
- Done items are not scheduled and hold nothing up but their gap, counted from day 0.
- A plan with a loop has no schedule: `schedule` names the loop and exits 1.

## The plan file

```json
{
  "project": "Shed",
  "start": "2026-01-05",
  "holidays": ["2026-01-06"],
  "people": ["ann", "bob"],
  "teams": {"eng": ["ann"]},
  "items": [
    {"name": "permit", "kind": "approval", "approver": "bob", "done": false},
    {"name": "pour", "kind": "task", "estimate": 2, "lead": "ann", "helpers": ["bob"], "done": false,
     "waits_for": [{"item": "permit"}]},
    {"name": "frame", "kind": "task", "estimate": 3, "done": false,
     "waits_for": [{"item": "pour", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "built", "kind": "milestone", "waits_for": [{"item": "frame"}]}
  ]
}
```

A file edited by hand is never refused as a whole unless it is not a JSON object. What does not fit
is left out and counted as a problem: read commands still answer (with a warning), every command
that writes refuses, and `check` lists the problems.

## Layout

| Module | Owns |
|---|---|
| `plan.jac` | The graph (`Person`, `Team`, `Task`, `Approval`, `Milestone` nodes; `Member`, `Leads`, `Helps`, `Approves`, `Waits` edges), loading and saving |
| `chains.jac` | Breadth-first walkers over `Waits`: blocked-by, impact, unowned, loop refusal and loop finding |
| `schedule.jac` | The working-day calendar and the forward and backward passes |
| `cli.jac` | The argparse command line and each command's text |
| `main.jac` | The entry point |

Each module's bodies are in `impl/`, and its tests in `test/`.
