# neojac idiom journey

We make neojac's skills and docs lead a coding agent to write idiomatic Jac: graphs of nodes and
edges, walkers where traversal depth is unknown, `by` and `sem` for the model, archwire.

Each **cycle** is one docs change. Fresh agents build real apps, we read each build's log and
interview the builder about its own mistakes, change the skills or docs, then rebuild the same apps
with the old and new docs on the same night and score the code blind. The repo keeps every cycle,
including the ones that did not ship.

![Journey map](report/journey-map.png)

## Cycles

| Cycle | Question | Result | PR |
| --- | --- | --- | --- |
| [00](cycles/00-neojac-first-look) | What does an agent build on neojac at all? | two builds of a task board, before the method | none |
| [01](cycles/01-baseline-on-release) | How idiomatic is code built from the released docs? | nodes everywhere, but links kept as id lists | none |
| [02](cycles/02-typed-edges-pr281) | Do graph rules and an example get typed edges? | named edges 2 to 6-9 per build | #281 merged |
| [03](cycles/03-new-app-types) | Which apps cover web, CLI and AI agents? | Larder, Planboard, Plotkeeper | none |
| [04](cycles/04-unified-skills-pr302) | Can the skills be shorter and better at once? | scores up or level, errors down, skills 11% shorter | #302 merged |
| [05](cycles/05-docs-pages-pr307) | Do the most-read docs pages hold agents back? | E1482 6/6 to 0/4, AI tested without a model | #307 merged |
| [06](cycles/06-reserved-words-not-shipped) | Does rewording the reserved-word rule help? | no: agents rely on `check` | not shipped |
| [07](cycles/07-game-desktop-plugins) | Where do a game, a desktop app and plugins lose time? | contracts found in 3-4 calls, not 11-14 | #318 merged |
| [08](cycles/08-signin-wires-saves-pr331) | Do the skills hold for Haiku on a harder app? | E1146 4-7 to 1, sign-in mistake gone, E2373 not | #331 open |

## Layout

```text
README.md            this page
notebook.md          the running lab notebook, every round in order
builds.tsv           one row per build: round, app, docs, exit, minutes, errors, docs read
method/              how a cycle runs: the loop, the idiom rules, the interview questions
apps/<app>/          the build request each test app is given, word for word
cycles/<NN-name>/
  README.md          question, change, builds, result, lessons
  builds/<round>/<build>/   the app the agent wrote, its interview answers, its settings
  launch/            the scripts that started each round, and their logs
  notes/             audits, fix lists, PR bodies, results, blind-scoring keys
report/              journey map and the public report's source
tools/               build, interview, score and export scripts
```

## Adding a cycle

1. Run the rounds in the local working folder (`tools/run_build.sh`, `tools/interview.sh`).
2. Add a row to `CYCLES` in `tools/export_to_repo.py`: the round prefixes and the notes files.
3. Write `cycles/<NN-name>/README.md` and add the cycle to the table above.
4. Run `python3 tools/export_to_repo.py <this checkout>` and commit.

## Not in the repo

Raw agent logs (`stream.jsonl`, `transcript.jsonl`, about 1 GB) can hold API keys, so they stay in
the local working folder (`~/Work/testing-apps/idiom-experiment`), with each build's saved
session. That is what lets us interview the same builder again later. Installed packages and
binaries are left out too, and each build records which docs version it used.

The earlier jaclang skill lab that lived here is kept on the `archive/skill-lab` branch and the
`archive/skill-lab-2026-12-07` tag.
