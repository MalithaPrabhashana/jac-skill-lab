# 01. Baseline on the released docs (2026-12-12 to 12-13)

**Question.** How idiomatic is the code agents write from the docs as released?

**Builds.** Planboard (command line) and StudyGraph (web + AI) on the released docs of neojac 0.6.7,
plus a StudyGraph round with the large pages split (`studygraph-split`). Six StudyGraph builders were
interviewed with the six standard questions.

**Result.** Nodes everywhere, typed `by llm` with `sem` everywhere, but links between data were
kept as id lists in most builds, and no named edges. The interviews found wrong or missing docs:
a stale read after assigning page state, a model name the API refuses, examples that fail the
project's own lint, rules buried deep in a 48 KB page.

**Lessons.** Scoring alone stalled; interviewing the builder about its own lines is what found the
causes. The split-pages round had no control arm, so it could not be read (notebook sections 1 to 6).
