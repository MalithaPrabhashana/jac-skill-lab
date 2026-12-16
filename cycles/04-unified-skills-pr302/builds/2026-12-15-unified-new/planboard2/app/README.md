# Planboard

A command-line project planner written in Jac and built with neojac 0.6.11. It keeps a project plan in a JSON file and answers questions about it: what is holding an item up, what slips if an item slips, and when the whole thing can finish.

## Build, test, run

```sh
neojac build planboard -o dist/planboard   # the executable
neojac test                                 # every test (audit, chains, schedule, main)
neojac check main.jac                       # types and lint, quiet when clean
./dist/planboard --help
```

## A session

```sh
planboard init Rocket --start 2027-01-04
planboard add-person ann
planboard add-person cy
planboard add-team eng
planboard join ann eng
planboard add-holiday 2027-01-08
planboard add-task spec --days 2
planboard add-task pour --days 1
planboard add-task build --days 5
planboard add-approval review --approver cy
planboard add-milestone launch
planboard wait pour spec
planboard wait build pour --gap 2 --reason "needs 2 days to cure"
planboard wait review build
planboard wait launch review
planboard assign build ann --as lead
planboard blocked-by launch        # everything before launch, nearest first, with steps
planboard impact pour              # everything that moves if pour slips
planboard ready                    # open items whose waits are all done
planboard unowned launch           # nearest open item launch waits on that has no lead
planboard schedule                 # earliest dates; * marks the longest chain
planboard schedule --if build+3    # the same, as if build took 3 more days
planboard check                    # every problem in a hand-edited plan
```

Every command takes `--file PATH` (before or after the command name) to use another plan file than `./plan.json`.

## Commands

| Command | What it does |
|---|---|
| `init NAME --start DATE` | Start an empty plan. Refuses to overwrite an existing file |
| `add-person NAME`, `add-team NAME` | Add a person or a team |
| `join PERSON TEAM`, `leave PERSON TEAM` | Put a person in a team (a person can be in several), or take them out |
| `add-task NAME --days N` | A task, with an estimate in working days |
| `add-approval NAME --approver PERSON` | An approval: always 1 working day, exactly one approver, no estimate |
| `add-milestone NAME` | A milestone: no time, nobody on it, done when everything it waits for is done |
| `add-holiday DATE` | A weekday that is not a working day |
| `done ITEM` | Mark a task or an approval done (never a milestone) |
| `list items\|people\|teams` | One a line |
| `assign ITEM PERSON --as lead\|helper\|approver` | One lead at most per task, any number of helpers; `approver` replaces an approval's approver |
| `unassign ITEM PERSON` | Take a lead or a helper off a task |
| `wait ITEM BEFORE [--gap N] [--reason TEXT]` | ITEM waits for BEFORE. A wait that would make a loop is refused and the loop named |
| `unwait ITEM BEFORE` | Remove a wait (also how to repair a loop in a hand-edited plan) |
| `show ITEM` | Kind, state, people, direct waits both ways with gap and reason |
| `show-person PERSON` | Teams, and open items with the person's role on each |
| `show-team TEAM` | Members, and how many open items each one leads |
| `blocked-by ITEM`, `impact ITEM` | The whole chain back or forward, nearest first, each item once, with its distance in steps |
| `ready` | Open tasks and approvals whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on, directly or not, with no lead |
| `schedule [--if ITEM+N]` | Earliest start and finish of every open item, the longest chain, and the finish date |
| `check` | Every problem in the plan file, one a line |

Exit status: 0 when the command worked, 1 when the plan or a name is wrong (including `check` finding problems), 2 when the command line is wrong.

## Rules the program follows

- **Working days** are Monday to Friday, less the plan's holidays. The schedule starts on the first working day on or after the project's start date.
- **Durations**: a task takes its estimate, an approval 1 day, a milestone 0. A wait's gap is working days between the earlier item's finish and the later one's start.
- **Done items** are left out of the schedule and do not hold anything up; a gap after a done item no longer counts, since the plan does not record when the item was finished.
- **A milestone's date** is the day it is reached: the last working day before the items that wait on it can start.
- **Longest chain**: items whose latest start equals their earliest start (no room to slip) are marked `*`. Every other item shows how many working days of room it has.
- **Owners**: a task's owner is its lead and an approval's is its approver. Milestones have none, so `unowned` passes over them.
- **`blocked-by` and `impact`** list done items too, labelled `done`, because they are part of the chain.
- **Bad plans**: `check` reports loops (each tangle once, with a loop through it and anything else caught in it), approvals with no approver or with an estimate, milestones with people, an estimate, or marked done, tasks with no estimate, names that do not exist, duplicates and malformed entries. Other commands work on a plan with loops or misused kinds. `schedule` refuses a plan with a loop and names it. A plan with unknown names or malformed entries is refused (exit 1) until it is fixed, so that nothing is silently dropped when the file is written back.

## The plan file

```json
{
  "project": "Rocket",
  "start": "2027-01-04",
  "holidays": ["2027-01-08"],
  "people": ["ann", "cy"],
  "teams": [{"name": "eng", "members": ["ann"]}],
  "items": [
    {"name": "build", "kind": "task", "estimate": 5, "done": false,
     "lead": "ann", "helpers": [], "approver": null,
     "waits_for": [{"item": "pour", "gap": 2, "reason": "needs 2 days to cure"}]}
  ]
}
```

`kind` is `task`, `approval` or `milestone`. Items are listed in the order they were added. The file is rewritten whole, through a temporary file, after every command that changes the plan.

## Layout

| Module | Owns |
|---|---|
| `model.jac` | The graph: `Task`, `Approval` and `Milestone` nodes, `Person`, `Team`, and the `Waits`, `Leads`, `Helps`, `Approves` and `Member` edges; reading and writing the file |
| `chains.jac` | Walkers over `Waits` edges: `blocked-by`, `impact`, `unowned`, loop refusal, `ready` |
| `schedule.jac` | The working-day calendar, the forward and backward passes, slack |
| `audit.jac` | `check`: validation of the raw JSON, and loops found as strongly connected components |
| `cli.jac` | The argparse command line and its help |
| `main.jac` | One function per command, and `execute`, which maps errors to exit codes |

Bodies live in `impl/<module>.impl.jac` and tests in `<module>.test.jac`, as neojac's project lint requires. `archwire.jac` wires the modules together.
