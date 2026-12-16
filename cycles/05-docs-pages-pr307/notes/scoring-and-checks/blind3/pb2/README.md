# Planboard

A command-line project planner, written in Jac for neojac 0.6.11. It keeps a plan of work items, the people
and teams who do them, and which item waits for which, and answers questions about the chains between them.

```sh
neojac build planboard -o planboard     # the program
neojac test                             # the tests
```

## Commands

`planboard --help` lists them and `planboard COMMAND --help` explains one. Every command reads `plan.json` in
the current folder, or the file given with `--file`.

| Command | What it does |
|---|---|
| `init NAME --start YYYY-MM-DD` | start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM` | people and teams; a person can be in several teams |
| `add-task NAME --days N` | a task, estimated in working days |
| `add-approval NAME --approver PERSON` | an approval: 1 working day, exactly one approver |
| `add-milestone NAME` | a milestone: no time, nobody, done when everything it waits for is done |
| `done ITEM` | mark a task or an approval done |
| `assign ITEM PERSON [--as lead\|helper\|approver]`, `unassign ITEM PERSON` | who is on an item |
| `wait ITEM ON [--gap N] [--reason TEXT]`, `unwait ITEM ON` | ITEM cannot start until ON is finished, plus N working days |
| `items`, `people`, `teams`, `holidays` | lists, one a line |
| `show ITEM`, `person NAME`, `team NAME` | everything known about one of them |
| `blocked-by ITEM` | everything that has to finish before ITEM can start, nearest first, with steps |
| `impact ITEM` | everything that moves if ITEM slips, nearest first, with steps |
| `ready` | open items whose waits are all done |
| `unowned ITEM` | the nearest open item ITEM waits on that has no owner |
| `holiday YYYY-MM-DD [--remove]` | days that are not working days |
| `schedule [--if ITEM+N]` | earliest start and finish of every open item, the longest chain, the finish date |
| `check` | every problem in a plan file |

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.

## Choices

- **Owners.** A task's owner is its lead and an approval's owner is its approver. `unowned` and `items` use this.
  `unowned` passes through milestones and never names one, because nobody leads a milestone.
- **The schedule** counts working days from the first working day on or after the start date. An item starts
  when the latest thing it waits for has finished, plus that wait's gap. The plan does not record when an
  item was done, so items already done count as finished before the start, and their gaps still count from
  it. The longest chain is the items with no slack. Slack comes from a backward pass from the finish.
- **Bad plans.** `wait` refuses a loop at any distance and names it. `check` reports what a hand edit broke:
  - names that do not exist, values of the wrong kind, and a milestone marked done. Any of these stops every
    other command, because they can only be fixed by hand.
  - loops, an approval with no approver or with an estimate, and people on a milestone. These only bring a
    warning, so `unwait`, `assign` and `unassign` can still fix them. `schedule` refuses a plan with a loop.
  Every question walks with a record of where it has been, so a loop never makes a command hang.

## The plan file

```json
{
  "project": "Rocket",
  "start": "2027-01-04",
  "holidays": ["2027-01-08"],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "design", "kind": "task", "estimate": 3, "done": true, "lead": "ann", "helpers": ["bob"]},
    {"name": "signoff", "kind": "approval", "done": false, "approver": "bob"},
    {"name": "launch", "kind": "milestone"}
  ],
  "waits": [
    {"item": "signoff", "on": "design", "gap": 2, "reason": "needs 2 days to cure"},
    {"item": "launch", "on": "signoff"}
  ]
}
```

## Layout

`archwire.jac` wires the modules, and each module's bodies are in `impl/`:

- `plan`: the graph and the file
- `chains`: the walkers
- `workdays`: the calendar
- `schedule`: the schedule
- `checks`: the rules
- `views`: the printed text
- `main`: the command line
