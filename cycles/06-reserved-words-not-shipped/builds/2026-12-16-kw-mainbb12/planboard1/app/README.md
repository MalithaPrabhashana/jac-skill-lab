# Planboard

A command-line project planner written in Jac and built with neojac 0.6.11. It keeps a plan in a JSON file and answers questions about chains: what is holding an item up, what slips if an item slips, and when the whole thing can finish.

```sh
neojac build planboard -o dist/planboard     # or: neojac run planboard -- <args>
neojac test                                  # chains, schedule, loops and the command line
```

## Commands

Every command takes `--file PATH`, before or after the command name (default: `plan.json` in the current folder). `planboard --help` and `planboard COMMAND --help` describe each command.

| Command | What it does |
|---|---|
| `init PROJECT START [--force]` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams (a person can be in several teams) |
| `add-task NAME --estimate DAYS` | A task, estimated in working days |
| `add-approval NAME --approver PERSON` | An approval: 1 working day, exactly one approver, no estimate |
| `add-milestone NAME` | A milestone: no time, nobody assigned, done when everything it waits for is done |
| `done ITEM [--undo]` | Mark a task or approval done (a milestone is refused) |
| `holiday DATE`, `holidays` | Add or list holidays |
| `items`, `people`, `teams` | Lists, one per line |
| `show ITEM`, `person NAME`, `team NAME` | Details |
| `assign ITEM PERSON [--as lead\|helper]`, `unassign ITEM PERSON` | People on tasks (one lead at most) |
| `wait ITEM OTHER [--gap DAYS] [--reason TEXT]`, `unwait ITEM OTHER` | ITEM waits for OTHER. A wait that would make a loop is refused, and the loop is named |
| `blocked-by ITEM` | Everything that must finish before ITEM can start, nearest first, with steps |
| `impact ITEM` | Every open item that moves if ITEM slips, nearest first |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain marked `*`, the finish date, and how far a slip moves it |
| `check` | Every problem in a hand-edited plan |

Exit status: 0 when it worked, 1 when the plan or a name is wrong (or `check` found problems), and 2 when the command line is wrong.

## The plan file

```json
{
  "project": "Shed",
  "start": "2027-01-04",
  "holidays": ["2027-01-07"],
  "people": ["ann", "bo", "cy"],
  "teams": [{"name": "build", "members": ["ann", "bo"]}],
  "items": [
    {"name": "permit", "kind": "approval", "done": false, "approver": "cy", "waits_for": []},
    {"name": "dig", "kind": "task", "estimate": 3, "done": false, "lead": "ann", "helpers": ["bo"],
     "waits_for": [{"item": "permit", "gap": 0}]},
    {"name": "walls", "kind": "task", "estimate": 4, "done": false, "helpers": [],
     "waits_for": [{"item": "dig", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "handover", "kind": "milestone", "waits_for": [{"item": "walls", "gap": 0}]}
  ]
}
```

## Rules this implementation chose

- **Working days** are Monday to Friday, less the plan's holidays. A start date on a weekend or holiday moves to the next working day.
- **Schedule**: an item starts on the first working day after all its open prerequisites finish, plus each wait's gap. A done item puts no constraint on what waits for it, because the plan does not record when it was done. A milestone is dated on the day it is reached, which is the last working day before anything that waits on it can start.
- **Longest chain**: an item with zero slack (it cannot start later without moving the finish) is marked `*`.
- **`--if ITEM+N`** adds N working days to an open item and reports how many working days the finish moves.
- **Leads**: an approval's approver counts as its lead in `team` counts and `unowned`. A milestone has nobody assigned, so `unowned` steps through milestones without stopping at them.
- **A milestone that waits for nothing** counts as done, because everything it waits for is done.
- **Hand-edited plans**: the file is read leniently, and every problem is kept for `check`. Commands that only read the plan still run, with a warning on stderr. Commands that change the plan refuse to run until the plan is fixed, so nothing that could not be read is lost when the file is saved. `schedule` refuses a plan with a loop and names the loop. Every chain walk remembers the items it has visited, so no command can hang on a loop.
