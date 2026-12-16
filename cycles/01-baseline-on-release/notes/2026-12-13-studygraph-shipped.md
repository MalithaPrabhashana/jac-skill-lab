# StudyGraph, shipped skills (neojac 0.6.7): idiom scores

Round `runs/2026-12-13-studygraph-shipped`, builds b1, b2, b3. Scored 2026-12-13 by one reader (Claude),
from `tools/evidence_app.py` counts plus reading of the data model and links. Rules are in `../rules/RULES.md`.
The request text is the cost experiment's, unchanged.

| Build | Time | Cost (build's own final report) | Turns | Own tests |
|---|---|---|---|---|
| b1 | 32 min | $8.80 | 109 | 9 blocks |
| b2 | 34 min | $8.13 | 91 | 11 blocks |
| b3 | 35 min | $8.22 | 99 | 20 blocks |

## Scores

| Rule | b1 | b2 | b3 | Evidence |
|---|---|---|---|---|
| C1 check and fmt clean | pass | not run | not run | b1: the build's own last run printed fmt 0, check 0, 9 passed. My rerun on a copy failed only for a missing Python package |
| C2 bodies in impl files | pass | pass | pass | 90 / 89 / 74 impl blocks |
| C3 real layers | pass | pass | pass | 5 layers and 4 rules / 4 and 3 / 11 and 31 |
| C4 records are `obj` | pass | pass | pass | 0 `class` |
| C6 `test` blocks | pass | pass | pass | 9 / 11 / 20; the request does not ask for tests |
| C7 jac.toml | pass | not read | not read | b1 declares npm packages and the model in jac.toml |
| G1 links are edges | pass | pass | pass | No id list on any node. b3 keeps a `note_id` inside chat citations stored on `Turn` |
| G2 named edges with data | pass | partly | pass | b1 11 named edges, 0 plain. b3 10 named, 0 plain. b2 names 2 (`FoundIn`, `Linked`, both with data) and uses plain `++>` for the 6 ownership links |
| G4 fixed hops are edge refs | pass | pass | pass | 46 / 20 / 59 edge references |
| G5 unknown depth is a walker | n/a | n/a | pass | b3 walks prerequisite chains with `walker Foundations`, with a seen set |
| AI: typed `by llm` with `sem` | pass | pass | pass | 8 functions each; 55 / 49 / 42 `sem`; 0 `json.loads` |

Not scored: finding a node by id (all three loop and compare `jid`, 6 places each; open question in the rules).
C5 and C8 were not checked on this app.

## What was read

All three were shown `modelling-with-graphs` almost in full, with 7 to 9 skills in total. In the 18 older
builds (neojac 0.6.4) 3 opened it.

## What the builds touched (audit)

Fresh session, empty memory, no CLAUDE.md, no example app read, no clone, no other build read.
b1 fetched the repo README and the first 80 lines of `abstractions/llm/openai/openai.jac`. b2 and b3 fetched
no Jac from the repo. All three called Claude Code's own `dataviz` skill once. The account's connectors were
loaded in each session and not used.

## Limits

- One scorer; b2 and b3 scored from counts and the data model, not a full read.
- The 31-item functional checklist has not been run.
- The costs are each build's own final figure and have not been reconciled with how the cost experiment measured.
