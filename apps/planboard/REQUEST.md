# Planboard: the build request

Draft 1, 2026-12-12. For review. Not used for any build yet.

The same text is used for every build. Only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Planboard, a command-line project planner, using neojac. https://github.com/jaseci-labs/neojac | Download the neojac <version> binary (release v<version>, not a newer one) and build it here: <folder> |

The text never says how to model the data or how to traverse it. It does not use the words
node, edge, walker, graph, object-spatial or idiomatic. What each feature is there to exercise is
in COVERAGE.md, which the building agent never sees.

## Text

```
{FIRST_LINE}

What it does:
Planboard keeps a project plan and answers questions about it from the terminal. A plan has work items, the people and teams who do them, and which item has to wait for which. The questions that matter are about chains: what is holding an item up, what slips if an item slips, and when the whole thing can finish.

Features:

1. The plan
   - `planboard init` starts an empty plan with a project name and a start date
   - Add people and teams, and put people in teams (a person can be in several)
   - Add work items. There are three kinds:
     - a task has an estimate in working days
     - an approval always takes 1 working day, has exactly one approver, and has no estimate
     - a milestone takes no time, has nobody assigned, and counts as done as soon as everything it waits for is done
   - Mark a task or an approval as done; a milestone can never be marked by hand
   - List items, people and teams; show one item with everything known about it

2. Who and what
   - Assign a person to a task as lead or as helper (one lead at most, any number of helpers)
   - Say that one item waits for another, with an optional gap in working days and an optional reason ("needs 2 days to cure")
   - Show an item: what it waits for directly, what waits for it directly (each with gap and reason), and who is on it
   - Show a person: their teams, and their open items with their role on each
   - Show a team: its members and how many open items each one leads

3. Chains
   - `blocked-by ITEM`: everything that has to finish before ITEM can start, however far back, nearest first, each with how many steps away it is
   - `impact ITEM`: everything that moves if ITEM slips, however far forward
   - `ready`: the open items that could start today, because everything they wait for is done
   - `unowned ITEM`: the nearest item that ITEM waits on, directly or not, that is open and has no lead. Stop at the first one found
   - A plan can have many items waiting on the same item, and many paths between two items. Never list an item twice

4. Schedule
   - Working days are Monday to Friday, minus the holidays added to the plan
   - `schedule`: the earliest start and finish date of every open item, given the project start date, the estimates, the gaps and the calendar, and the date the project finishes
   - Mark the items on the longest chain, the ones with no room to slip
   - `schedule --if ITEM+N`: the same, as if ITEM took N more working days, and how many days the project finish moves

5. Bad plans
   - Refuse a wait that would make a loop (A waits for B, B waits for A, at any distance), and name the loop
   - `check`: read a plan file that someone edited by hand and report every problem: loops, approvals with no approver or with an estimate, milestones with people, names that do not exist
   - No command may hang or crash on a plan that has a loop

Rules:
- The plan is one JSON file, `plan.json` in the current folder, or the file given with `--file`. You choose its layout
- Every command prints plain text a person can read, one item a line where it is a list
- Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is wrong
- `planboard --help` and `planboard COMMAND --help` explain themselves
- The project has tests that `neojac test` runs, covering at least the chain questions, the schedule and the loop cases

Build it step by step, in this order, and make sure each step works before moving on:
1. The plan: items, people, teams
2. Who and what
3. Chains
4. Schedule
5. Bad plans, and the tests

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```
