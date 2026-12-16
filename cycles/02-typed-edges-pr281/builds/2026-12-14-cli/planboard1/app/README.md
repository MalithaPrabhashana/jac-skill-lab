# Planboard

A command-line project planner. A plan holds work items, the people and teams who do them, and
which item waits for which. Planboard answers the questions about chains: what holds an item up,
what moves if it slips, what can start now, and when the whole thing can finish.

Written in Jac and built with [neojac](https://github.com/jaseci-labs/neojac) 0.6.11.

## Build and test

```sh
neojac build planboard -o planboard    # the program, ./planboard
neojac test                            # every module's tests
```

## A session

```sh
planboard init Apollo --start 2027-01-04
planboard add-person ann
planboard add-team eng
planboard join ann eng
planboard add-task spec --estimate 2 --lead ann
planboard add-task build --estimate 5
planboard add-approval review --approver ann
planboard add-milestone launch
planboard wait build spec --gap 2 --reason "needs 2 days to cure"
planboard wait review build
planboard wait launch review

planboard blocked-by launch      # everything before launch, nearest first, with steps
planboard impact spec            # everything that moves if spec slips
planboard ready                  # open items that could start today
planboard unowned launch         # the nearest open item launch waits on with no lead
planboard schedule               # dates, the longest chain (*), slack, the finish
planboard schedule --if build+3  # the same, as if build took 3 more days
planboard check                  # every problem in a hand-edited plan
```

`planboard --help` lists every command; `planboard COMMAND --help` explains one.

Every command takes `--file PATH`; without it the plan is `plan.json` in the current folder.
Exit status: 0 when the command worked, 1 when the plan or a name is wrong, 2 when the command
line is wrong.

## The plan file

```json
{
  "project": "Apollo",
  "start": "2027-01-04",
  "holidays": ["2027-01-18"],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "spec", "kind": "task", "estimate": 2, "done": false, "lead": "ann", "helpers": ["bob"]},
    {"name": "review", "kind": "approval", "done": false, "approver": "bob"},
    {"name": "launch", "kind": "milestone"}
  ],
  "waits": [
    {"item": "review", "waits_for": "spec", "gap": 2, "reason": "needs 2 days to cure"}
  ]
}
```

`gap` and `reason` are optional. Dates are `YYYY-MM-DD`.

## How it decides

- **Working days** are Monday to Friday, minus the plan's holidays. Day 0 is the first working day
  on or after the start date. An item of length L that starts on day s works days s to s+L-1;
  something that waits for it with a gap of g starts on day s+L+g at the earliest.
- **Done items are behind us.** The plan does not record when an item was finished, so in the
  schedule what waits for a done item waits for nothing more (its gap included).
- **Milestones** take no time and are shown on the last day of what they wait for (plus any gap).
  A milestone is done as soon as everything it waits for is done, so one that waits for nothing
  counts as done.
- **The longest chain** is every open item with no slack: if any of them slips, the finish moves.
  Slack is how many working days an item can slip before the finish moves.
- **Chains** list each item once, at its nearest distance, sorted by steps and then by name;
  `blocked-by` and `impact` include done items and mark them.
- **`unowned`** looks back breadth-first and stops at the first open task with no lead (or open
  approval with no approver). It passes over milestones, which never have anyone.
- **Loops.** A wait that would close a loop is refused, naming the loop. A hand-edited file can
  still hold loops: `check` names each one by a shortest cycle through its first item by name,
  and lists any other items caught up in it. `schedule` refuses a looped plan. Every other
  command still answers, because each walk keeps a record of what it has seen.
- **Bad plans.** Commands that change the plan refuse to save over a file with problems, so a save
  can never drop what the loader could not place. Commands that only read it answer, with a
  warning on standard error that names the number of problems.

## Layout

| Module | What it owns |
|---|---|
| `plan.jac` | The graph: `Plan`, `Task`/`Approval`/`Milestone`, `Person`, `Team` nodes; `Waits`, `Leads`, `Helps`, `Approves`, `Member` edges; reading and writing the JSON file |
| `chains.jac` | Walkers for `blocked-by`, `impact`, `unowned`; `ready`; finding loops |
| `schedule.jac` | The working-day calendar and the forward and backward passes |
| `main.jac` | The command line: parsing, help, each command's output, exit status |

Bodies live in `impl/<module>.impl.jac`; tests in `<module>.test.jac`.
