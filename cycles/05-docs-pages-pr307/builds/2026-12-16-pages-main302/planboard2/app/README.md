# Planboard

A command-line project planner, written in Jac for neojac 0.6.11. It keeps a plan in one JSON
file and answers questions about it: what holds an item up, what slips if an item slips, and when
the project can finish.

## Build, run, test

```sh
neojac build planboard -o dist/planboard     # or: neojac run planboard -- <args>
neojac test                                  # tests are in test/
```

## Commands

`planboard --help` lists them and `planboard COMMAND --help` explains one. Every command takes
`--file PATH` (default `plan.json` in the current folder).

| Command | What it does |
|---|---|
| `init NAME --start DATE [--force]` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams; a person can be in several teams |
| `add-task NAME --estimate N` | A task takes N working days |
| `add-approval NAME --approver PERSON` | An approval takes 1 working day and has exactly one approver |
| `add-milestone NAME` | A milestone takes no time, has nobody, and is done when all it waits for is done |
| `holiday DATE` | A weekday nobody works |
| `done ITEM` | Mark a task or an approval done (never a milestone) |
| `assign ITEM PERSON --as lead\|helper\|approver`, `unassign ITEM PERSON` | Who is on what |
| `wait ITEM ON [--gap N] [--reason TEXT]`, `unwait ITEM ON` | ITEM waits for ON; a wait that makes a loop is refused, naming the loop |
| `items`, `people`, `teams` | Lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | One item, person or team in full |
| `blocked-by ITEM` | Everything that must finish before ITEM starts, nearest first, with steps |
| `impact ITEM` | Everything that moves if ITEM slips |
| `ready` | Open tasks and approvals whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on with no lead (or approver) |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain (`*`), slack, the finish date; with `--if`, how far the finish moves |
| `check` | Every problem in a hand-edited plan |

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Rules the code follows

- Working days are Monday to Friday less the plan's holidays. A start on a weekend or holiday
  begins on the next working day.
- `--gap N` means N whole working days between the item waited for finishing and the waiter
  starting.
- An item that is done counts as finished before the start date; a gap after it still counts.
- A milestone is dated the working day its last wait ends. A milestone that waits for nothing
  is done at once.
- `impact` stops at items already done, since they cannot move.
- `unowned` looks for an open task with no lead or an open approval with no approver; milestones
  need no owner.
- A plan that `check` finds problems in can still be read (with a warning), but is not changed
  until it is fixed by hand, so nothing in it is lost on save. A loop is the exception: it can be
  undone with `unwait`. `schedule` refuses a plan with a loop and names the loop.

## The plan file

```json
{
  "project": {"name": "Apollo", "start": "2027-01-04", "holidays": ["2027-01-06"]},
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "done": false,
     "lead": "ann", "helpers": ["bob"], "waits_for": []},
    {"name": "signoff", "kind": "approval", "done": false, "approver": "bob",
     "waits_for": [{"item": "design", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff", "gap": 0, "reason": ""}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `plan.jac` | The graph (nodes `Item`/`Task`/`Approval`/`Milestone`, `Person`, `Team`; edges `WaitsFor`, `Leads`, `Helps`, `Approves`, `Member`), loading with problem reports, saving |
| `chains.jac` | Walkers for blocked-by, impact and unowned; ready; loop finding |
| `schedule.jac` | The working-day calendar and the forward/backward pass |
| `cli.jac` | argparse commands and their text |
| `main.jac` | The entry point |
