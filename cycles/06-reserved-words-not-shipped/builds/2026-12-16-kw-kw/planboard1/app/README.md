# planboard

A command-line project planner. It keeps a plan in `plan.json` (or the file
given with `--file`) and answers questions about its chains of waits: what holds
an item up, what slips with it, and when the whole project can finish.

## Build, test, run

Built with neojac 0.6.11.

```sh
neojac build planboard -o planboard     # the program
neojac test                             # every test
./planboard --help                      # the commands
./planboard COMMAND --help              # one command
```

## A short session

```sh
planboard init Rocket --start 2027-01-04
planboard add person ann
planboard add team eng
planboard join ann eng
planboard add task design --estimate 3
planboard add task build --estimate 5
planboard add approval signoff --approver ann
planboard add milestone launch
planboard assign ann design --lead
planboard wait build design --gap 2 --reason "needs 2 days to cure"
planboard wait signoff build
planboard wait launch signoff
planboard blocked-by launch
planboard impact design
planboard ready
planboard unowned launch
planboard holiday add 2027-01-06
planboard schedule
planboard schedule --if design+2
planboard check
```

## Rules

- A task has an estimate in working days. An approval takes 1 working day and
  has exactly one approver. A milestone takes no time, has nobody on it, and is
  done when everything it waits for is done.
- `unowned` looks for an open task with no lead, or an approval with no
  approver. Milestones are passed through, since nobody leads one.
- Working days are Monday to Friday, minus the plan's holidays. The schedule
  starts on the first working day on or after the start date. Done items are not
  scheduled, and do not hold up the items that wait for them.
- A gap of N days on a wait means the waiting item starts N working days after
  the item it waits for finishes.
- A wait that would make a loop is refused, and the loop is named.
- If the plan file has problems (from hand editing), `check` lists them all.
  Commands that only read the plan still work, and print a warning. Commands
  that change the plan refuse until the file is fixed. `schedule` refuses a plan
  with a loop.
- Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the
  command line is wrong.

## The plan file

```json
{
  "planboard": 1,
  "project": "Rocket",
  "start": "2027-01-04",
  "holidays": ["2027-01-06"],
  "people": [{"name": "ann"}],
  "teams": [{"name": "eng", "members": ["ann"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "lead": "ann", "helpers": [], "done": false},
    {"name": "signoff", "kind": "approval", "approver": "ann", "done": false},
    {"name": "launch", "kind": "milestone"}
  ],
  "waits": [
    {"item": "signoff", "on": "design", "gap": 2, "reason": "needs 2 days to cure"},
    {"item": "launch", "on": "signoff", "gap": 0}
  ]
}
```

## Layout

| Module | What it does |
|---|---|
| `plan.jac` | The graph: people, teams and items as nodes. Membership, lead, helper, approver and waits are typed edges |
| `store.jac` | Reads `plan.json` into the graph, and writes it back |
| `chains.jac` | Walkers for blocked-by, impact and unowned. Also ready, loop finding and loop refusal |
| `schedule.jac` | The working-day calendar, and a forward and backward pass for dates and slack |
| `checks.jac` | Every problem in a plan file someone edited by hand |
| `cli.jac` | Argument parsing, help, the commands and their output |
| `main.jac` | The entry point |

Tests are in `test/`, one annex for each module.
