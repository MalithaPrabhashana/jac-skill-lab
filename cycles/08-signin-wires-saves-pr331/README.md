# 08. Sign-in, wires, a game's saves, edits after fmt --fix (2026-12-18)

**Question.** A harder web app (Tripsplit: accounts, shared trips, exact cents, settle-up, a
daily reminder) built by Opus and by Haiku, plus a Haiku game and a Haiku plugins repo. Do the
skills hold for a weaker model, and do fixes to the lines that cost calls help?

**Builds.** Round `2026-12-18-c10a` on docs c09 (6 builds), round `2026-12-18-c10b` on c10 =
c09 + the first fixes (6 valid), round `2026-12-18-c11c` on c11 = c10 + three more fixes (3).
Every valid build passes check, fmt and its own tests. 14 interviewed (six questions, then a
follow-up on the three costliest places). All 15 scored blind together (`notes/blind10-key.json`,
`notes/blind10-verdicts/`, `notes/blind10-scores.json`). Measures: `notes/2026-12-18-measures.jsonl`
from `tools/c10_measures.py`.

**What changed** (neojac PR #331, branch `docs/agent-builds-signin-wires-saves`): `sign_in_with`
takes the action itself; the hosts game page keeps its file through `pagehide` and shows the
`jac.toml` its `mount` needs; code first, then the wire, and E2018 names no wire; 120-character
docstring summaries; after `fmt --fix` edit the annex; a dom component returns once at its end.
Plus the four cycle-07 commits.

| Per build | Old docs | First fixes | All fixes |
| --- | --- | --- | --- |
| Tripsplit: check runs with E1146 | 4, 4, 5, 7 | 2, 3, 5, 4 | 1, 1 |
| Tripsplit: sign-in by action name | 1, 0, 2, 0 | 0, 0, 0, 0 | 0, 0 |
| Game: calls on keeping scores | ~45 (timer) | ~12 | 4 |
| Builds with E2017 | 4 of 6 | 3 of 6 | 2 of 3 |
| Rubric: Opus / Haiku Tripsplit / game | 94,97 / 83,81 / 81 | 89,94 / 89,78 / 81 | 92 / 69 / 62 |

E2373 did not move. The two low last-column scores are a flat archwire and a payer kept as a
string; no changed line touches either.

**Found on the way.** My own E2018 line was wrong (interview, then verified). Three round-B
builds timed out on a GitHub download at 85 KB/s; one was rebuilt with an "installed" request
(`apps/tripsplitlocal`). A store bug (`... is read where it is not held`) hit three apps; one tree
fails with the default store and builds into an empty one (`notes/issue-store-glob-sum-draft.md`).
`neojac check <file>` ignores a space's UI plugin (`notes/issue-check-file-ui-plugin-draft.md`).
Neither filed.

**Lessons.** A rule that is read is not a rule that is followed: E2017 and E2373 came back after
every builder read the line; the line only shortened recovery. Count error lines only from
`error[...]` output, never from docs text. Never filter results by "names a scratchpad path":
agents write logs there.
