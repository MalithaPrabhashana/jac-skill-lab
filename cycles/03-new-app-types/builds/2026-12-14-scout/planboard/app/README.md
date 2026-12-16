# Planboard

A command-line project planner, written in Jac and built with neojac 0.6.11. A plan holds
work items, the people and teams who do them, and which item waits for which. Planboard
answers questions about the chains: what holds an item up, what moves if it slips, and
when the whole plan can finish.

## Build, run, test

```sh
neojac build planboard -o dist/planboard --release   # the program
neojac run planboard -- --help                       # or build and run in one step
neojac test                                          # every test
```

## Commands

```text
planboard init PROJECT --start YYYY-MM-DD [--force]
planboard add person|team NAME
planboard add task NAME --estimate DAYS
planboard add approval NAME --approver PERSON
planboard add milestone NAME
planboard join|leave PERSON TEAM
planboard holiday YYYY-MM-DD
planboard estimate TASK DAYS
planboard done|reopen ITEM
planboard assign TASK PERSON --lead|--helper
planboard assign APPROVAL PERSON [--approver]
planboard unassign TASK PERSON
planboard wait ITEM BEFORE [--gap DAYS] [--reason TEXT]
planboard unwait ITEM BEFORE
planboard list [items|people|teams|holidays]
planboard show NAME | show item|person|team NAME
planboard blocked-by ITEM
planboard impact ITEM
planboard ready
planboard unowned ITEM
planboard schedule [--if ITEM+N]
planboard check
```

Every command takes `--file PLAN` (default `plan.json` in the current folder), and
`planboard COMMAND --help` explains it. The exit status is 0 when the command worked, 1 when
the plan or a name is wrong, and 2 when the command line is wrong.

## How the plan is kept

The plan file is JSON:

```json
{
  "project": "Garden shed",
  "start": "2027-03-01",
  "holidays": ["2027-03-05"],
  "people": ["ana", "ben", "chi"],
  "teams": [{"name": "build", "members": ["ana", "ben"]}],
  "items": [
    {"name": "permit", "kind": "approval", "done": false, "approver": "chi"},
    {"name": "frame", "kind": "task", "done": false, "estimate": 3,
     "lead": "ben", "helpers": ["ana"]},
    {"name": "handover", "kind": "milestone"}
  ],
  "waits": [
    {"item": "frame", "for": "permit", "gap": 2, "reason": "concrete needs 2 days to cure"}
  ]
}
```

In memory the plan is a graph. Items are `Task`, `Approval` and `Milestone` nodes, people
and teams are nodes, and `WaitsFor`, `Leads`, `Helps`, `Approves` and `Member` are typed edges.
`blocked-by`, `impact` and `unowned` are breadth-first walkers over `WaitsFor` edges. Each
records the items it has reached, so an item is listed once, at its nearest distance, however
many paths lead to it, and a walk around a loop ends.

## Rules worth knowing

- A name is used once in a plan, whether it names an item, a person or a team.
- A milestone is done when everything it waits for is done. A milestone that waits for
  nothing is done.
- An approval's approver is its owner: `unowned` treats it as the approval's lead, and so
  does the count of open items a team member leads. Milestones have nobody by design, so
  `unowned` passes over them and looks further back.
- Working days are Monday to Friday, less the plan's holidays. Day 0 is the first working
  day on or after the start date. A task of N days takes N working days. An approval takes 1.
  A wait with a gap of G lets the item start G working days after the earlier item finishes.
  A milestone falls on the day the last thing it waits for finishes.
- The schedule covers open items only. A done item has finished and holds nothing up, gap
  included.
- SLACK is how many working days an item can slip before the project finish moves. Items
  with no slack are on the longest chain and are marked `*`.
- `impact` lists the open items that move. `blocked-by` lists everything, done or not.
- A wait that would make a loop is refused, and the loop is named by its shortest way
  round. Saying a wait again replaces its gap and reason.
- `check` reports every problem it finds in a file edited by hand: loops, approvals with no
  approver or with an estimate, milestones with people or marked done, tasks without
  estimates, names that do not exist, names used twice, unknown fields, and values of the
  wrong type.
- The other read-only commands still answer on a plan with problems, with a warning. A
  command that changes the plan refuses while the file holds something it could not read,
  such as a name that does not exist, so that saving cannot drop it. A loop can be read,
  so `unwait` can break one. `schedule` refuses a plan with a loop and names the loop.
