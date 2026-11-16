# Overnight run plan, 2026-11-16

Status: plan only. Nothing runs until Malitha says go.

## Goal

Find out, with numbers, how to write good Jac skills for agents. Tonight covers two
areas, graph code and byLLM, alone and together. The long-term goal is skills for the
whole Jaseci paradigm, so tonight is about learning the method, not about shipping a skill.

## The three things we do not know

| Question | How tonight tests it |
|---|---|
| Format: what should a skill look like? | Same content written two ways: rules only, and rules with a short code example each |
| Optimum point: how much should a skill say? | Score against skill length, from zero words up to today's skills, plus a "diet" version with parts removed |
| Layout: one skill or several? | One merged file against a small core plus one file per area; each area alone and both together |

One night gives hints, not proof. Each cell has about 2 runs. The report will say which
results are strong and which are only a direction.

## Who does what

```
            Overseer (Claude, the main session)
            reads runs, writes notes, writes skill versions,
            decides the next experiment
                 |  "run this"            ^  scores + transcripts
                 v                        |
            Harness scripts (fixed)
            start student, grade, count, record
                 |
                 v
            Students: fresh `claude -p` Sonnet agents, empty context, in /tmp
```

## Setup before any run

1. Download the jac 0.39.2 release binary (latest release, 2026-11-09) into
   `skills-eval/bin/` and point `config.sh` at it. `~/.local/bin/jac` is not touched.
2. Re-export today's skills from 0.39.2 with `jac guide --export`.
3. Re-validate the two existing graph tasks on 0.39.2.
4. Recheck the bare-bool edge predicate crash from 0.39.0.
5. Confirm `MockLLM` (`import from jaclang.byllm.lib { MockLLM }`) works on 0.39.2.
   byLLM work is run and graded with MockLLM, so no API key and no real model calls.
6. Block `jac guide` for students, so the skill file is the only guidance.
7. One smoke run to confirm the harness and the result copying work.

If any of these fail, the run stops there and the reason is written in the notebook.

## The process

```
0 Setup -> 1 Explore -> 2 Rank -> 3 Make tests -> 4 Improve -> 5 Final check -> 6 Report
```

### 1. Explore (32 runs)

Open jobs with no grader. Students just build things.

| Jobs | Count |
|---|---|
| Graph only (nodes, edges, walkers) | 6 |
| byLLM only (by llm functions, sem, structured output, tools) | 6 |
| Both together (a walker that calls by llm, visit by llm) | 4 |

Each job runs twice: once with no skills, once with today's skills for that area.

### 2. Rank (no runs)

A script reads every transcript and counts, per run:

- compile error and warning codes hit
- crashes at run time
- attempts before the first clean `jac check`
- turns and tokens split into reading, writing, retrying, searching

The overseer then reads the worst runs and gives each stumble a cause:

| Cause | Fix |
|---|---|
| Skill does not say it | Add a rule |
| Skill says it, student never read that part | Fix the description or routing |
| Student read it and still got it wrong | Rewrite the rule |
| Skill is wrong or stale for 0.39.2 | Correct the skill |
| Jac itself misleads (bad message, compiler bug) | Report to the jac team, not a skill fix |

Also recorded: what students get right with no help (candidates to delete from skills),
and anything that ran but did the wrong thing.

Output: `planning/findings-graph.md`, `planning/findings-byllm.md`.

### 3. Make tests (no student runs)

| Set | Tasks | Written by | Seen by overseer |
|---|---|---|---|
| Tuning | 3 graph, 3 byLLM | Overseer, from the findings | Yes |
| Held-out | 3 graph, 3 byLLM, 2 both | A separate fresh agent, from the findings | No, scores only |

Every task has a reference solution and at least one wrong solution, and must pass
`validate_task.sh` before it is used. Tasks prescribe the design (names, signatures),
because that is where weak guidance shows up as failures and not only as cost.

### 4. Improve (72 runs)

First the baselines on the tuning tasks: no skills, and today's skills (24 runs).

Then four skill versions per area, each run on that area's tuning tasks (48 runs):

| Version | What it is | Answers |
|---|---|---|
| V1 | Only the top blind spots, one line each | Is a very short skill enough? |
| V2 | V1 plus a short code example per rule | Format: do examples help? |
| V3 | The better of V1/V2 plus the next tier of findings | Optimum point: does more still help? |
| V4 | The best so far with parts removed (things students already know, rules that never mattered) | Optimum point: what can go? |

A version is kept only if its tuning score beats the one before it. Versions live in
`skills-eval/candidates/<area>/`. The jac repo's real skills are never edited.

### 5. Final check (76 runs)

On the held-out tasks, 2 runs per cell:

| Arm | Graph tasks | byLLM tasks | Both tasks |
|---|---|---|---|
| No skills | yes | yes | yes |
| Today's skills | yes | yes | yes |
| New skills, split (core + graph + byLLM) | yes | yes | yes |
| New skills, merged into one file | yes | yes | yes |
| New graph skill alone | yes | | |
| New byLLM skill alone | | yes | |

The last two rows show whether adding the second area's skill hurts the first.

### 6. Report

`planning/REPORT-2026-11-16.md`, one page first, details after:

- what students know and do not know, per area, with counts
- score against skill length
- rules only against rules with examples
- split against merged, alone against together
- the new skill files
- jac problems found (for the jac team)
- what the run could not show

## Score

Per run, from the scripts only:

1. pass or fail on the hidden tests (`jac check`, `jac run`, `jac test`)
2. number of stumbles
3. turns, cost, time

A version is "better" if it passes more, or passes the same with fewer stumbles and turns.

## Rules the overseer keeps

1. Scores come from the scripts, never from the overseer's opinion.
2. The overseer does not read the held-out tasks or their transcripts.
3. Every experiment goes in `planning/notebook.md`: the guess, the change, the result,
   kept or dropped.
4. Limits: 200 runs or 8 hours, whichever comes first, 3 runs in parallel (2 if rate
   limits appear).
5. If the harness breaks or the usage limit is hit: stop, write down where.
6. Everything stays inside `~/Work/Jaseci/skills-eval`. Nothing is committed, pushed or
   posted. No issue is filed.

## Budget

| Phase | Runs |
|---|---|
| Smoke | 1 |
| Explore | 32 |
| Baselines | 24 |
| Skill versions | 48 |
| Final check | 76 |
| Total | 181 |

About $130 of subscription usage at the pilot's cost per run, and about 5 to 6 hours.

If the budget runs short, things are cut in this order: the two "alone" arms, then V4,
then the merged arm.

## Known limits

- MockLLM checks that byLLM code is built right (signatures, types, tools, sem). It does
  not check how well a prompt works on a real model.
- The held-out tasks are written by an agent, not a person, so they share the model's
  blind spots.
- Sonnet only. A weaker model might show bigger differences.
- With `jac guide` blocked, today's essentials skill loses its routing to guide
  sections. Its arm gets the full exported skill files instead.
- About 2 runs per cell: small differences are noise.
