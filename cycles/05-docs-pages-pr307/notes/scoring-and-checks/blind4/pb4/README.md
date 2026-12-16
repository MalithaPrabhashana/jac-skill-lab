# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan in
one JSON file and answers questions about the chains in it: what holds an item up, what slips if
it slips, and when the whole thing can finish.

## Build and test

```sh
neojac build planboard -o planboard     # the program
neojac test                             # every module's tests
```

## Commands

Every command reads `plan.json` in the current folder, or the file given with `--file PATH`
(before or after the command). `planboard --help` and `planboard COMMAND --help` explain each.

| Command | What it does |
|---|---|
| `init NAME --start YYYY-MM-DD [--force]` | Start an empty plan |
| `add person NAME`, `add team NAME` | Add a person or a team |
| `join PERSON TEAM` | Put a person in a team (a person can be in several) |
| `add task NAME --estimate DAYS` | A task, which takes its estimate in working days |
| `add approval NAME --approver PERSON` | An approval: 1 working day, exactly one approver |
| `add milestone NAME` | A milestone: no time, nobody on it, done when its waits are done |
| `add holiday YYYY-MM-DD` | A weekday that is not a working day |
| `done ITEM` | Mark a task or an approval done (never a milestone) |
| `assign ITEM PERSON [--as lead\|helper]`, `unassign ITEM PERSON` | Who is on a task: one lead at most, any number of helpers |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]` | ITEM waits for ON; a wait that would make a loop is refused and the loop named |
| `list [items\|people\|teams]` | One a line |
| `show item\|person\|team NAME` | Everything known about one of them |
| `blocked-by ITEM` | Everything that must finish before ITEM starts, nearest first, with steps |
| `impact ITEM` | Everything that moves if ITEM slips, nearest first, with steps |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on with no lead (for an approval, no approver) |
| `schedule [--if ITEM+N]` | Earliest start and finish of each open item, the finish date, `*` on the longest chain; with `--if`, as if ITEM took N more days |
| `check` | Every problem in a plan file edited by hand, one a line |

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is
wrong. `check` exits 1 when it finds a problem. Commands that change the plan refuse a plan that
has problems; commands that only read it warn on standard error and carry on.

## How the schedule counts

Working days are Monday to Friday less the plan's holidays, from the first working day on or after
the start date. An item starts once everything it waits for has finished and each wait's gap has
passed. Done items no longer hold anything up and leave the schedule. A milestone is dated the day
the last thing it waits for finishes. An item with no slack is on the longest chain.

## The plan file

```json
{
  "project": "Rocket",
  "start": "2027-01-04",
  "holidays": ["2027-01-11"],
  "people": ["ann", "bo"],
  "teams": [{"name": "eng", "members": ["ann", "bo"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "lead": "ann", "helpers": ["bo"], "done": false},
    {"name": "build", "kind": "task", "estimate": 2, "done": false,
     "waits_for": [{"item": "design", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "signoff", "kind": "approval", "approver": "bo", "done": false},
    {"name": "launch", "kind": "milestone", "waits_for": [{"item": "build"}, {"item": "signoff"}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `plan.jac` | The graph (`Plan`, `Person`, `Team`, `Task`, `Approval`, `Milestone` nodes; `Member`, `Leads`, `Helps`, `Approves`, `Waits` edges) and the JSON file |
| `chains.jac` | Breadth-first walkers for blocked-by, impact and unowned; ready; loops |
| `schedule.jac` | The calendar and the forward and backward passes |
| `check.jac` | Problems in a plan file as written |
| `views.jac` | The text each command prints |
| `main.jac` | The command line |

Each module's bodies are in `impl/`, and its tests in `<module>.test.jac`.
