# Findings: byLLM area (explore phase, jac 0.39.2, Sonnet)

12 runs: 6 open byLLM jobs x {none, today-byllm}, plus 8 mixed runs (graph + byLLM).

## Effort

| Arm | Pass | Turns/run | Cost/run | Failed checks/run | `jac guide` attempts |
|---|---|---|---|---|---|
| none | 6/6 | 44.3 | $0.79 | 0.5 | 7 |
| today-byllm (1,845 words) | 6/6 | 9.7 | $0.19 | 0.0 | 3 |
| mixed, none | 4/4 | 49.0 | $0.83 | 1.0 | 13 |
| mixed, today-both (5,086 words) | 4/4 | 24.2 | $0.50 | 0.2 | 3 |

byLLM is an **API-knowledge** area, not a syntax area: students without skills almost never failed
`jac check`, yet used 4.6x the turns. The turns went into discovering the API.

## How students without skills found out

5 of 6 no-skill byLLM students wrote throwaway Jac programs that use Python's `inspect` and `open()` to
print byLLM's own source code and README, then read them (for example `inspect.getfile(MockLLM)`
then reading `README.md` next to it). One spent 30 turns on this before writing main.jac. They also
tried `pip show`, `python3 -c "import jaclang"` and `jac guide` (all blocked).

What they were looking for:

| Unknown | Covered by today's skill? |
|---|---|
| MockLLM constructor and how outputs are consumed | Yes |
| How a mock fakes a tool call (`MockToolCall`) | Yes, one line |
| `sem` syntax for functions, params, fields; multi-line `sem` | Function/field yes; `sem X = ( "a" "b" );` fails (E0001), not mentioned |
| `conversation=` / `system_prompt=` for multi-turn | Yes |
| Which exception means "could not convert" (`OutputConversionError`) | Yes |

## What students with skills still got wrong

Almost nothing at compile level (0 failed checks in 6 runs). The cost that remains is reading the skill.
One W1037 (explicit `any`) in each arm.

## Other

- One no-skill student hit "root persists across runs" in a mixed job, same as graph.
- The mixed area's remaining skilled stumbles are graph ones (Optional narrowing before an edge connect).
