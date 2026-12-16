# 03. New app types (2026-12-14)

**Question.** StudyGraph only exercises web pages. Which apps cover the rest?

**Builds.** One build each of three requests, scored on all 17 rules and interviewed:

| App | Kind | What it exercises |
| --- | --- | --- |
| Larder | web + AI | pages, accounts, recipes as a graph, AI features |
| Planboard | command line | a plan file, chains, schedule, tests |
| Plotkeeper | AI agent with tools | tools, conversations, a garden graph |

**Result.** Much more idiomatic than StudyGraph: subtypes, edges for every relationship, walkers
with seen sets. Gaps: hand-written traversals where a walker fits, scans instead of backward edge
reads, a hand-written argument parser (the docs contradict each other on argparse).

These three apps are the test set for cycles 04 to 06. Receiptbox (photos to a model, tests without
a model) was added in cycle 05.
