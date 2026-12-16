# Planboard

A command-line project planner. Planboard keeps a project plan (work items, the people and
teams who do them, and which item waits for which) and answers questions about it: what is
holding an item up, what slips if an item slips, and when the whole thing can finish.

Written in Jac and built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Build, run, test

```sh
neojac build planboard -o planboard     # a native executable
./planboard --help

neojac run planboard -- --help          # or build and run in one step

neojac test                             # every test under test/
```

## A short session

```sh
planboard init House --start 2027-01-04
planboard add-person ann
planboard add-team crew
planboard join ann crew
planboard add-task plaster --estimate 3
planboard add-task paint --estimate 2
planboard add-approval inspect --approver ann
planboard add-milestone handover
planboard assign plaster ann --as lead
planboard wait paint plaster --gap 2 --reason "needs 2 days to cure"
planboard wait inspect paint
planboard wait handover inspect
planboard holiday 2027-01-15 --name "site closed"

planboard blocked-by handover
planboard schedule
planboard schedule --if plaster+2
planboard check
```

## Commands

| Command | What it does |
|---|---|
| `init PROJECT --start DATE` | Start an empty plan. Refuses to replace one that is there |
| `add-person NAME`, `add-team NAME` | Add a person, a team |
| `join PERSON TEAM` | Put a person in a team (a person can be in several) |
| `add-task NAME --estimate DAYS` | A task, with an estimate in working days |
| `add-approval NAME --approver PERSON` | An approval: always 1 working day, exactly one approver |
| `add-milestone NAME` | A milestone: no time, nobody on it |
| `done ITEM` | Mark a task or an approval done (never a milestone) |
| `assign ITEM PERSON --as lead\|helper\|approver` | Put a person on an item |
| `wait ITEM ON [--gap DAYS] [--reason TEXT]` | ITEM cannot start until ON is finished, plus the gap |
| `holiday DATE [--name TEXT]`, `holidays` | Add or list holidays |
| `items`, `people`, `teams` | List them |
| `show ITEM`, `person NAME`, `team NAME` | Everything known about one of them |
| `blocked-by ITEM` | Everything that must finish before ITEM can start, nearest first |
| `impact ITEM` | Everything that moves if ITEM slips, nearest first |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain, the finish date |
| `check` | Every problem in a plan file, such as one edited by hand |

Every command takes `--file PATH` (before or after the command name); the default is
`plan.json` in the current folder. `planboard COMMAND --help` explains one command.

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is
wrong.

## Rules Planboard follows

- **Approvers.** An approval's approver plays the part of its lead. `unowned` treats an
  approval with no approver as unowned. `team` counts the approvals a member approves among the
  open items they lead.
- **Milestones** are done as soon as everything they wait for is done, so a milestone that waits
  for nothing is already reached. `unowned` passes over milestones, because nobody can be on one.
- **Distances.** `blocked-by` and `impact` give each item's shortest number of steps away. Each
  item is listed once, however many paths lead to it.
- **Working days** are Monday to Friday, less the plan's holidays. Work starts on the first
  working day on or after the project's start date.
- **Schedule.** Only open items are scheduled. A done item counts as finished before the project
  starts, so neither it nor a gap after it holds anything up. A task of N days runs N working
  days. A gap of G days leaves G working days between finishing one item and starting the next.
  A milestone is shown on the day the last thing it waits for finishes (plus any gap). Slack is
  how many working days an item can slip without moving the finish. Items with slack 0 are
  marked `*`: they are the longest chain.
- **`--if ITEM+N`** needs N of at least 1 and an open item. A milestone may be slipped too, as if
  it took N days.
- **Bad plans.** `wait` refuses a wait that would close a loop, and names the loop. When a plan
  file has problems, commands that only read it still answer, with a warning on standard error.
  Commands that would change it refuse until the file is fixed, and `schedule` refuses a plan
  with a loop. `check` lists every problem and exits 1 when there is any.

## The plan file

```json
{
  "project": "House",
  "start": "2027-01-04",
  "holidays": [{"date": "2027-01-15", "name": "site closed"}],
  "people": ["ann", "bo"],
  "teams": [{"name": "crew", "members": ["ann", "bo"]}],
  "items": [
    {"name": "plaster", "kind": "task", "estimate": 3, "lead": "ann", "helpers": ["bo"], "done": false},
    {"name": "inspect", "kind": "approval", "approver": "ann", "done": false},
    {"name": "handover", "kind": "milestone"}
  ],
  "waits": [
    {"item": "paint", "on": "plaster", "gap": 2, "reason": "needs 2 days to cure"}
  ]
}
```

`"item"` waits for `"on"`. Names are case-sensitive. Item names are unique among items, people's
among people, and teams' among teams.

## How the code is laid out

| Module | Holds |
|---|---|
| `model` | The plan as a graph: `Plan`, `Person`, `Team`, the item kinds as node types (`Task`, `Approval`, `Milestone`), and the edges `Member`, `Leads`, `Helps`, `Approves` and `WaitsFor` |
| `store` | Reading `plan.json` into the graph, collecting every problem rather than stopping at the first, and writing it back |
| `chains` | Walkers along `WaitsFor`: blockers, dependents, the nearest unowned item, ready items, and loops |
| `workdays` | The working-day calendar |
| `schedule` | Earliest and latest dates over the open items, and the slack that marks the longest chain |
| `commands` | What each command does and the text it prints |
| `cli` | The argparse command line, which command runs, and the exit status |
| `main` | The program's entry |

Bodies live in `impl/<module>.impl.jac`, and tests in `test/<module>.test.jac`.
