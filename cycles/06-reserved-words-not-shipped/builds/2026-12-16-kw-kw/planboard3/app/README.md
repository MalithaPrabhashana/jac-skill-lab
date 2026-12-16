# Planboard

A command-line project planner. It keeps a plan of work items, people and teams in one JSON file
and answers questions about chains of waiting: what holds an item up, what slips if it slips, and
when the whole thing can finish.

Built with neojac 0.6.11.

```sh
neojac build planboard -o planboard     # the program
neojac test                             # the tests
```

## Commands

| Command | What it does |
|---|---|
| `init NAME START` | Start an empty plan |
| `add-person NAME`, `add-team NAME`, `join PERSON TEAM...` | People and teams; a person can be in several teams |
| `add-task NAME -e DAYS` | A task, with an estimate in working days |
| `add-approval NAME -a PERSON` | An approval: 1 working day, exactly one approver |
| `add-milestone NAME` | A milestone: no time, nobody on it, done when what it waits for is done |
| `done ITEM` | Mark a task or approval done |
| `holiday DATE` | A weekday nobody works |
| `assign ITEM PERSON --as lead\|helper` | One lead at most, any number of helpers |
| `wait ITEM OTHER [-g DAYS] [-r REASON]` | ITEM waits for OTHER; a wait that makes a loop is refused |
| `items`, `people`, `teams` | Lists |
| `show ITEM`, `person NAME`, `team NAME` | One thing, with everything known about it |
| `blocked-by ITEM`, `impact ITEM` | Everything upstream or downstream, nearest first, with steps away |
| `ready` | Open items whose waits are all done |
| `unowned ITEM` | The nearest open item ITEM waits on that has no lead |
| `schedule [--if ITEM+N]` | Earliest dates, the longest chain (`*`), and what-ifs |
| `check` | Every problem in a hand-edited plan file |

`--file PATH` uses another plan file than `plan.json`. Exit status: 0 when it worked, 1 when the
plan or a name is wrong, 2 when the command line is wrong.

## The plan file

```json
{
  "project": "Apollo",
  "start": "2027-01-04",
  "holidays": ["2027-01-18"],
  "people": ["ann", "bob"],
  "teams": [{"name": "eng", "members": ["ann", "bob"]}],
  "items": [
    {"name": "pour", "kind": "task", "estimate": 2, "done": false, "lead": "ann", "helpers": ["bob"], "waits_for": []},
    {"name": "ok", "kind": "approval", "done": false, "approver": "bob",
     "waits_for": [{"item": "pour", "gap": 2, "reason": "needs 2 days to cure"}]},
    {"name": "open", "kind": "milestone", "waits_for": [{"item": "ok", "gap": 0}]}
  ]
}
```

## How dates are counted

Working days are Monday to Friday less the plan's holidays. Day 0 is the first working day on or
after the start date. An item that starts on day `s` and takes `n` days finishes at the end of day
`s + n - 1`; an item waiting on it with a gap `g` starts on day `s + n + g`. A milestone's date is
the day its last prerequisite finishes. Done items take no time. An item's slack is how many
working days it can slip without moving the finish; the longest chain is the items with none.

A plan with a loop has no schedule: `schedule` refuses it and names the loop. Every other command
still answers on it. A plan with any other problem is refused by every command but `check`.
