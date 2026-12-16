# 05. The docs pages agents read most: neojac #307 (2026-12-16)

**Question.** After #302 the skills were in good shape. Do the four most-read docs pages hold
agents back?

**Change.** The 48 KB model page split into three (by-and-sem 20 KB, llm 19 KB, by-answerers 16 KB):
an agent's tool output stops at about 30 KB. Layers and wiring pages lead with the common case. A
new section on testing AI code with a stand-in for the model, and `dyn By` shown in a working
example. Four lines that were false on 0.6.11 fixed. 26 files.

**Builds.** 42 builds in four rounds (21 on main, 21 with the change), 26 builder interviews, and a
new app, Receiptbox, built from the gaps the interviews found.

| | main | with the change |
| --- | --- | --- |
| Receipt-reader builds that hit E1482 | 6 of 6 | 0 of 4 |
| Final builds that tested the AI chat without a model | 1 of 2 | 2 of 2 |
| Blind idiom score, rounds 1 and 3 | 94, 95 | 95, 94 |

**PR.** jaseci-labs/neojac#307, ready for review. Every new example re-run on 0.6.11
(`notes/scoring-and-checks/exv`). Six compiler issues are listed in the PR, not worked around.

**Lessons.** Idiom scores stay level once the skills are good; the change shows in what builders
do. `neojac docs --check` does not run examples, so run them yourself.
