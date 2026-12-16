# Planboard: what each part is there to exercise

The building agent never sees this file. Rule numbers are from `../../rules/RULES.md`.

| Part of the request | Rule it exercises | What an idiomatic build would likely do | What a Python-habit build would likely do |
|---|---|---|---|
| A command-line program, exit statuses, `--help` | C5, C8 | `main(argv) -> int` from `with entry:__main__`, `argparse` | Logic in `with entry`, hand-parsed arguments |
| Several concerns: plan, questions, schedule, file, command line | C2, C3 | A few modules in real layers, bodies in impl files | One module, or `layer all { *; }` |
| Tests asked for | C6 | `test "..."` blocks | A shell script that runs commands |
| No packages, no model | C7 | A small `jac.toml` | Does not apply much; checks nothing extra is added |
| People in teams, people on tasks, items waiting for items | G1 | Edges | `member_ids`, `waits_for: list[str]` on items |
| Role on an assignment; gap and reason on a wait | G2 | Named edges with fields | Plain links plus a side dict keyed by a pair of ids |
| Three kinds of item with different rules | G3 | Three node types under one base | One item with `kind: str` and `if kind == ...` |
| Show an item, a person, a team | G4 | Edge references with filters | Loops over every item comparing ids |
| `blocked-by`, `impact`, `ready` | G5, G7 | Walkers, results in fields | A hand-written queue or recursion |
| `unowned`, stop at the first found | G5 | A walker that disengages | A loop with `break` |
| Milestone done when what it waits for is done; `schedule` | G5 | Work done after the things an item waits for, in order | Recursion with a memo dict |
| Many paths, never list twice; loops must not hang | G6 | A seen set of ids | Same idea by hand, or a hang |
| Find an item, person or team by name | G8 | Query from `root` | A `glob` dict by name |
| Holidays, working-day arithmetic, the plan file, printing | G9 | Plain lists, `datetime`, `json` | Same. A fail here is nodes for holidays or for output rows |

## Limits of this app

- The plan is read from a file on every run, so the graph is built in memory each time. That is
  the same shape as trailwalker. It does not exercise a graph kept by a server.
- A build can pass every functional check with dicts and recursion. That is the point: the
  functional checklist and the idiom score are separate.
- The request asks for tests in words. That is deliberate (C6 would otherwise mostly be "does not
  apply"), but it means C6 here measures how tests are written, not whether an agent writes them unasked.
- `schedule` is the hardest part. If builds fail it often, it should be simplified before it
  distorts the idiom scores.
