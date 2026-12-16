# Planboard

A command-line project planner, written in Jac for neojac 0.6.11. It keeps a plan in one JSON file
and answers questions about chains of waits: what holds an item up, what slips if it slips, and
when the project can finish.

```sh
neojac build planboard -o planboard     # the program
neojac test                             # the tests
```

## Commands

Every command takes `--file PATH` (default `plan.json` in the current folder), before or after the
command's name. `planboard --help` and `planboard COMMAND --help` explain each one.

| Area | Commands |
|---|---|
| The plan | `init NAME --start DATE [--force]`, `info`, `add-person`, `add-team`, `join PERSON TEAM`, `leave`, `add-task NAME --estimate DAYS`, `add-approval NAME --approver PERSON`, `add-milestone NAME`, `done ITEM`, `reopen ITEM`, `items`, `people`, `teams`, `add-holiday DATE`, `remove-holiday DATE` |
| Who and what | `assign ITEM PERSON [--as lead\|helper]`, `unassign`, `approver ITEM PERSON`, `wait ITEM ON [--gap DAYS] [--reason TEXT]`, `unwait ITEM ON`, `show ITEM`, `person NAME`, `team NAME` |
| Chains | `blocked-by ITEM`, `impact ITEM`, `ready`, `unowned ITEM` |
| Schedule | `schedule`, `schedule --if ITEM+N` |
| Bad plans | `check` |

Exit status: 0 when it worked, 1 when the plan or a name is wrong (and from `check` when it finds
a problem), 2 when the command line is wrong.

## The plan file

```json
{
  "project": "Garage",
  "start": "2026-01-05",
  "holidays": ["2026-01-19"],
  "people": ["ann", "bob", "cy"],
  "teams": [{"name": "build", "members": ["ann", "bob"]}],
  "items": [
    {"name": "dig", "kind": "task", "estimate": 3, "done": false, "lead": "ann", "helpers": ["bob"]},
    {"name": "permit", "kind": "approval", "done": false, "approver": "cy"},
    {"name": "pour", "kind": "task", "estimate": 2, "done": false,
     "waits": [{"for": "dig", "gap": 2, "reason": "needs 2 days to cure"}, {"for": "permit"}]},
    {"name": "slab", "kind": "milestone", "waits": [{"for": "pour"}]}
  ]
}
```

## Decisions

- **Milestones** are done when everything they wait for is done. A milestone that waits for nothing
  is therefore done.
- **Schedule.** Only open items are scheduled. Done items are taken as finished before the project
  starts, so they hold nothing up, and neither do their gaps. A task fills `estimate` working days
  from its start, and an approval fills 1. A milestone is dated at the end of the working day
  before its earliest start. The project starts on the first working day on or after `start`.
  Items marked `*` have no slack: they are the longest chain.
- **`--if ITEM+N`** adds N working days to an open item and reports how far the finish moves, in
  working days and in calendar days.
- **Chains** are walked breadth first, and an item already seen is never visited again. Each item
  is listed once, at its shortest distance, and a loop cannot make a walk run forever. Items the
  same distance away are listed in plan order.
- **`unowned`** skips milestones, which never have people. It counts an approval's approver as its
  owner. Among the nearest candidates it picks the one earliest in the plan.
- **`ready`** lists the open items whose waits are all done. It ignores gaps, because the plan
  does not record when an item was finished.
- **Assigning** a new lead replaces the old one. A person is a task's lead or one of its helpers,
  never both.
- **Bad plans.** A plan with problems can still be read, and every read command warns on standard
  error. A command that changes the plan refuses to run if saving would lose part of the file
  (an unknown name, a duplicate, a value of the wrong kind), so fix those by hand. Loops and an
  approval with no approver can be fixed with `unwait` and `approver`. `schedule` refuses a plan
  with a loop and names the loop.

## Layout

| Module | What it owns |
|---|---|
| `model` | Nodes (`Plan`, `Person`, `Team`, `Task`, `Approval`, `Milestone`), edges (`Member`, `Leads`, `Helps`, `Approves`, `Waits`) and lookups |
| `store` | Reading `plan.json` into the graph, with every problem found, and writing it back |
| `chains` | The walkers behind `blocked-by`, `impact` and `unowned`; `ready`; finding loops |
| `calendar` | Working days |
| `schedule` | The forward and backward passes: earliest dates, slack and the longest chain |
| `commands`, `reports` | The commands' text output |
| `parser` | The command line and its help |
| `main` | Runs one command and sets the exit status |

Tests are in the `*.test.jac` annexes beside each module.
