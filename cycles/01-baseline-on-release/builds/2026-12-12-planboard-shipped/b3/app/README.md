# Planboard

Keeps a project plan in one JSON file and answers questions about it from the terminal: what is
holding an item up, what slips if an item slips, and when the whole thing can finish.

## Build and test

Planboard is written in Jac and built with neojac 0.6.7.

```sh
mkdir -p .neojac/bin
curl -fsSL https://github.com/jaseci-labs/neojac/releases/download/v0.6.7/neojac-0.6.7-macos-aarch64.gz \
  | gunzip > .neojac/bin/neojac && chmod +x .neojac/bin/neojac
export PATH="$PWD/.neojac/bin:$PATH" NEOJAC_STORE_DIR="$PWD/.neojac/store"

neojac build planboard -o dist/planboard
neojac test
```

`.neojac/`, `.jac/` and `dist/` are not committed.

## A short tour

```sh
planboard init "House" --start 2026-01-05
planboard add-person Ann
planboard add-task Dig --estimate 3
planboard add-task Pour --estimate 2
planboard add-approval Permit --approver Ann
planboard add-milestone Ready
planboard assign Ann Dig --as lead
planboard wait Pour Dig --gap 2 --reason "needs 2 days to cure"
planboard wait Ready Pour
planboard wait Ready Permit
planboard blocked-by Ready
planboard schedule --if Dig+3
```

`planboard --help` lists the commands and `planboard COMMAND --help` explains one. `--file PATH`
works before or after the command. Exit status: 0 when it worked, 1 when the plan or a name is
wrong, 2 when the command line is wrong.

## What the answers mean

- **Done items hold nothing up.** `blocked-by`, `impact` and `unowned` leave them out and do not look
  past them, which agrees with `ready`: an item is ready when all it waits for directly is done.
- **`unowned`** counts an approver as the one who leads an approval, and passes through milestones,
  which have nobody assigned.
- **A milestone that waits for nothing is done**, since nothing is left for it to wait for.
- **Schedule.** Items take whole working days. A gap of 2 leaves 2 working days free between a finish
  and the next start. A done item takes no more time, and neither does the gap after it. A milestone
  falls on the day the last thing it waits for is over, with its gap. "Room to slip" is how many
  working days an item can be late without moving the project's finish; the longest chain has none.
- **Changing your mind.** `assign` again changes a person's role, and `wait` again changes the gap and
  the reason. To hand over a lead, make the old lead a helper first.

## The plan file

```json
{
  "project": "House",
  "start": "2026-01-05",
  "holidays": ["2026-01-06"],
  "people": ["Ann", "Bo"],
  "teams": [{"name": "Core", "members": ["Ann"]}],
  "items": [
    {"name": "Dig", "kind": "task", "estimate": 3, "lead": "Ann", "helpers": ["Bo"], "done": false,
     "waits_for": [{"item": "Permit", "gap": 2, "reason": "posted for 2 days"}]},
    {"name": "Permit", "kind": "approval", "approver": "Bo", "done": false, "waits_for": []},
    {"name": "Ready", "kind": "milestone", "waits_for": [{"item": "Dig"}]}
  ]
}
```

`lead`, `helpers`, `done`, `waits_for`, `gap` and `reason` may be left out. After editing by hand, run
`planboard check`: it lists every problem. Of loops that share waits it names enough that every wait
in a loop is in one it names. Every other command refuses a plan with a problem, and says what it is.

## How it is laid out

| Module | What it holds |
|---|---|
| `model` | The plan as a graph: people, teams and items are nodes; roles and waits are edges |
| `edits` | Every change to a plan, with the rule it must keep |
| `chains` | Walkers over the waits: `Forward` (an item after all it waits for), `BlockedBy`, `Impact`, `Unowned`, `Route` (loops) |
| `schedule` | The working calendar, and `Scheduler`, a `Forward` walk that sets dates going in and room to slip coming out |
| `store` | The plan file: reading with every problem collected, and writing |
| `views`, `main` | The text of the answers, and the command line |
| `tests/` | The tests; `tests/samples` builds the plan most of them use |

Bodies are in `impl/`, and `archwire.jac` holds the layers and the imports between modules.
