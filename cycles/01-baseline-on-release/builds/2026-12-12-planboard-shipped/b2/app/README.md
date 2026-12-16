# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.7. It keeps a plan (work
items, the people and teams who do them, and which item waits for which) and answers questions
about its chains: what holds an item up, what moves if it slips, and when the project can finish.

## Build and test

neojac is kept in `.tools/`, which git ignores. To fetch it again on an Apple silicon Mac:

```sh
mkdir -p .tools
curl -fL https://github.com/jaseci-labs/neojac/releases/download/v0.6.7/neojac-0.6.7-macos-aarch64.gz | gunzip > .tools/neojac
chmod +x .tools/neojac
```

```sh
.tools/neojac build planboard -o dist/planboard   # one executable that needs nothing else
.tools/neojac test
```

## Use

```sh
planboard init "House" --start 2026-01-05
planboard add-person Ann
planboard add-person Bob
planboard add-team Core
planboard join Ann Core
planboard add-holiday 2026-01-07

planboard add-task Dig --estimate 3
planboard add-task Frame --estimate 5
planboard add-approval Inspect --approver Bob
planboard add-milestone Shell
planboard assign Dig Ann --as lead
planboard wait Frame Dig --gap 2 --reason "needs 2 days to cure"
planboard wait Shell Frame

planboard items             # also: people, teams, holidays
planboard show Frame        # also: person Ann, team Core

planboard blocked-by Shell
planboard impact Dig
planboard ready
planboard unowned Shell
planboard schedule
planboard schedule --if Frame+3
planboard check

planboard done Dig
```

`--file PATH` uses another file than `plan.json`. `planboard COMMAND --help` explains a command.
Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## How it decides

- **Done items hold nothing up and cannot slip.** `blocked-by`, `impact` and `unowned` list open
  items only, and do not look past a done one.
- **A milestone that waits for nothing is done.** It opens once it waits for something open.
- **`unowned` looks for tasks.** An approval has its approver, and a milestone can have nobody.
- **`ready` goes by what is done.** The plan does not record when an item was finished, so where a
  gap follows a done item, `ready` says how long to leave instead of holding the item back.
- **Done items keep their planned place in the schedule.** Marking a task done does not pull what
  follows it back to the project's start date.
- **A gap is counted in whole working days between the two items.** After a finish on Thursday, a
  gap of 2 gives a start on Tuesday.
- **A milestone's date is the day the last thing it waits for finishes**, plus any gap.
- **A person has one role on a task.** Assigning them again changes it.
- **A plan with a problem is refused** by every command but `check`, with the problems listed and
  status 1, so that nothing is answered from, or written over, a plan that is wrong. `check` names
  up to 50 loops at a time.

## The plan file

```json
{
  "name": "House",
  "start": "2026-01-05",
  "holidays": ["2026-01-07"],
  "people": ["Ann", "Bob"],
  "teams": [{"name": "Core", "members": ["Ann"]}],
  "items": [
    {"name": "Dig", "kind": "task", "estimate": 3, "done": false, "lead": "Ann", "helpers": ["Bob"], "waits_for": []},
    {"name": "Inspect", "kind": "approval", "approver": "Bob", "done": false, "waits_for": []},
    {"name": "Shell", "kind": "milestone", "waits_for": [{"item": "Dig", "gap": 2, "reason": "needs to cure"}]}
  ]
}
```

There are no commands to remove or rename things, or to change an estimate: edit the file, then run
`planboard check`.

## The code

| Module | What it holds |
|---|---|
| `model` | The graph: plan, people, teams and the three kinds of item as nodes; roles, memberships and waits as edges |
| `chains` | The walkers that follow waits back and forward, and find loops |
| `schedule` | The calendar, the dates and the room to slip |
| `edit` | Changes to a plan, and what they refuse |
| `store` | Reading a plan file with all its problems, and writing it |
| `views`, `cli`, `main` | The text shown, and the command line |
| `tests/` | The tests; `tests/sketch` builds small plans for them |

Bodies are in `impl/`, as neojac's project rules ask, and `archwire.jac` states which module uses which.
