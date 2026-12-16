# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11.

```sh
neojac build planboard -o planboard     # the program
neojac test                             # the tests
```

## Commands

Every command takes `--file FILE` (default `plan.json` in the current folder) and has its own `--help`.

| Command | What it does |
|---|---|
| `init NAME --start YYYY-MM-DD` | start an empty plan |
| `add person NAME`, `add team NAME` | add people and teams |
| `add task NAME --days N` | a task with an estimate in working days |
| `add approval NAME --approver PERSON` | an approval: always 1 working day, one approver |
| `add milestone NAME` | takes no time, nobody assigned, done when everything it waits for is done |
| `add holiday DAY`, `remove-holiday DAY` | the calendar: Monday to Friday minus holidays |
| `join PERSON TEAM`, `leave PERSON TEAM` | team membership (a person can be in several) |
| `assign PERSON TASK [--role lead\|helper]`, `unassign PERSON TASK` | one lead at most, any number of helpers |
| `wait ITEM FOR [--gap N] [--reason TEXT]`, `unwait ITEM FOR` | ITEM cannot start until FOR is done; a loop is refused and named |
| `done ITEM`, `reopen ITEM`, `estimate TASK N` | progress and re-estimates; a milestone is never marked by hand |
| `list items\|people\|teams\|holidays` | one a line |
| `show item\|person\|team NAME` | everything known about one thing |
| `blocked-by ITEM` | everything that has to finish first, nearest first, with steps away |
| `impact ITEM` | everything (still open) that moves if ITEM slips |
| `ready` | open tasks and approvals whose waits are all done |
| `unowned ITEM` | the nearest open item ITEM waits on with no lead (for an approval: no approver) |
| `schedule [--if ITEM+N]` | earliest dates, the finish date, the longest chain marked `*` |
| `check` | every problem in a hand-edited plan file |

Exit status: 0 when it worked, 1 when the plan or a name is wrong (or `check` found problems),
2 when the command line is wrong.

## Rules this planner follows

- Working days are counted from the first working day on or after the start date.
- A gap of N after FOR means N working days between FOR's finish and ITEM's start.
- Done items are behind us: they hold nothing up in the schedule, and their gaps are taken as past.
- A milestone that waits for nothing counts as done.
- A plan with a loop has no schedule; every other command still answers, lists each item once,
  and says when the item asked about is in a loop.
- A plan file with problems can be read (with a warning) but not changed until it is fixed;
  loops are the exception, so that `unwait` can break one.

## The plan file

```json
{
  "project": "Shed",
  "start": "2027-01-04",
  "holidays": ["2027-01-06"],
  "people": ["ann", "cy"],
  "teams": [{"name": "build", "members": ["ann"]}],
  "items": [
    {"name": "pour", "kind": "task", "estimate": 1, "lead": "ann", "helpers": [], "done": false, "waits_for": []},
    {"name": "frame", "kind": "task", "estimate": 2, "done": false,
     "waits_for": [{"item": "pour", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "inspect", "kind": "approval", "approver": "cy", "done": false, "waits_for": [{"item": "frame"}]},
    {"name": "finished", "kind": "milestone", "waits_for": [{"item": "inspect"}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `model.jac` | the graph: Project, Person, Team and Item nodes (Task, Approval, Milestone), and their edges |
| `store.jac` | reading `plan.json` into the graph, noting problems, and writing it back |
| `chains.jac` | walkers over waits: blocked-by, impact, unowned, ready, loop finding |
| `schedule.jac` | the working-day calendar and the schedule |
| `main.jac` | the command line |
