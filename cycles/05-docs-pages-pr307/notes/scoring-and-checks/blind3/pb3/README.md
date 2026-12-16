# Planboard

A command-line project planner. It keeps a plan in one JSON file and answers questions about the chains in it: what holds an item up, what slips if an item slips, and when the whole thing can finish.

Built with neojac 0.6.11.

```sh
neojac build planboard -o dist/planboard   # the program
neojac test                                # the tests
```

## A session

```sh
planboard init Deck --start 2027-01-04
planboard add-person ann
planboard add-team crew
planboard join ann crew
planboard add-task pour 2
planboard add-task frame 3
planboard add-approval inspect ann
planboard add-milestone open
planboard assign pour ann --lead
planboard wait frame pour --gap 2 --reason "needs 2 days to cure"
planboard wait inspect frame
planboard wait open inspect
planboard holiday 2027-01-18

planboard blocked-by open        # everything before it, nearest first, with steps
planboard impact pour            # everything that moves if pour slips
planboard ready                  # open items that could start today
planboard unowned open           # the nearest open item it waits on with nobody in charge
planboard schedule               # earliest dates; * marks the longest chain
planboard schedule --if pour+3   # the same if pour took 3 more days, and how far the finish moves
planboard check                  # every problem in a hand-edited file
```

`planboard --help` lists every command, and `planboard COMMAND --help` explains one. Every command takes `--file FILE` in place of `plan.json`.

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Rules it keeps

- A task has an estimate in working days. An approval takes 1 working day and has exactly one approver. A milestone takes no time, has nobody on it, and is done as soon as everything it waits for is done. A milestone that waits for nothing therefore counts as done.
- A task has one lead at most and any number of helpers. `unowned` looks for an open task with no lead, or an approval with no approver, and passes through milestones.
- Working days are Monday to Friday, minus the plan's holidays. The first working day is the start date, or the next working day after it. An item starts on the working day after everything it waits for has finished, plus the gap. An item already done counts as finished before the start.
- Slack is how many working days an item can slip without moving the finish. Items with no slack are the longest chain.
- `wait` refuses a wait that would make a loop, and names the loop. A plan file with problems is reported by `check`. Other commands refuse to change it, and only warn when they read it. `schedule` refuses a plan whose open items loop.

## The plan file

```json
{
  "project": "Deck",
  "start": "2027-01-04",
  "holidays": ["2027-01-18"],
  "people": ["ann"],
  "teams": [{"name": "crew", "members": ["ann"]}],
  "items": [
    {"name": "pour", "kind": "task", "estimate": 2, "lead": "ann", "helpers": [], "done": false, "waits": []},
    {"name": "frame", "kind": "task", "estimate": 3, "helpers": [], "done": false,
     "waits": [{"on": "pour", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "inspect", "kind": "approval", "approver": "ann", "done": false, "waits": [{"on": "frame", "gap": 0, "reason": ""}]},
    {"name": "open", "kind": "milestone", "waits": [{"on": "inspect", "gap": 0, "reason": ""}]}
  ]
}
```

## Layout

| Module | What it owns |
|---|---|
| `plan.jac` | The plan as a graph under `root`: item, person and team nodes, and the `WaitsFor`, `Leads`, `Helps`, `Approves` and `Member` edges. Reading and writing the file. |
| `chains.jac` | Walkers over the waits: `blocked-by`, `impact`, `unowned`, `ready`, and finding loops. |
| `schedule.jac` | The working-day calendar, the forward and backward passes, and slack. |
| `check.jac` | Checks the raw JSON of a plan file and reports every problem. |
| `cli.jac`, `views.jac`, `main.jac` | The command line, the printed text, and the dispatch. |

The tests are in `test/`.
