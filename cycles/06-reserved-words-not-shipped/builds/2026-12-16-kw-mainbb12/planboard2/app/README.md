# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11.

```sh
neojac build planboard -o planboard     # build
neojac test                             # run the tests
./planboard --help
```

## Example

```sh
planboard init House --start 2027-01-04
planboard add person ann
planboard add task dig --estimate 3
planboard add task pour --estimate 2
planboard add approval permit --approver ann
planboard add milestone slab
planboard wait pour --for dig --gap 2 --reason "ground settles"
planboard wait pour --for permit
planboard wait slab --for pour
planboard assign dig ann              # lead; --as helper / --as approver
planboard blocked-by slab
planboard impact dig
planboard ready
planboard unowned slab
planboard schedule --if dig+2
planboard check
```

Every command takes `--file PATH`; the default is `plan.json` in the current folder.
Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Choices

- Working days are Monday to Friday, minus the plan's holidays. An item that takes N days starts
  once each open item it waits for has finished, plus the wait's gap in working days.
  Done items are left out of the schedule and hold nothing up.
- `impact` lists the open items that would move; `blocked-by` lists every item, done or not.
- `unowned` looks for an open task with no lead, or an open approval with no approver.
- Saying `wait A --for B` again replaces its gap and reason.
- Commands that change the plan refuse a plan that `check` finds problems in, so nothing written
  by hand is dropped on saving; commands that only read still answer, with a warning.
- `schedule` refuses a plan with a loop and names the loop.

## plan.json

```json
{
  "project": "House",
  "start": "2027-01-04",
  "holidays": ["2027-01-06"],
  "people": ["ann", "bob"],
  "teams": [{"name": "build", "members": ["ann", "bob"]}],
  "items": [
    {"name": "dig", "kind": "task", "estimate": 3, "done": false,
     "lead": "ann", "helpers": ["bob"], "waits_for": []},
    {"name": "permit", "kind": "approval", "done": false, "approver": "bob", "waits_for": []},
    {"name": "pour", "kind": "task", "estimate": 2, "done": false, "lead": null, "helpers": [],
     "waits_for": [{"item": "dig", "gap": 2, "reason": "needs 2 days to cure"}, {"item": "permit"}]},
    {"name": "slab", "kind": "milestone", "waits_for": [{"item": "pour"}]}
  ]
}
```

An entry of `waits_for` may also be just the item's name.

## Layout

| Module | Owns |
|---|---|
| `model.jac` | Nodes (`Project`, `Task`, `Approval`, `Milestone`, `Person`, `Team`) and edges (`WaitsFor`, `Member`, `Works`) |
| `planfile.jac` | Reading `plan.json` into the graph, noting every problem, and writing it back |
| `chains.jac` | Walkers for blocked-by, impact, unowned; ready; loop finding and refusal |
| `schedule.jac` | The working-day calendar and the schedule (earliest dates, slack, longest chain) |
| `commands.jac` | The text each command prints |
| `main.jac` | The command line and exit statuses |

Tests are in `test/`.
