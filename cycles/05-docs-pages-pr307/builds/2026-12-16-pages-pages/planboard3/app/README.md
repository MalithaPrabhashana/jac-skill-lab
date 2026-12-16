# Planboard

A command-line project planner. It keeps a plan in one JSON file (`plan.json` in the current
folder, or the file given with `--file`) and answers questions about it: what holds an item up,
what slips if an item slips, and when the whole thing can finish.

Built with neojac 0.6.11:

```sh
neojac build planboard -o planboard   # the program
neojac test                           # the tests, under test/
```

## Commands

| Command | What it does |
|---|---|
| `init NAME START` | start an empty plan (`--force` replaces one) |
| `add person NAME`, `add team NAME` | add a person or a team |
| `add task NAME -e DAYS`, `add approval NAME --approver P`, `add milestone NAME` | add a work item (`--title` describes it) |
| `join PERSON TEAM`, `leave PERSON TEAM` | team membership; a person can be in several teams |
| `holiday DATE [--name]` | a weekday that is not a working day |
| `assign ITEM PERSON [--role lead\|helper]`, `unassign ITEM PERSON` | people on a task: one lead at most, any number of helpers |
| `wait ITEM OTHER [--gap N] [--reason TEXT]`, `unwait ITEM OTHER` | ITEM cannot start until OTHER is done; a loop is refused and named |
| `done ITEM`, `reopen ITEM` | tasks and approvals only; a milestone is done when all it waits for is |
| `list items\|people\|teams\|holidays` | one a line; `list items --open` |
| `show NAME` | an item, a person or a team: names are one namespace |
| `blocked-by ITEM` | everything upstream, nearest first, with steps away |
| `impact ITEM` | every open item downstream, nearest first |
| `ready` | open items whose waits are all done |
| `unowned ITEM` | the nearest open item upstream with no lead (no approver, for an approval) |
| `schedule [--if ITEM+N]` | earliest dates, `*` on the longest chain, and how far a slip moves the finish |
| `check` | every problem in a hand-edited plan, loops included |

Exit status: 0 when the command worked, 1 when the plan or a name is wrong, 2 when the command line
is wrong. `planboard --help` and `planboard COMMAND --help` explain each.

## The schedule

Working days are Monday to Friday, less the plan's holidays; day 0 is the first working day on or
after the start date. A task takes its estimate, an approval 1 day, a milestone none. An item
starts after the latest of what it waits for finishes, plus that wait's gap. Done items are taken
as finished and constrain nothing. Items with no slack are the longest chain. A milestone's date is
the day the last thing it waits for finishes.

## The plan file

```json
{
  "project": "Apollo",
  "start": "2027-01-04",
  "holidays": [{"date": "2027-01-18", "name": "MLK day"}],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "done": false, "lead": "ann", "helpers": ["bob"]},
    {"name": "signoff", "kind": "approval", "approver": "bob", "done": false},
    {"name": "launch", "kind": "milestone"}
  ],
  "waits": [
    {"item": "signoff", "on": "design", "gap": 2, "reason": "needs 2 days to cure"},
    {"item": "launch", "on": "signoff"}
  ]
}
```

A plan with a problem other than a loop is refused by every command but `check`, which lists them
all. A plan with a loop still loads: the chain commands end, mark the loop, and `schedule`
refuses with the loop named; `unwait` breaks it.

## Layout

`model` holds the graph types (items, people and teams as nodes; waits, membership and assignments
as edges), `store` reads and writes the file, `chains` walks the waits, `schedule` computes dates,
`cli` parses commands and prints, `main` runs it. `archwire.jac` wires them.
