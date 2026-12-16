# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan in
one JSON file and answers questions about it: what holds an item up, what slips if an item slips,
and when the project can finish.

## Build, run, test

```sh
neojac build planboard -o dist/planboard   # the program
neojac run planboard -- items              # or build and run in one step
neojac test                                # every test under test/
```

## Commands

Every command takes `--file PATH` (default `plan.json` in the current folder), and
`planboard COMMAND --help` explains it.

| Command | What it does |
|---|---|
| `init NAME --start YYYY-MM-DD [--force]` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | People and teams; a person can be in several teams |
| `add-task NAME DAYS` | A task with an estimate in working days |
| `add-approval NAME APPROVER` | An approval: 1 working day, exactly one approver |
| `add-milestone NAME` | A milestone: no time, nobody on it, done when what it waits for is done |
| `done ITEM` | Mark a task or approval done (never a milestone) |
| `holiday YYYY-MM-DD` | A day nobody works |
| `items`, `people`, `teams` | Lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | One item, person or team in full |
| `assign ITEM PERSON [--as lead\|helper\|approver]` | Lead (one at most; a new one replaces the old), helpers, or an approval's approver |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]` | ITEM cannot start until ON is finished; refused if it would make a loop |
| `blocked-by ITEM` | Everything that must finish first, however far back, nearest first, with steps |
| `impact ITEM` | Everything that moves if ITEM slips, however far forward |
| `ready` | Open tasks and approvals whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates of every open item, the finish date, the longest chain |
| `check` | Every problem in a hand-edited plan file |

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is
wrong.

## Rules the program follows

- **Owner.** A task's owner is its lead; an approval's is its approver. `unowned` and a team's
  "leads N open items" count both. Milestones never have an owner: `unowned` passes through them.
- **Chains** are breadth-first walks, so they list nearest first, never list an item twice, and
  end on a plan with a loop.
- **Calendar.** Working days are Monday to Friday minus holidays, counted from the first working
  day on or after the start date. An item starts on the first working day after everything it
  waits for has finished plus the gap, in working days. A milestone's date is the day the last of
  its waits finishes.
- **Done items** are not scheduled; they count as finished before the project starts, and a gap
  after one still applies.
- **Longest chain.** Items marked `*` in `schedule` have no slack: any slip moves the finish.
- **Bad plans.** `check` exits 1 if it finds anything. Commands that change the plan refuse while
  the file has problems, so nothing in it is silently dropped; commands that only read it warn on
  standard error and carry on with what they can read. `schedule` refuses a plan with a loop and
  names the loop.

## The plan file

```json
{
  "project": "Rocket",
  "start": "2027-01-04",
  "holidays": ["2027-01-18"],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "pour", "kind": "task", "estimate": 2, "done": false, "lead": "ann", "helpers": ["bob"]},
    {"name": "paint", "kind": "task", "estimate": 1, "done": false,
     "waits_for": [{"item": "pour", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "signoff", "kind": "approval", "done": false, "approver": "bob",
     "waits_for": [{"item": "paint"}]},
    {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff"}]}
  ]
}
```

## Layout

| Module | Owns |
|---|---|
| `plan.jac` | The graph (Item, Task, Approval, Milestone, Person, Team; WaitsFor, Leads, Helps, Approves, Member edges), reading and writing the file |
| `chains.jac` | Walkers for blocked-by, impact and unowned; ready; loop finding |
| `sched.jac` | The calendar and the schedule |
| `check.jac` | Checking a hand-edited file |
| `main.jac` | The command line |

Bodies are in `impl/`, tests in `test/`, and `archwire.jac` wires the modules.
