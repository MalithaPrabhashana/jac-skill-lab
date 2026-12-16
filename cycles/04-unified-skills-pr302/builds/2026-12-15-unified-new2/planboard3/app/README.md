# Planboard

A command-line project planner written in Jac and built with neojac 0.6.11. It keeps a plan in
one JSON file (`plan.json` in the current folder, or the file given with `--file`) and answers
questions about it: what holds an item up, what slips if an item slips, and when the project can
finish.

## Build, run and test

```sh
neojac build planboard -o planboard     # the program
./planboard --help                      # every command; ./planboard COMMAND --help for one
neojac test                             # every test module under the project
```

## Commands

| Area | Commands |
|---|---|
| The plan | `init NAME --start DATE`, `add-person`, `add-team`, `join`, `leave`, `add-task NAME --estimate N`, `add-approval NAME --approver P`, `add-milestone`, `add-holiday DATE`, `done`, `reopen`, `list items\|people\|teams\|holidays`, `show ITEM` |
| Who and what | `assign ITEM PERSON --lead\|--helper`, `unassign`, `wait ITEM ON [--gap N] [--reason TEXT]`, `unwait`, `person NAME`, `team NAME` |
| Chains | `blocked-by ITEM`, `impact ITEM`, `ready`, `unowned ITEM` |
| Schedule | `schedule`, `schedule --if ITEM+N` |
| Bad plans | `check` |

Exit status: 0 when the command worked, 1 when the plan or a name is wrong, 2 when the command
line is wrong.

## Rules the program keeps

- A task takes its estimate in working days. An approval always takes 1 working day and has one
  approver. A milestone takes no time, has nobody on it, and is done once everything it waits for
  is done, so it is never marked by hand.
- Working days are Monday to Friday, less the plan's holidays. Day 0 is the first working day on
  or after the start date. An item that waits for another with a gap of G days starts G working
  days after the other finishes. Done items hold nothing up.
- `schedule` marks with `*` the items that have no slack: the longest chain.
- `wait` refuses a wait that would make a loop and names the loop. A plan edited by hand into a
  loop still works with every command: the chain commands list each item once and say that the
  item sits in a loop, and `schedule` refuses with the loop's name. `check` lists every problem.
- A command that changes the plan refuses a file that `check` finds problems in (other than
  loops), so nothing in it is lost on saving. Commands that only read it warn and go on.

## The file

```json
{
  "project": "Rocket",
  "start": "2027-03-01",
  "holidays": ["2027-03-05"],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "frame", "kind": "task", "estimate": 4, "lead": "ann", "done": false},
    {"name": "paint", "kind": "task", "estimate": 2, "helpers": ["bob"], "done": false,
     "waits": [{"for": "frame", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "review", "kind": "approval", "approver": "bob", "done": false,
     "waits": [{"for": "paint"}]},
    {"name": "ship", "kind": "milestone", "waits": [{"for": "review"}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `model.jac` | The graph: `Item` nodes (`Task`, `Approval`, `Milestone`), `Person`, `Team`, the `WaitsFor`, `Leads`, `Helps`, `Approves` and `MemberOf` edges, and reading and writing the file |
| `workdays.jac` | The working-day calendar |
| `chains.jac` | Walkers for blocked-by, impact, unowned and loop paths; ready; finding loops |
| `timeline.jac` | The schedule: earliest dates, slack, the longest chain |
| `audit.jac` | What `check` reports |
| `cli.jac` | The parser, the help and one handler per command |
| `main.jac` | The entry point |

The tests are in `test/`, one annex per module.
