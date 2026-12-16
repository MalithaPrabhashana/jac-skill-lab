# Planboard

A command-line project planner built with neojac 0.6.11. A plan holds work items, the people and teams who do them, and which item waits for which. Planboard answers questions about the chains between them.

## Build and test

```sh
neojac build planboard -o planboard --release
neojac test
```

## Commands

| Command | What it does |
|---|---|
| `init PROJECT --start YYYY-MM-DD` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams. A person can be in several teams |
| `add-task NAME --estimate DAYS`, `add-approval NAME --approver PERSON`, `add-milestone NAME` | Work items (`--title` is optional) |
| `add-holiday YYYY-MM-DD` | A day that is not a working day |
| `assign PERSON TASK --as lead\|helper` | One lead at most, any number of helpers |
| `wait ITEM OTHER [--gap DAYS] [--reason TEXT]` | ITEM waits for OTHER. A wait that would make a loop is refused, and the loop is named |
| `done ITEM` | Mark a task or an approval done. A milestone is done when everything it waits for is |
| `items`, `people`, `teams` | Lists |
| `show ITEM`, `person NAME`, `team NAME` | Everything known about one item, person or team |
| `blocked-by ITEM` | Everything that must finish before ITEM can start, nearest first |
| `impact ITEM` | Every open item that moves if ITEM slips |
| `ready` | Open tasks and approvals that could start today |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead (for an approval, no approver) |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain (`*`), slack, and the finish date. `--if` also says how far the finish moves |
| `check` | Report every problem in a plan file that was edited by hand |

Every command takes `--file PATH`; the default is `plan.json` in the current folder. `planboard --help` and `planboard COMMAND --help` explain the options.

Exit status: 0 when the command worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## How the schedule counts

- Working days are Monday to Friday, less the plan's holidays. Day 1 is the first working day on or after the start date.
- A task takes its estimate in working days, an approval 1, and a milestone none. A milestone's date is the day everything it waits for has finished.
- An item starts on the first working day after everything it waits for has finished, plus the gap in working days.
- Items that are done are left out. Slack is how many working days an item can slip without moving the finish. Items with no slack are on the longest chain.

## The plan file

```json
{
  "project": "Shed",
  "start": "2027-01-04",
  "holidays": ["2027-01-11"],
  "people": [{"name": "ann"}],
  "teams": [{"name": "crew", "members": ["ann"]}],
  "items": [
    {"name": "slab", "kind": "task", "estimate": 2, "lead": "ann", "helpers": [], "done": false, "waits_for": []},
    {"name": "permit", "kind": "approval", "approver": "ann", "done": false, "waits_for": []},
    {"name": "walls", "kind": "task", "estimate": 3, "helpers": [], "done": false,
     "waits_for": [{"item": "slab", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "finished", "kind": "milestone", "waits_for": [{"item": "walls", "gap": 0, "reason": ""}]}
  ]
}
```

A plan file that has problems can still be read: the commands that only read it print a warning and carry on. Commands that change a plan refuse until `check` passes.

## Layout

| Module | Holds |
|---|---|
| `model.jac` | The node and edge types: `Plan`, `Task`, `Approval`, `Milestone`, `Person`, `Team`, `Waits`, `Leads`, `Helps`, `Approves`, `Member` |
| `store.jac` | Loading `plan.json` into the graph under `root` (collecting problems), lookups, and saving |
| `chains.jac` | Walkers for blocked-by, impact and unowned; ready; finding loops |
| `schedule.jac` | The working-day calendar, and the forward and backward passes |
| `cli.jac` | argparse, the commands, and their output |
| `test/` | Tests of the chains, the schedule, loops, and the command line |
