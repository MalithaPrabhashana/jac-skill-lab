# Operator notes: testing the playbook

This experiment had two purposes: write a multifile skill, and test whether `playbook/OVERSEER.md`
lets a fresh agent run the whole loop alone. REPORT.md is the overseer's write-up, unedited. This file
is mine (the operator who wrote the playbook and watched): what I checked, what I added, what I changed.

## How the test was set up

A fresh Opus agent with no history got only this request: read playbook/OVERSEER.md and follow it;
area "multi-file Jac projects, at different complexity levels"; budget $60; experiment
2026-11-17-multifile; unattended, no git. I watched the files it wrote and did not message it.

## Result of the test

- It ran every phase alone in 91 minutes, with no rescue and no BLOCKED stop. 127 tool calls.
- It never opened `areas/multifile/heldout/` before the final batch. In its transcript, the only call
  before the final that mentions held-out tasks is the one starting the task writer (call 20 of 127);
  the final batch started at call 110.
- Its tables reproduce from the results with `lab/tables.py`, and `skills/new` is a byte-for-byte copy
  of v3, the version its selection rule picked.
- I reproduced its two main jac problems in fresh folders on the pinned 0.39.2 binary (see below).

## Extra held-out runs (batch `final-extra`, run by me after it finished)

The overseer's final had 2 runs per cell. I added 2 more per held-out task for today and new
(12 runs, $6.85), to see whether its headline holds. It holds, but smaller:

| Held-out, 4 runs per cell | Turns/run | Cost/run | Pass |
|---|---|---|---|
| none (2 runs per cell, overseer's batch only) | 44.3 | $0.84 | 6/6 |
| today (3,958 words) | 41.6 | $0.82 | 12/12 |
| new (602 words) | **22.6** | **$0.43** | 12/12 |

| Level | today, each run | new, each run | today / new |
|---|---|---|---|
| L1 | 23, 18, 11, 21 | 7, 7, 8, 7 | 2.5x |
| L2 | 82, 58, 61, 32 | 25, 24, 39, 39 | 1.8x |
| L3 | 42, 77, 32, 42 | 22, 35, 34, 24 | 1.7x |

Corrections to REPORT.md: "every new-skill run used fewer turns than every today run" is true for the
first 2 runs per cell only; with 4, one today run beats two new runs at L2 and at L3. The gap over
today's skills is 1.8x overall (not 2.5x), and it narrows as programs grow.

## Why the gap narrows at L2 and L3: the sandbox, mostly

Students may run only `jac`. Multi-file work needs folders and cleanup, so they try `mkdir`, `rm`,
`mv` and get denied:

| | Runs | Runs with denied file commands | Denied calls |
|---|---|---|---|
| all multifile runs | 86 | 65 | 210 |
| held-out, none | 6 | 6 | 29 |
| held-out, today | 12 | 11 | 34 |
| held-out, new | 12 | 7 | 17 |

The two slowest new-skill L2 runs (39 turns each) lost most of their extra turns this way, not to Jac
mistakes. In normal use agents can run `mkdir` and `rm`, so this experiment overstates the effort for
every arm, and it hits multi-file areas harder than the single-file graph and byLLM areas of 11-16.

Students also `cd` into Claude Code's own session scratch folder (`/private/tmp/claude-501/...`) and
run `jac` there; `cd <dir> && jac ...` passes the `Bash(jac:*)` rule. That folder holds no Jac docs,
so it does not leak help, but the canary does not cover it.

Decision needed (not made): allow file commands inside the run folder. `Bash(rm:*)` cannot be
limited to a path, so on this machine that is unsafe; the safe way is running students in a
container. Changing it also makes results not comparable with 2026-11-16.

## Jac problems, reproduced by me (jac 0.39.2, not filed)

1. Bare sibling import inside a package makes `jac test` skip silently: `pkg/a.jac` with
   `obj A { has n: int = 1; }`, `pkg/b.jac` with `import from a { A }` and `def make -> A { return A(); }`,
   `t.jac` with `import from pkg.b { make }` and `test "make" { assert make().n == 1; }`.
   `jac check .` passes; `jac test t.jac` prints "1 skipped" and exits 0. With `import from .a`: 1 passed.
2. `words.sort(key=lambda (w: str) -> tuple { (-_counts[w], w); })` in a graph-free module: `jac check .`
   passes, `jac run main.jac` fails with an LLVM IR error. Without `-> tuple` it prints `['a', 'b']`.
3. Found while building the grader: `jac check main.jac` reads imported modules as interfaces only and
   says "Run 'jac check' with no paths in the project root to check the whole program". In a folder
   with no jac.toml, bare `jac check` checks nothing and exits 0.

## What the test showed about the playbook

The overseer listed 10 places it was unclear or had to work around. All are fixed in this PR:

| Gap it reported | Fix |
|---|---|
| Write tool refused report files in a subagent | ground rule 9: use a bash heredoc |
| "within 10%" of what | defined against the lowest: `(turns - lowest) / lowest <= 0.10` |
| 602 words vs a 600 cap, counted how | count = tables.py Skill words column; up to 650 fine |
| a stumble seen once that failed a run was not a candidate | threshold now includes "made any run fail" |
| do baseline stumbles go into V1 | yes, said explicitly |
| diet counts over which batches | every batch so far |
| task writer's report named its wrong solutions (exam pitfalls) | writer reports counts only; `validate_task.sh --summary`; traps go to a notes file read after the final |
| no per-level table | `tables.py` prints one when task names carry `-L<n>-` |
| `wait_plan.sh` waited 540 s, tool backgrounds at about 180 s | default 170 s |
| timeline missed "requires approval" denials | added |

Not fixed: the playbook was tested once, on one area, by one overseer. The fixes above are untested.
