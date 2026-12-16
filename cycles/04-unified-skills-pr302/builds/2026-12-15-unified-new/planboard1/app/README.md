# Planboard

A command-line project planner, written in Jac and built with
[neojac](https://github.com/jaseci-labs/neojac) 0.6.11. It keeps a plan of work items, the people
and teams who do them, and which item waits for which, and answers questions about the chains:
what holds an item up, what slips if it slips, and when the whole thing can finish.

## Build and test

```sh
neojac build planboard -o planboard   # the program, ./planboard
neojac test                           # every test under test/
```

`.tools/neojac` is the 0.6.11 binary used to build it. It is ignored by git: fetch it again with
`gh release download v0.6.11 -R jaseci-labs/neojac -p 'neojac-0.6.11-macos-aarch64.gz'`.

## Use

```sh
planboard init Apollo --start 2027-01-04
planboard add person ann
planboard add team eng
planboard join ann eng
planboard add task design --estimate 3 --title "Design the API"
planboard add task build --estimate 5
planboard add approval signoff --approver ann
planboard add milestone launch
planboard add holiday 2027-01-11
planboard assign design ann --as lead
planboard wait build design --gap 2 --reason "needs 2 days to cure"
planboard wait signoff build
planboard wait launch signoff

planboard show build          # an item, a person or a team
planboard blocked-by launch   # everything upstream, nearest first
planboard impact design       # everything downstream
planboard ready               # open items whose waits are all done
planboard unowned launch      # nearest open item upstream with no lead
planboard schedule            # dates, slack, the longest chain (*)
planboard schedule --if design+2
planboard check               # every problem in a hand-edited plan
```

`planboard --help` lists every command, and `planboard COMMAND --help` explains one. Every
command takes `--file PATH`, which defaults to `plan.json` in the current folder.

The exit status is 0 when it worked, 1 when the plan or a name is wrong, and 2 when the command
line is wrong.

## Rules it keeps

- A task has an estimate in working days. An approval always takes 1 working day and has exactly
  one approver. A milestone takes no time, has nobody assigned, and is done as soon as everything
  it waits for is done. It is never marked done by hand.
- A task has one lead at most and any number of helpers.
- Working days are Monday to Friday, less the plan's holidays. A start date on a weekend begins
  on the next working day.
- In the schedule, an item that waits for another starts on the working day after that one
  finishes, plus the gap. A done item holds nothing up. A milestone's date is the day the last
  thing it waits for finishes, plus any gap.
- A wait that would make a loop is refused, and the loop is named. A plan file edited by hand
  can still hold loops. `check` names each one, `schedule` refuses to run and names one, and every
  other command still answers and never hangs.
- A plan file with problems that writing it back would lose, such as names that do not exist, is
  never changed. Fix it by hand, guided by `check`.

## The plan file

```json
{
  "planboard": 1,
  "project": "Apollo",
  "start": "2027-01-04",
  "holidays": ["2027-01-11"],
  "people": [{"name": "ann"}],
  "teams": [{"name": "eng", "members": ["ann"]}],
  "items": [
    {"name": "design", "kind": "task", "title": "Design the API", "estimate": 3,
     "done": false, "lead": "ann", "helpers": []},
    {"name": "build", "kind": "task", "estimate": 5, "done": false,
     "waits_for": [{"item": "design", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "signoff", "kind": "approval", "approver": "ann", "done": false,
     "waits_for": [{"item": "build"}]},
    {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff"}]}
  ]
}
```

Names are unique across items, people and teams. In `waits_for` an entry may also be a bare item
name.

## Layout

| Module | What it owns |
|---|---|
| `model` | Node and edge types (`Task`, `Approval`, `Milestone`, `Person`, `Team`, `WaitsFor`, ...) and lookups |
| `store` | Reading `plan.json` into the graph under `root`, and writing it back |
| `edit` | Changes: adding things, assigning, waits, done |
| `chains` | The `Reach` and `Unowned` walkers, ready, loop finding |
| `workdays` | The working-day calendar |
| `schedule` | Forward and backward passes, slack, the longest chain |
| `checks` | Every problem `check` reports |
| `views` | The text each command prints |
| `cli` | argparse, dispatch and exit status |
| `main` | The entry point |

`archwire.jac` wires the modules together. Bodies live in `impl/`, and tests in `test/`.
