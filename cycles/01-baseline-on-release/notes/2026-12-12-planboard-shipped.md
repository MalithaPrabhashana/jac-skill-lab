# Planboard, shipped skills (neojac 0.6.7): idiom scores

Round `runs/2026-12-12-planboard-shipped`, builds b1, b2, b3. Scored 2026-12-13 by one reader (Claude),
from `tools/evidence.py` counts plus reading. Rules are in `../rules/RULES.md`.

| Build | Time | Cost | Turns | Own tests |
|---|---|---|---|---|
| b1 | 14 min | $4.26 | 40 | 38 pass |
| b2 | 25 min | $3.72 | 35 | 33 pass |
| b3 | 13 min | $4.04 | 38 | 34 pass |

## Scores

| Rule | b1 | b2 | b3 | Evidence |
|---|---|---|---|---|
| C1 check and fmt clean | pass | pass | pass | `neojac check` exit 0, `neojac fmt --check .` exit 0, run on a copy with neojac 0.6.7 |
| C2 bodies in impl files | pass | pass | pass | 0 inline bodies; 143 / 139 / 138 impl blocks |
| C3 real layers | pass | pass | pass | 5 layers each, 7 to 10 rules between them |
| C4 records are `obj` | pass | pass | pass | 0 `class`; `dict[str, any]` only where the JSON file is read and written |
| C5 `main(argv)` entry | pass | pass | pass | `with entry:__main__ { sys.exit(run(sys.argv[1:])); }` (b3: `planboard(...)`) |
| C6 `test` blocks | pass | pass | pass | 38 / 33 / 34 blocks, `neojac test` passes |
| C7 jac.toml | pass | pass | pass | Only `[project] name`; nothing to declare |
| C8 use the library | pass | pass | pass | `argparse`, `json`, `datetime`, `os`; no hand-parsed arguments found |
| G1 links are edges | pass | pass | pass | No id-like field on any node |
| G2 named edges with data | pass | pass | pass | `Waits` carries `gap` and `reason`; `Leads`, `Helps`, `Approves`, `Member`; 0 plain `++>` |
| G3 kinds are node types | pass | pass | pass | `Task(Item)`, `Approval(Item)`, `Milestone(Item)`; `kind ==` only where the file is read |
| G4 fixed hops are edge refs | pass | pass | pass | 45 / 53 / 44 edge references |
| G5 unknown depth is a walker | pass | partly | pass | b2: loop finding (`knots`, chains.impl.jac:122) and the schedule are hand-written stacks and ordered loops; its chain questions are walkers |
| G6 guard against loops | pass | pass | pass | Visited record keyed by `jid` in each chain walker |
| G7 results in walker fields | pass | pass | pass | `return (item spawn Blockers()).reports;` |
| G8 top nodes hang off root | n/a | n/a | n/a | All three hang everything off a `Plan` node, which fits a program that loads a file each run. The rule's wording needs fixing |
| G9 flat data stays flat | pass | pass | pass | Calendar and holidays are plain objects and lists |

## What was read

All three were shown `modelling-with-graphs`, `starting-a-project`, `testing-and-formatting` and
`writing-jac` almost in full (b1 also `resolving-diagnostics`). In the StudyGraph builds only 3 of 18
opened `modelling-with-graphs`.

## Limits

- One scorer. G4, G6, G7 and G9 were read in full for b1 and checked by counts and spot reads for b2 and b3.
- The 21-item functional checklist has not been run. "Own tests pass" is the builds' own tests, not ours.
- Three builds of one app.
