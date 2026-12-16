# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan
(work items, people, teams and which item waits for which) and answers questions about chains:
what holds an item up, what slips if it slips, and when the project can finish.

## Build, test, run

```sh
neojac build planboard -o planboard     # the program
neojac test                             # every test
./planboard --help                      # the commands
./planboard COMMAND --help              # one command
```

## Commands

| Command | What it does |
|---|---|
| `init PROJECT --start DATE [--force]` | Start an empty plan |
| `add person\|team NAME` | Add a person or a team |
| `add task NAME --estimate DAYS` | A task of DAYS working days |
| `add approval NAME --approver PERSON` | An approval: 1 working day, exactly one approver |
| `add milestone NAME` | Takes no time, nobody assigned, done when all it waits for is done |
| `add holiday DATE` | A day that is not a working day |
| `join PERSON TEAM`, `leave PERSON TEAM` | Team membership (a person can be in several) |
| `assign ITEM PERSON --lead\|--helper\|--approver`, `unassign ITEM PERSON` | Who is on an item |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]`, `unwait ITEM ON` | ITEM waits for ON; a wait that would make a loop is refused, naming the loop |
| `done ITEM` | Mark a task or approval done (never a milestone) |
| `list [items\|people\|teams\|holidays]` | One per line |
| `show [item\|person\|team] NAME` | Everything known about it |
| `blocked-by ITEM` | Everything before ITEM, however far back, nearest first, with steps |
| `impact ITEM` | Everything that moves if ITEM slips |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain (`*`), the finish, and what-if |
| `check` | Every problem in a hand-edited plan file |

Every command takes `--file PATH` (default `plan.json` in the current folder). Exit status: 0 when
it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Rules it follows

- Working days are Monday to Friday minus the plan's holidays. Day 0 is the first working day on or
  after the start date. An item that waits starts after what it waits for has finished, plus its
  gap in working days.
- A milestone is shown on the working day its last wait finishes.
- Done items are left out of the schedule and hold nothing up, gaps after them included.
- An approval's approver counts as its owner for `unowned`. Milestones are passed over, since they
  never have a lead.
- Read-only commands still answer on a plan with problems, with a warning. Commands that change
  the plan refuse until `check` finds nothing, so nothing in the file is silently dropped.
  `schedule` refuses a plan with a loop and names the loop. No command can hang on a loop: every
  walk keeps a record of the items it has seen.

## The plan file

```json
{
  "planboard": 1,
  "project": "Website",
  "start": "2027-01-04",
  "holidays": ["2027-01-06"],
  "people": ["ann", "bo", "cy"],
  "teams": [{"name": "web", "members": ["ann", "bo"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "lead": "ann", "helpers": ["bo"], "done": false},
    {"name": "signoff", "kind": "approval", "approver": "cy", "done": false},
    {"name": "launch", "kind": "milestone"}
  ],
  "waits": [
    {"item": "signoff", "on": "design", "gap": 2, "reason": "needs 2 days to cure"},
    {"item": "launch", "on": "signoff", "gap": 0}
  ]
}
```

A wait reads "`item` waits for `on`".

## Layout

`model` holds the graph (nodes for the project, items, people and teams, with typed edges).
`workdays` is the calendar, and `store` reads and writes the file. `chains` holds the walkers for
the chain questions and loops. `schedule` holds the forward and backward passes. `cmdline` is the
parser and help, `commands` the commands, and `main` the entry point. Bodies are in `impl/` and
tests in `test/`.
