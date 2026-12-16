# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan in
`plan.json` (or the file given with `--file PATH`) and answers questions about its chains of waits.

```sh
neojac build planboard -o dist/planboard --release
neojac test
```

## Commands

| Command | What it does |
|---|---|
| `init NAME --start YYYY-MM-DD [--force]` | Start an empty plan |
| `holiday YYYY-MM-DD` | Add a holiday |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams |
| `add-task NAME DAYS`, `add-approval NAME --approver PERSON`, `add-milestone NAME` | Work items |
| `done ITEM` | Mark a task or approval done (milestones are done when what they wait for is) |
| `items`, `people`, `teams` | Lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | Everything known about one |
| `assign PERSON ITEM --lead\|--helper`, `unassign PERSON ITEM` | Who is on a task |
| `wait ITEM BEFORE [--gap DAYS] [--reason TEXT]`, `unwait ITEM BEFORE` | ITEM waits for BEFORE; a wait that makes a loop is refused, and the loop named |
| `blocked-by ITEM`, `impact ITEM` | Everything behind / ahead of ITEM, nearest first, with steps |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open task ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates of every open item, the finish date, `*` on the longest chain |
| `check` | Every problem in a hand-edited plan |

Exit status: 0 when it worked, 1 when the plan or a name is wrong (or `check` found problems),
2 when the command line is wrong.

## Rules it keeps

- Working days are Monday to Friday minus the plan's holidays; a start date on a weekend or
  holiday begins on the next working day.
- A wait's gap counts working days between the earlier item's finish and the later one's start.
- Done items leave the schedule and hold nothing up; the gap after a done item is not counted,
  as the plan does not record when it was done.
- An approval's approver counts as its owner, so `unowned` looks for tasks with no lead;
  milestones need no owner.
- A milestone with nothing to wait for counts as done.
- Commands other than `check` refuse a plan with problems other than loops; with a loop, every
  command still answers, and `schedule` says which loop stops it.

## plan.json

```json
{
  "project": "House",
  "start": "2027-01-04",
  "holidays": ["2027-01-06"],
  "people": ["ann", "dee"],
  "teams": {"build": ["ann"]},
  "items": [
    {"name": "found", "kind": "task", "estimate": 3, "lead": "ann", "helpers": [], "done": false, "waits": []},
    {"name": "inspect", "kind": "approval", "approver": "dee", "done": false,
     "waits": [{"on": "found", "gap": 2, "reason": "concrete cures"}]},
    {"name": "shell", "kind": "milestone", "waits": [{"on": "inspect"}]}
  ]
}
```
