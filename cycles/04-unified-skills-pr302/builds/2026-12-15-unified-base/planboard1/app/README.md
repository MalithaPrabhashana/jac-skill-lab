# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. It keeps a plan of
work items, the people and teams who do them, and which item waits for which. Then it answers
questions about chains of waits: what holds an item up, what slips if it slips, and when the
whole project can finish.

## Build, run, test

```sh
neojac build planboard -o planboard   # the app declared in archwire.jac
./planboard --help
neojac test                           # every test module under tests/
```

neojac 0.6.11 comes from the `v0.6.11` release of jaseci-labs/neojac. In this checkout it is
`.tools/neojac`, which git ignores.

## A session

```sh
planboard init Launch --start 2027-01-04
planboard add-person ann
planboard add-team eng
planboard join ann eng
planboard add-task spec 2
planboard add-task build 3
planboard add-approval signoff ann
planboard add-milestone launch
planboard wait build spec --gap 2 --reason "needs 2 days to cure"
planboard wait signoff build
planboard wait launch signoff
planboard assign spec ann              # --as lead (default), helper or approver
planboard blocked-by launch
planboard schedule --if spec+2
planboard check
```

## Commands

| Command | What it does |
|---|---|
| `init PROJECT [--start DATE] [--force]` | Start an empty plan. Without `--start` the start date is today |
| `add-person NAME`, `add-team NAME` | Add a person or a team |
| `join PERSON TEAM`, `leave PERSON TEAM` | Put a person in a team, or take them out. A person can be in several teams |
| `add-task NAME DAYS` | A task, with an estimate in working days (1 or more) |
| `add-approval NAME APPROVER` | An approval: always 1 working day, exactly one approver, no estimate |
| `add-milestone NAME` | A milestone: no time, nobody on it, done once everything it waits for is done |
| `done ITEM`, `reopen ITEM` | Mark a task or approval done, or open again. A milestone is never marked by hand |
| `holiday DATE`, `holidays` | Add a day nobody works; list the start date and the holidays |
| `assign ITEM PERSON [--as ROLE]` | Lead (one per task) or helper (any number) on a task; approver on an approval (assigning another one replaces the first) |
| `unassign ITEM PERSON` | Take a lead or helper off a task |
| `wait ITEM BEFORE [--gap N] [--reason TEXT]` | ITEM waits for BEFORE. Saying it again replaces the gap and the reason. A wait that would make a loop is refused, and the loop is named |
| `unwait ITEM BEFORE` | Remove a wait |
| `items`, `people`, `teams` | Lists, one a line |
| `show ITEM` | Kind, size, state, who is on it, what it waits for, what waits for it (each with gap and reason) |
| `person NAME` | Their teams, and their open items with their role on each |
| `team NAME` | Its members, and how many open items each one leads |
| `blocked-by ITEM` | Everything that has to finish before ITEM can start, however far back, nearest first, with steps away |
| `impact ITEM` | Everything that moves if ITEM slips, however far forward, nearest first, with steps away |
| `ready` | Open tasks and approvals whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on, directly or not, that has no lead. It stops at the first one |
| `schedule [--if ITEM+N]` | Earliest start and finish of every open item, the finish date, and `*` on the longest chain. With `--if`, the same with N more days on ITEM, and how far the finish moves |
| `check` | Read a plan edited by hand and report every problem in it |

`--file PLAN` names the plan file. Without it, the plan is `plan.json` in the current folder.
`planboard --help` and `planboard COMMAND --help` explain the tool and each command.

Exit status: `0` when the command worked, `1` when the plan or a name is wrong (an unknown name,
a refused loop, a plan file that cannot be read, any problem `check` finds), `2` when the
command line is wrong (an unknown command or option, a missing argument, a malformed number or
date). Errors go to stderr, prefixed `planboard:`.

## Rules the planner keeps

- **Names** of items, people and teams use letters, digits, `.`, `_` and `-`. So `--if
  ITEM+N` is never ambiguous.
- **Done.** A milestone is done once everything it waits for is done. A milestone that waits
  for nothing stays open, so a new milestone does not show as reached.
- **Chains.** `blocked-by`, `impact` and `unowned` walk the waits breadth-first. Each item is
  recorded the first time it is reached, so an item reached by many paths is listed once, at
  its nearest distance. Items at the same distance are listed by name. Done items are listed too,
  marked `done`.
- **unowned** looks for an open task with no lead, or an open approval with no approver.
  Milestones never have anyone on them, so it passes over them.
- **ready** ignores gaps. A gap counts from when the item it waits for finished, and the plan
  does not record that date.
- **Schedule.** Working days are Monday to Friday, less the plan's holidays. The first working
  day on or after the start date is day 0. An item takes `estimate` days (a task), 1 day (an
  approval) or 0 days (a milestone), and starts once each open item it waits for has finished
  and that wait's gap has passed. Done items are already finished: they hold nothing up, and
  their gaps are not counted. A milestone is shown on the last working day before it is
  reached. Slack comes from a backward pass. Items with no slack are on the longest chain and
  are marked `*`. `--if` moves the finish by the difference in working days.
- **Loops.** `wait` refuses a wait that would close a loop, and names the loop. A plan edited by
  hand can still hold one. Then every command still finishes: the chain questions list each
  item once, and print a note on stderr when the item is in a loop. `schedule` exits 1 and
  names the loop, since a loop has no schedule. `check` names every loop: one for each
  tangle of items that wait on each other.
- **Plans edited by hand.** A plan whose shape is wrong is refused (exit 1) with a pointer to
  `check`: a value of the wrong type, a duplicate name, or an unknown kind. A name that refers to
  nothing is skipped when reading. Any command that would save such a plan refuses, so the
  reference is not lost without anyone noticing. `check` reports all of it, one problem a line.

## The plan file

```json
{
  "planboard": 1,
  "project": "Launch",
  "start": "2027-01-04",
  "holidays": ["2027-01-18"],
  "people": ["ann", "bo"],
  "teams": [{"name": "eng", "members": ["ann", "bo"]}],
  "items": [
    {"name": "spec", "kind": "task", "estimate": 2, "done": false, "lead": "ann", "helpers": ["bo"]},
    {"name": "build", "kind": "task", "estimate": 3, "done": false,
     "waits": [{"on": "spec", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "signoff", "kind": "approval", "done": false, "approver": "bo", "waits": [{"on": "build"}]},
    {"name": "launch", "kind": "milestone", "waits": [{"on": "signoff"}]}
  ]
}
```

## How the code is laid out

| Module | Owns |
|---|---|
| `plan.jac` | The plan as a graph: `Item` nodes (`Task`, `Approval`, `Milestone`), `Person` and `Team` nodes under a `Board`, with typed edges `WaitsFor` (gap, reason), `Leads`, `Helps`, `Approves`, `MemberOf`. It also reads and writes the JSON |
| `chains.jac` | Walkers for `blocked-by`, `impact`, `unowned` and loop paths, plus `ready` |
| `schedule.jac` | The working-day calendar, the forward and backward passes, and the longest chain |
| `checks.jac` | The check of a raw plan file. Loops are found as strongly connected parts |
| `cli.jac` | Argument parsing, help, and each command's output |
| `main.jac` | The entry point: runs a command and exits with its status |
| `tests/` | The tests `neojac test` runs: chains, schedule, checks and end-to-end commands |

Bodies live in `impl/` annexes, and the modules' imports of each other are wires in
`archwire.jac`, as neojac's project rules require.
