# 02. Typed edges: neojac #281 (2026-12-14)

**Question.** Will graph rules and a worked example in `building-an-app` get agents to link data
with named edges instead of id lists?

**Change.** Graph rules and an example with named edges in `building-an-app`, a stale-read bullet in
`apps/components.md` (later dropped at Jason's request: it taught around a compiler bug), a
`fmt --fix` note.

**Builds.** StudyGraph on 0.6.11 in arms `a` (released) to `e` (versions of the fix), plus a
command-line round (`cli`).

| | released docs | with the change | neutral example |
| --- | --- | --- | --- |
| Named edge types per build | 2, 2, 2 | 6, 9, 6 | 7, 7, 7 (control 1) |

The neutral example (authors and books, not the app's own subject) showed the gain comes from the
rules, not from copying the example.

**PR.** jaseci-labs/neojac#281, merged by Jason 2026-12-14. A follow-up, #291, was closed as
superseded by #302.

**Lessons.** Examples move agents more than rules. Never teach a workaround for a compiler bug.
