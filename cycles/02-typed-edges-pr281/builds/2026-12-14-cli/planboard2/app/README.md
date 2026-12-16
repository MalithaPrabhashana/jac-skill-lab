# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. A plan has work
items, the people and teams who do them, and which item waits for which. Planboard answers the
questions about chains: what holds an item up, what slips if it slips, and when the whole thing
can finish.

## Build, run, test

```sh
neojac build planboard -o dist/planboard   # one native executable, needs nothing installed
neojac run planboard -- --help             # or build and run in one step
neojac test                                # every test in tests/
```

## Commands

Every command reads `plan.json` in the current folder, or the file named with `--file PATH`
(before or after the command). `planboard --help` and `planboard COMMAND --help` explain each.

| Command | What it does |
|---|---|
| `init NAME --start DATE [--force]` | Start an empty plan |
| `add task NAME --estimate DAYS [--title T]` | A task, with an estimate in working days |
| `add approval NAME --approver PERSON [--title T]` | An approval: always 1 working day, exactly one approver |
| `add milestone NAME [--title T]` | A milestone: no time, nobody on it |
| `add person NAME`, `add team NAME`, `add holiday DATE` | People, teams, days off |
| `join PERSON TEAM` | Put a person in a team (a person can be in several) |
| `assign ITEM PERSON [--as lead\|helper\|approver]` | Put a person on an item; `unassign ITEM PERSON` takes them off |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]` | ITEM waits for ON; `unwait ITEM ON` removes it |
| `done ITEM` | Mark a task or an approval done |
| `list items\|people\|teams\|holidays` | One a line |
| `show item\|person\|team NAME` | Everything known about one |
| `blocked-by ITEM` | Everything that must finish before ITEM can start, nearest first, with steps |
| `impact ITEM` | Every open item that moves if ITEM slips, nearest first, with steps |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on with no one to answer for it |
| `schedule [--if ITEM+N]` | Earliest dates, room to slip, the longest chain (`*`), the finish date |
| `check` | Every problem in a plan file edited by hand |

Exit status: 0 when it worked, 1 when the plan or a name is wrong (including `check` finding a
problem), 2 when the command line is wrong.

## Rules and choices

- **Working days** are Monday to Friday, less the plan's holidays. A start date on a weekend or a
  holiday starts on the next working day.
- **A wait's gap** is working days left between the end of one item and the start of the next.
- **Milestones** are done as soon as everything they wait for is done, so a milestone that waits
  for nothing counts as done. They are never marked by hand, and nobody is assigned to one.
- **Schedule** counts from the project's start date. Done items are not scheduled and hold nothing
  up. A milestone's date is the day it is reached: the last working day of what it waits for,
  plus any gap. `ROOM` is how many working days an item can slip without moving the finish; `*`
  marks the items with none, the longest chain.
- **`schedule --if ITEM+N`** says how many working days the finish moves, or that it does not move
  and how much room the item had.
- **`impact`** lists only open items, and does not go through done ones: a done item does not move.
- **`blocked-by`** lists done items too, marked done, since they are part of the chain.
- **`unowned`** counts an approval's approver as its owner, and skips milestones, which nobody can
  lead. It stops at the first one it finds, by the shortest number of steps.
- **`ready`** goes by what is done, and leaves gaps to the schedule.
- **Loops** are refused when a wait would make one, and the loop is named. A plan file edited by
  hand into a loop is still read: the chain questions finish and add a note naming the loop,
  `schedule` refuses with the loop's name, and `check` lists every loop.
- **A hand-edited file** whose problems stop it being read as a plan (names that do not exist,
  two items with one name, a bad date or kind) is refused by every command but `check`, which
  lists every problem. Approvals with no approver or with an estimate, and milestones with people
  on them, are read as they are, and `check` reports them.

## The plan file

One JSON object, written with two-space indents:

```json
{
  "planboard": 1,
  "project": "Bridge",
  "start": "2027-03-06",
  "holidays": ["2027-03-10"],
  "people": [{"name": "ana"}, {"name": "raj"}],
  "teams": [{"name": "civil", "members": ["ana", "raj"]}],
  "items": [
    {"name": "pour", "kind": "task", "estimate": 3, "done": false,
     "lead": "ana", "helpers": [], "waits_for": [{"item": "survey", "gap": 0, "reason": ""}]},
    {"name": "inspect", "kind": "approval", "done": false, "approver": "raj",
     "waits_for": [{"item": "deck", "gap": 0, "reason": ""}]},
    {"name": "open", "kind": "milestone", "waits_for": [{"item": "inspect", "gap": 0, "reason": ""}]}
  ]
}
```

A wait may also be written as the bare item name, `"waits_for": ["survey"]`, and a person as a
bare name.

## Layout

| Module | Owns |
|---|---|
| `plan.jac` | The graph (items, people, teams; wait, assignment and membership edges), reading and writing the file, the rules of each kind |
| `chains.jac` | The walkers and searches over waits: blocked-by, impact, ready, unowned, loops |
| `schedule.jac` | The working-day calendar and the earliest and latest dates |
| `main.jac` | The command line |
| `tests/` | Tests of the plan, the chains, the schedule and the command line, loops included |

Bodies are in `impl/<module>.impl.jac`. `archwire.jac` wires what each module takes from
another.
