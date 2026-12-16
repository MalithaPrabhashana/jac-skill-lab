# 04. Unified skills: neojac #302 (2026-12-15)

**Question.** Can the skills be shorter and lead to better code at the same time?

**Change.** One owner per rule across the skills, a "Wire the modules" section in
`starting-a-project`, missing forms added, false lines fixed, repeated text cut. 16 files, +204 -391;
the most-read skills 11% shorter.

**Builds.** Larder, Planboard, Plotkeeper, 3 builds a side, same night, blind scoring with one
scorer per app; then two apps that exercise the cut text (`cuts`).

| App | Before | With the change | Errors per build |
| --- | --- | --- | --- |
| Larder | 90, 89, 90 | 93, 97, 93 | 37 to 14 |
| Planboard | 80, 87, 93 | 93, 87, 97 | 63 to 43 |
| Plotkeeper | 90, 100, 93 | 93, 93, 97 | 44 to 35 |

**PR.** jaseci-labs/neojac#302, merged by Jason 2026-12-15 with no change requests.

**Lessons.** Look for what to merge and cut, not only what to add. Interviewing new-arm builders
mid-round caught a sentence that sent 3 of 6 into an error loop before it shipped.
