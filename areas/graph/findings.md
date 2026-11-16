# Findings: graph area (explore phase, jac 0.39.2, Sonnet)

12 runs: 6 open graph jobs x {none, today-graph}. Full tables: `tables/explore-rank.md` (in the experiment folder), snippets: `tables/explore-error-snippets.md`.

## Effort

| Arm | Pass | Turns/run | Cost/run | Failed checks/run | Checks to first clean | `jac guide` attempts |
|---|---|---|---|---|---|---|
| none | 6/6 | 40.8 | $0.81 | 2.0 | 2.2 | 13 |
| today-graph (3,727 words) | 6/6 | 17.0 | $0.33 | 0.5 | 1.3 | 3 |

Every run finished working code. Skills cut turns 2.4x and cost 2.5x. Graph is a **syntax** area:
the no-skill cost is mostly compile-fix loops.

## What students without skills got wrong (runs out of 6)

| Stumble | Example | Runs (none / skills) | Cause |
|---|---|---|---|
| Edge declared without endpoints | `edge Follows {}` -> E2086 | 3 / 0 | Model's prior is pre-0.39 Jac; skill covers it |
| Old or invented traversal syntax | `[here-->:Follows:-->(\`?User)]`, `visit [-->(\`?Task)]` | 2 / 0 | Old Jac syntax in model's training data |
| Reserved words as names | `walker = BuildFeed();`, `for root, dirs, files in ...` | 2 / 0 | Not told |
| Bare generic types | `has visited: list = [];` -> E1036 | 1 / 1 | Not stressed in skills |
| Python-style typed lambda | `lambda p: Post -> int { ... }` | 1 / 0 | Not told |
| `visit` with a non-node | `visit(t.name)` -> E1094 | 1 / 0 | Model of walkers wrong |
| `with root entry` (lowercase) | E1116 | 1 / 0 | Not told |
| Graph persists between `jac run` calls | Second run showed duplicate nodes; 4 attempts to delete `.jac/` | 1 / 0 (+1 skilled noticed) | Not told; surprising behaviour |

## What students with skills still got wrong

| Stumble | Example | Cause |
|---|---|---|
| Optional field used before narrowing | `has ticket: Ticket \| None`, then `here +>:E:+> self.ticket` -> E1136/E1099 | Skill does not show the narrowing pattern |
| Invented edge-object API | `e.target.name` on an edge -> E1030 | Skill does not say how to get an edge's ends |
| Calling a no-arg function without `()` | `len(find_cycle)` -> E1053 | Slip, not knowledge |
| Bare `dict` | `visited: dict` -> E1036 | Same as above |

## Noise in both arms (not worth a skill rule yet)

- W1051 "type could not be resolved" (4 none, 3 skills) and W3037 "unnecessary -> None" (3 / 4): warnings only.

## Jac problems (for the jac team, not skill fixes)

- Bare-bool edge predicate `[a ->:E:active:->]` passes `jac check`, then `jac run` segfaults (signal 11)
  in jc_compile. Still present on 0.39.2. Not hit tonight, but the check recommends this form (W2075 on 0.39.0).
- Diagnostics tell the reader to run `jac guide ...`, so every student that cannot reach guides wastes turns.
