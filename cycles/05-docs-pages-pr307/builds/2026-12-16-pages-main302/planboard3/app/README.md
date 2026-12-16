# Planboard

A command-line project planner, written in Jac for neojac 0.6.11. It keeps a plan in `plan.json` (or the file given with
`--file`) and answers questions about chains of work: what holds an item up, what slips if it slips, and when the
project can finish.

```sh
neojac build planboard -o dist/planboard     # build the program
neojac test                                   # run the tests
```

## Commands

| Command | What it does |
|---|---|
| `init PROJECT --start DATE [--force]` | start an empty plan |
| `add person NAME`, `add team NAME` | add people and teams |
| `add task NAME --days N [--title T]` | a task with an estimate in working days |
| `add approval NAME --approver PERSON` | an approval: 1 working day, exactly one approver |
| `add milestone NAME` | a milestone: no time, nobody on it |
| `add holiday DATE` | a day off, skipped like a weekend |
| `join PERSON TEAM` | put a person in a team (a person can be in several) |
| `assign TASK PERSON [--as lead\|helper]` | one lead at most, any number of helpers |
| `wait ITEM BEFORE [--gap N] [--reason TEXT]` | ITEM waits for BEFORE; a wait that makes a loop is refused |
| `done ITEM` | mark a task or approval done |
| `items`, `people`, `teams` | lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | everything known about one of them |
| `blocked-by ITEM` | everything that must finish before ITEM, nearest first, with steps away |
| `impact ITEM` | every open item that moves if ITEM slips |
| `ready` | open items whose waits are all done |
| `unowned ITEM` | the nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | earliest dates, the longest chain (`*`), and the finish; with `--if`, how far it moves |
| `check` | every problem of a hand-edited plan file |

`planboard --help` and `planboard COMMAND --help` explain each. Exit status: 0 worked, 1 the plan or a name is wrong,
2 the command line is wrong.

## Rules it follows

- An approval's approver counts as its lead (for `unowned` and for a team's count of items each member leads).
- A milestone is done when everything it waits for is done. A milestone with nothing to wait for is done; one that
  waits on a loop is never done. `unowned` passes through milestones, which can have nobody on them.
- `blocked-by` lists done items too, marked `done`. `impact` lists only open items: a done item does not move.
- `ready` ignores gaps: it asks whether everything an item waits for is done.
- Schedule: an item of d days that can start on working day s finishes at the end of day s+d-1. An item that waits
  on it with a gap of g can start on day s+d+g. A milestone's date is the day its last wait ends. Done items count
  as finished before the project start.
- A plan with structural problems, such as an unknown name or an approval with an estimate, is refused by every
  command except `check`. A plan with a loop still answers the list and chain questions. `schedule` names the loop
  and stops with status 1, and `check` lists every loop.

## plan.json

```json
{
  "planboard": 1,
  "project": "House",
  "start": "2027-01-04",
  "holidays": ["2027-01-08"],
  "people": ["ann", "bo"],
  "teams": [{"name": "crew", "members": ["ann", "bo"]}],
  "items": [
    {"name": "plaster", "kind": "task", "estimate": 3, "lead": "ann", "helpers": ["bo"], "done": false},
    {"name": "paint", "kind": "task", "estimate": 2, "done": false,
     "waits_for": [{"item": "plaster", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "inspect", "kind": "approval", "approver": "bo", "done": false, "waits_for": [{"item": "paint"}]},
    {"name": "moved-in", "kind": "milestone", "waits_for": [{"item": "inspect"}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `plan` | the graph: Project, Person, Team, Item (Task, Approval, Milestone), and the edges Member, Leads, Helps, Approves, WaitsFor |
| `store` | reading `plan.json` into the graph, writing it back, and the structural problems of a raw file |
| `chains` | walkers for blocked-by, impact, unowned, milestone state and loops |
| `schedule` | the working-day calendar and the forward and backward passes |
| `report` | the text of each command |
| `main` | the command line and exit statuses |

Each module's bodies are in `impl/<module>.impl.jac`, and its tests are in `<module>.test.jac`.
