# Record: the build, interview, fix, rebuild method (2026-12-13 to 12-14)

Kept so the report can be written from it. Every number here points to a file in this folder.
Section 8 is filled in as the test builds finish.

## 1. Why the method changed

- Four days of "build 3, change something, build 3, compare" ended in "cannot tell" each time.
  Two builds of the same request differ more than one skill or docs change moves them.
- 2026-12-13: three StudyGraph builds with the shipped 0.6.7 docs cost $8.13 to $8.80 and wrote
  9, 11 and 20 test blocks. Three builds the next day with seven big pages split cost $11.93 to
  $12.59 and wrote 0, 0 and 0. They behaved differently from their first commands, before
  reading any split page, so the split could not be blamed or cleared.
- Malitha's idea (12-13 evening): the build agent knows where it struggled. Reopen its session
  after the build and interview it. The main agent holds the idiom rules, judges the code, and
  asks the builder where each pattern came from.

## 2. The method

1. BUILD: a fresh Claude Code session (Opus 5.5, effort medium) builds the app from the request,
   with only neojac's skills and docs. `tools/run_build.sh`.
2. INTERVIEW: the same session is reopened as a copy (`--resume <id> --fork-session`), so the
   build record is untouched. `tools/interview.sh`.
   - Part 1, the same for every build: six questions, one per problem type
     (`tools/interview-six-questions.txt`): wrong, missing, examples, unclear, hard to find,
     partial reads. Each item must name the command or error and the skill or docs line.
   - Part 2, per build: for each idiom rule the code breaks, "was this rule in anything opened,
     and which opened example shows the pattern used". Asked as a review of the material.
   - Part 3 (not run yet): usage record, which sections of each opened skill were used.
3. SCORE: the main agent checks the code against the idiom rules (`rules/RULES.md`,
   `tools/evidence_app.py`).
4. EDIT: fix what repeats across builds. Reviewed by a person before anything ships.
5. REBUILD and re-interview: same request, edited skills and docs, same day as a control arm.
6. COMPARE specific mistakes (yes or no per build), not overall scores.
7. PR only with the evidence.

Problem types and who finds them:

| Type | Found by |
|---|---|
| Wrong, missing, unclear, hard to find, partial reads, source of each pattern | The builder, in the interview |
| Not reached (a skill never opened), not followed (rule read, code breaks it) | The main agent, from the log and the code score; then the builder traces it |

## 3. What does not work

- "What did you think when you saw this skill in the list" was refused by the model's own
  safeguard as a request for its internal reasoning (flag `reasoning_extraction`). Not worked
  around. Questions must ask what happened and what the material says, not what it was thinking.
- Naming the skills and patterns in the question (first attempt) only confirmed what the main
  agent already knew. Open questions about events found new things.
- Two of six builders spent all 25 turns searching their own saved records and gave no answer.
  A second message ("write up what you have") got the answers. The question now says: answer
  from the session as you have it, at most 5 commands.
- The builder does not report what it never noticed. The id list in one build came from the code
  score, not from the six questions.
- One build's answers were checked item by item against its log: 13 of 16 confirmed, 2 not found
  as worded, 1 quote not confirmed, none contradicted.

## 4. Cost of an interview

- Reopening a session reloads the whole build history: about $2.10 to $2.90 per StudyGraph
  session, about $1.20 to $1.80 per Planboard session. A second question soon after costs
  cents.
- Spent on interviews so far: about $15 for six StudyGraph six-question interviews, about $6 for
  two exploratory rounds, about $5 for three Planboard interviews, about $6 for two idiom
  follow-ups, about $0.5 for the builder's review of the fixes.

## 5. Findings from the six StudyGraph builders (neojac 0.6.7)

Files: `runs/2026-12-13-studygraph-{shipped,split}/b*/interview-six.txt`, and
`runs/2026-12-13-studygraph-split/b{1,3}/interview-idiom.txt`,
`runs/2026-12-13-studygraph-split/b2/interview/turn*.jsonl`.

| Finding | Builds | Type |
|---|---|---|
| A read of page state right after assigning it gives the old value; `apps/components.md` does not say so | 4 of 6 (shipped b1, b3; split b2, b3) | Unclear |
| OpenAI model: docs and the plugin default name `gpt-5-mini`, which the API answers 404 "deprecated"; no page says which exist | 3 of 6 (shipped b1 missing names, shipped b2 and split b2 copied it and failed) | Wrong and missing |
| Pages read in slices (`head`, `sed`, `grep`) or cut by the tool | 5 of 6, 12 to 21 pages each | Partial reads |
| Examples copied from `apps/index` or the pages skill fail the project's own lint (W3055, body belongs in an impl) | 2 of 6 (split b1, b3) | Wrong |
| `sem` for a shared enum written in another module (E2198); rule at line 968 of a 48 KB page, not in the skill | 2 of 6 (shipped b1, b3) | Hard to find |
| The AI skill covers only Anthropic (key name, setup); OpenAI setup found by search | 2 of 6 (split b1, b2) | Hard to find |
| `except ... as e` where `e` is already a local (E1453); not in `writing-jac`'s mistakes table | 2 of 6 (split b2, b3); also seen in shipped b2's log | Missing |
| Reserved words as names (E0013) | 2 of 6 (shipped b2, b3) | Not followed |
| A clean `check --space` then a failing build (`include` wire passes on an npm import) | 1 of 6 (split b2) | Wrong |
| `Part` and `PartKind` cannot be imported from `stdjac` | 1 of 6 (shipped b1) | Unclear |
| An element ref is `JsNull`, not `None`, at `can with exit` | 1 of 6 (shipped b2) | Missing |
| `re` not available in a browser space | 1 of 6 (shipped b3) | Missing |
| Internal compiler error on the default build after a clean check | 1 of 6 (shipped b3) | Tool |

Where the data model came from (question 3), against the idiom score:

| Builds | Based the data model on | Named edge types | Id list on a node |
|---|---|---|---|
| shipped b1, b3 | `modelling-with-graphs` | 11, 10 | no |
| shipped b2 | `apps/files`, `apps/data`, part of the graph skill | 2 | no |
| split b1 | `language/edges`, `language/edge-references`, `apps/data` | 7 | no |
| split b2 | `building-an-app` step 2, `apps/data`, `language/edge-references` | 1 | yes (`Concept.source_ids`) |
| split b3 | `apps/data`, `start/primer`, `language/edges` | 1 | no |

Idiom follow-up (split b2, in its words): plain `++>` links came from `here ++> Note(...)` in
`building-an-app` and `root ++> Task(...)` in `language-models-and-agents`; "`source_ids` was my
own choice, not something the docs showed"; two skills it opened say to write tests and it wrote
none; "an edge type per relationship" and "kinds are types, not a `kind` field" are stated only
in `modelling-with-graphs`, which it did not open.

## 6. Findings from the three Planboard builders (CLI app, neojac 0.6.7)

Files: `runs/2026-12-12-planboard-shipped/b*/interview-six.txt`.

| Finding | Builds | Type |
|---|---|---|
| The built program is `dist/<app>-<platform>`; all three ran `dist/planboard` and failed | 3 of 3 | Missing / unclear (`neojac help build`, `starting-a-project`) |
| `NEOJAC_TEST_DIR` is the same directory every run and keeps its files; the skill reads as a fresh one | 2 of 3 | Unclear |
| A name only a test annex uses: E2346 says add a wire, then E1146 rejects the wire | 1 of 3 reported (b1); b3 built a separate layer for tests | Tool and missing |
| No per-test time limit; a looping test ran over 10 minutes | 1 of 3 | Missing / tool |
| `print` does not follow `contextlib.redirect_stdout` | 1 of 3 | Missing |
| `has` is reserved and not in the reserved-word lists | 1 of 3 | Missing |
| A node type as a generic bound (E1168); `list[Team]` where `list[Named]` is expected | 1 of 3 | Unclear / missing |
| Unused wired names (E1146), reserved words (E0013): "my own fault, the docs covered it" | 2 of 3 | Not followed |

Two of three Planboard builders answered "Wrong: none". The CLI path of the skills is in better
shape than the web path.

## 7. The fixes drafted (branch `docs/skills-gaps-from-agent-builds`, on neojac main at 0.6.11)

Diff: `scores/fix-v1-on-0.6.11.diff`. Six files, 79 lines added, 1 changed. Local only until the
results are in.

| # | File | Change | Evidence |
|---|---|---|---|
| 1 | `skills/building-an-app` | Pointer to `modelling-with-graphs` made a full sentence; after step 2, the three modelling rules and a small program with two named edges; "correct result" now lists `neojac test` | Data models built from this skill's `here ++> Note` example had 1 named edge; 0 of 3 split builds wrote tests |
| 2 | `skills/language-models-and-agents` | Where a `sem` is written (E2198); another provider through `[llm] plugin = "openai"`, its key, set `model` yourself; two mistakes rows | E2198 in 2 of 6; OpenAI setup searched for in 2 of 6; 404 in 2 of 6 |
| 3 | `apps/components.md` | Under `react`, a read after an assignment in the same function gives the value as last shown, with the fix | 4 of 6 |
| 4 | `language/by-and-sem.md` | A retired model answers 404 as `ByError`; set `model` to one the provider lists | 3 of 6 |
| 5 | `skills/writing-jac` | E1453 row in the mistakes table | 2 of 6 |
| 6 | `skills/pages-and-components` | The steps and page examples write bodies inline; run `fmt --fix .` before `check` | 2 of 6 |

Checks made on the fixes:

- The new program in `building-an-app` compiles with neojac 0.6.11 (`check` exit 0) and prints
  exactly the output block shown.
- E1453 reproduced with a loop variable on 0.6.11.
- The state rule was checked in compiled JavaScript on 0.6.11: under `react` the handler reads
  `count$.current`, the value of the last render, after calling the setter. Under `dom` state is
  a signal and the read is fresh, so the sentence is scoped to `react`.
- `neojac docs --check` passes. Note: it checks coverage and dead links only. It does not run
  examples (breaking an example's output on purpose still passed), so examples were run by hand.
- A builder (split b2) reviewed the diff against its own build: no change disagreed with what it
  saw except one clause ("nothing has to be looked up by an id"), which was reworded. It listed
  what the diff leaves untouched: the plugin's default model still names `gpt-5-mini` (a code
  default in `abstractions/llm/openai/model.jac:35`, left for Jason), callback props typed `any`,
  the `include` wire that breaks the bundle, how an endpoint finds a node from an id a page sends.

Not in this change, kept for later: the page split (`docs/v1-split`, cuts 13 to 1 on 0.6.7), the
Planboard fixes (artifact name, test directory), the tool problems.

## 8. Test of the fixes (neojac 0.6.11, 2026-12-14)

Design: six StudyGraph builds on the same night, same request, both arms given their docs the
same way (`NEOJAC_CARRIED`), in two waves of three with the arms mixed.

- Arm a: docs exactly as released in 0.6.11 (`carried/a`, byte-identical to the release's own).
- Arm b: the same with the six fixed files (`carried/b`).

Results (code and logs; the interviews of these six are in each build's `interview-six.txt`):

| Build | Docs | Named edge types | Plain `++>` | Typed connects | Graph skill opened | `kind` string fields on nodes or edges | Test blocks | W3055 lines | E1453 | Cost | Min |
|---|---|---|---|---|---|---|---|---|---|---|---|
| a/b1 | released | 2 | 8 | 3 | no | 4 | 0 | 12 | 2 | $15.61 | 40 |
| a/b2 | released | 2 | 7 | 3 | no | 3 | 0 | 12 | 1 | $15.29 | 37 |
| a/b3 | released | 2 | 8 | 3 | no | 3 | 5 | 16 | 0 | $14.94 | 46 |
| b/b1 | fixes | 6 | 2 | 7 | yes | 3 | 0 | 10 | 1 | $13.89 | 34 |
| b/b2 | fixes | 9 | 2 | 15 | no | 4 | 0 | 0 | 0 | $15.60 | 41 |
| b/b3 | fixes | 6 | 2 | 8 | no | 3 | 0 | 0 | 1 | $15.21 | 44 |

Edge declarations:

- a/b1: `Mentions: Note --> Concept`, `Relates: Concept --> Concept`
- a/b2: `Covers: Note --> Concept`, `Relation: Concept --> Concept`
- a/b3: `Relates: Concept --> Concept`, `FoundIn: Concept --> Note`
- b/b1: `HasNote`, `HasChat`, `HasQuiz`, `HasConcept` (all from `Course`), `FromNote: Concept --> Note`, `Relates`
- b/b2: `Holds: Course --> Note`, `Covers: Course --> Concept`, `Teaches: Note --> Concept`, `Took`, `Asks`, `Tests`, `Said`, `Sums`, `Relates`
- b/b3: `Holds: Course --> Note`, `Covers: Course --> Concept`, `Teaches: Note --> Concept`, `Link`, `Took`, `Talks`

What the test shows:

- Improved, all three fixed builds above all three released builds, no overlap: named edge types
  (6, 9, 6 against 2, 2, 2), typed connects (7, 15, 8 against 3, 3, 3), plain links (2, 2, 2
  against 8, 7, 8). The released builds give an edge type only to note-to-concept and
  concept-to-concept and keep every "course has X" link plain. The fixed builds give each
  relationship its own edge. Two of the three fixed builds did this without opening
  `modelling-with-graphs`, and two reuse the names of the new example (`Holds`, `Teaches`), so
  the rules and example now in `building-an-app` are what carried it.
- Partly: the W3055 flood on the first check, 12, 12, 16 lines against 10, 0, 0.
- No effect: test blocks (0, 0, 5 released; 0, 0, 0 fixed), so the line added to "correct
  result" did nothing. `kind` string fields are unchanged (3 or 4 in every build), so "a node
  type per kind" was not taken up. E1453 was still hit in 2 of 3 on each side: the builders fix
  it from the message, a table row does not prevent it.
- Could not be tested here: the retired model (all six builds picked a working model up front on
  0.6.11) and E2198 (none hit it).
- Cost: $15.28 average released, $14.90 average fixed. No penalty. Builds on 0.6.11 cost more
  than on 0.6.7 ($8 to $12) in both arms.
- No id list on a node in any of the six, so that item cannot be compared.

Limits: three builds an arm, one app, one night, one model. The idiom counts are from the code
(`tools/evidence_app.py`), not from a judge of behaviour. The 31 functional checks were not run
on these six; each build reports its five steps working.


## 9. Interviews of the six 0.6.11 builders, and the PR (2026-12-14, about 04:30 to 05:10)

### Interviews

All six sessions were reopened with the six questions. Files: `runs/2026-12-14-studygraph-{a,b}/b*/interview-six.txt`.
Interview cost (total minus build cost): a: $1.01, $1.12, $0.95; b: $0.86, $1.26, $1.05. Total $6.25.

Main limit found: in all six, the context had been compacted during the build (0.6.11 builds are longer).
The builder only remembers steps 4 and 5 in detail; for steps 1 to 3 it has a summary with errors and fixes
but not which page or line each came from. So on long builds the interview is weak for the early part,
which is where the data model is written. For those, the build log is the better source.
Fix for next time: interview at a checkpoint (after step 2 or 3), or keep builds short enough not to compact.

What the interviews and logs did show:

| Item | Released docs (a) | With the changes (b) | Source |
|---|---|---|---|
| Stale state read hit during the build | 1 of 3 (a/b2, twice: toggle_theme and Shell entry) | 0 of 3 | interview + builder text in stream |
| New state bullet was on screen | 0 of 3 | 3 of 3 | grep of stream |
| New graph rules were on screen | 0 of 3 | 3 of 3 | grep of stream |
| Real model 404 from the provider | 0 of 3 | 0 of 3 | tool results in stream |
| Builder probed and saw gpt-5-mini is not served | 2 of 3 (a/b2, a/b3) pinned gpt-4.1-mini before any call | not seen | builder text |
| E2198 raised | 0 | 0 | tool results |

New items from these interviews (not in the PR, for later):
- `neojac browse`: help does not say `<element>` is a CSS selector or an `@eN` ref (4 of 6 tripped: text= selectors, bare `e14`); refs go stale after reload; `wait --fn --timeout` hung the session (b/b3); no upload command.
- Endpoint URL for curl: module part is the dotted name (`srv.progress`), body is `{"args": {...}}` (2 of 6 guessed wrong; the docs are right at apps/server.md).
- Server does not pick up page or CSS edits while running; restart needed (a/b3, b/b3).
- `Ref` declared without `has` passes `check`, fails at bundle time with a Rollup error (b/b2). Tool bug.
- Top-level `def` returning `JsxElement` is compiled as a component even when lowercase; positional call crashes at runtime, `check` passes (b/b3). Tool bug or docs gap.
- `re`, `padStart` not in the browser space (a/b2). `report`, `graph` reserved words (a/b3).
- `neojac fmt --fix` wraps long string literals (b/b1).
- A Claude Code bundled skill (dataviz) was loaded by builders for the progress chart in several builds. It is not part of neojac; it shows the harness is not fully isolated from bundled skills.

### What went into the PR, and what was held back

PR: https://github.com/jaseci-labs/neojac/pull/281 (draft, opened 2026-12-14 about 05:05, branch `docs/skills-gaps-from-agent-builds`, commit 33511a6f, 3 files, +60 -1). Body saved in `scores/pr-281-body.md`.

In the PR (each has a measured before and after):
1. `docs/skills/building-an-app/SKILL.md`: pointer to modelling-with-graphs, three rules, checked example.
2. `docs/apps/components.md`: the react stale-read bullet.
3. `docs/skills/pages-and-components/SKILL.md`: the W3055 / fmt --fix note.

Held back (saved in `scores/held-back-llm-provider-and-sem.diff`; full five-file diff in `scores/fix-all-five-files-2026-12-14.diff`):
- OpenAI provider note and 404 rows (language-models-and-agents, by-and-sem): no build on 0.6.11 hit a 404, all six set up OpenAI fine.
- `sem` placement rule (E2198): 0 hits in both arms.
- Earlier removed: the tests line and the E1453 row (tested, no effect).

Repo check on the final three-file branch: `neojac python -I scripts/check.py` with 0.6.11: 79 checks, 0 failed, 9 left out, 47 s.

### Known weaknesses of the evidence (also stated in the PR)

- 3 builds a side, one app.
- The new example is about courses, notes and concepts, the same subject as StudyGraph. Two of three fixed builds reused `Holds` and `Teaches`. They also added 4 to 7 edges the example does not have, but a rebuild of an app on another subject (Planboard) is the honest cross-check and has not been run.
- Only 1 of 3 fixed builds opened modelling-with-graphs; the gain is from the text inside building-an-app.
- The fixed builds read four more edits than the PR contains (the held-back ones). The PR text is a subset of the tested text.
- Functional checks (31) not run on the six builds.
- The plugin default `gpt-5-mini` (abstractions/llm/openai/model.jac:35, by-and-sem.md) is not served to this account. Not changed, not reported to Jason yet.

### Spend, 2026-12-13 evening to 2026-12-14 morning

- Six 0.6.11 builds: $90.54. Their interviews: $6.25.
- Earlier the same night: three split builds ($11.93 to $12.59 each), interviews of nine 0.6.7 builders.
- Free disk at 04:50: 27 GB, under the 30 GB stop line, so no further builds were started.

## 10. Cross-check with a neutral example (2026-12-14, about 05:00 to 06:00)

Reason: the tested example (courses, notes, concepts) had the same subject as StudyGraph, so the gain could have been copying.
Change: example swapped to authors, books, topics (`Wrote`, `About` with `depth`); the three rules unchanged. Checked on 0.6.11 (check exit 0, output matches).
Docs set `carried/c` = docs as released in v0.6.11 + exactly the three PR files. So arm c reads exactly the PR text.
Planboard was dropped as a cross-check: none of its three builders opened building-an-app (it is a command-line app).
Launch script `runs/launch-2026-12-14-c.sh`. All four exit 0. One scoring script was run over all ten 0.6.11 builds and reproduces the earlier a and b counts.

| Build | Docs | Named edges | Typed connects | Plain `++>` | Graph skill | Tests | Cost | Min |
|---|---|---|---|---|---|---|---|---|
| a2/b1 | released (control) | 1 | 1 | 7 | no | 0 | $14.94 | 38 |
| c/b1 | PR text, neutral example | 7 | 12 | 0 | no | 0 | $15.71 | 43 |
| c/b2 | PR text, neutral example | 7 | 12 | 2 | yes | 0 | $16.02 | 51 |
| c/b3 | PR text, neutral example | 7 | 9 | 2 | yes | 6 | $14.37 | 34 |

Edge names in arm c: HasNote, HasConcept, FromNote, HasQuiz, HasChat/HasMsg, HasSummary, Relates/Link, HasCourse. None is `Wrote` or `About`: nothing was copied from the example.
Conclusion: the gain comes from the rules, not from a matching example. 2 of 3 arm c builds also opened modelling-with-graphs (0 of 4 on released docs).
Not yet interviewed. Functional checks not run.

PR #281 updated: second commit 9561e5bb (neutral example), body rewritten with all ten builds (`scores/pr-281-body.md`). Repo check on the branch: 79 checks, 0 failed. Still a draft.
Cost of this run: $61.04. Disk: deleted the `.tools` folders (downloaded neojac and store, re-downloadable) inside my own run apps to get from 27 to 33 GB; 29 GB free after the run.
Report artifact (private): https://claude.ai/artifact/FSFg1KUdyPVXgbMUzAeVrB, source in `report/` (build.py, body.html, style.css; longer first version in body-long.html).

## 11. Full rule scoring of the ten 0.6.11 builds, and targeted interviews (2026-12-14 morning)

Why: Malitha pointed out the orchestrator must get the whole picture itself. Until now only the counts aimed at the change (named edges, plain links) had been scored.
How: five separate readers, two builds each, all 17 rules, verdict + file:line for each, none told which docs a build had. Files: `scores/full-rules-2026-12-14/*.json`, merged table in `MERGED.md`. C1 was really run (`check` and `fmt --check` exit 0 in all ten).

Result by rule (released = a/b1, a/b2, a/b3, a2/b1; first version = b; PR text = c):
- Pass in all ten: C1, C2, C3, G2, G8. C7 pass in 9 (a/b3 hard-codes a model name). G9 pass in 9 (b/b2 made chat turns and digests nodes).
- Partial in all ten: C8 (hand-rolled helpers), G4 (loop plus `if` where an edge reference with a filter would do).
- G1: partial in 8, fail in 2 (a2/b1 keeps `sources: list[str]` of note ids on Concept; b/b1). In ALL ten a kept quiz question points at its concept by `concept_id`, and chat turns cite notes by id or title.
- G3: `Note.kind: str` branched on in 7 of 10; pass in a2/b1 and c/b1; fail in b/b2.
- C6: tests in 2 of 10 (a/b3, c/b3).
- C4: partial in 6 of 10 (fixed-key dict for map drag state).
- G5 to G7: do not apply; StudyGraph has no traversal of unknown depth, so this app cannot test walkers.

What this means:
1. On pass/fail, the PR's change moved no rule. G2 already passed on the released docs because rule G2 allows a plain link for simple ownership. The change raised how many relationships are named edges (2 to 7), which matches the reference app jaclang_org (it names ownership edges: HasHub, HasJob, HasTutorial, Post, Member), but our rule list did not measure it. Rule G2 should be split: "every relationship between two data node types is a named edge" as its own countable rule.
2. Nothing got worse with the PR text. The first version (b) had one build over-apply "a node per kind of thing" (b/b2: QuizItem node with kind string, ChatTurn and Digest nodes); none of the c builds did.
3. The next targets are the things all ten builds get wrong: G1 (a record in a list on a node pointing at another node by id), G4 (filters), then G3 and C6.

Targeted interviews (c/b1 and c/b3, `interview-rules.txt`; cost $1.53 and $2.81). Question: here is the line, here is the rule; find the page that shows the rule's way for this exact case, name the example your shape matches if you can still see it, and say what sentence where would fix it.
- G1 quiz item with `concept_id`: neither builder could find any page covering a record kept in a list on a node that points at another node. c/b3 traced its list-of-objects shape to `language-models-and-agents` step 5 (`node Chat { has history: list[Message] = []; }`). Kind: missing.
- G4 loop plus if: the filter form exists (`edge-references`: `[a --> [?:T, x > 1]]`, `[ann ->:Knows:-> [?age > 25]]`; `modelling-with-graphs` line 30) but not in `building-an-app`, the skill builders actually load, and nowhere as typed edge + type + equality. Kind: hard to find / not reached.
- Both suggested the same fix location: next to the new "a link is an edge" bullet in building-an-app.

## 12. PR #281 edited in place (2026-12-14, late morning)

Malitha's point: the PR was pure addition; the orchestrator must read what exists and edit, reuse or delete before adding.
What I found by reading: the three graph rules already exist in modelling-with-graphs (steps 1, 2, 4); the authors/books example sat under the skill's own notes example; the fmt note repeats building-an-app.
Edit (commit c03cc262, pushed): the skill's own step 2 example now keeps notes and tags with `edge Tagged`, a filter `[here --> [?:Tag, name == self.tag]]` and a chained read; the separate example and the excuse sentence are removed; two rules added (a link is never an id, also inside a record in a list; one node by a field is a filter). `AddNote` keeps its `text` field, so the later curl and CLI text in the skill is still right.
Size against main: +43 -5 (was +60 -1). building-an-app: 290 lines on main, 339 as first pushed, 318 now.
Checked: example and each form compile and run on 0.6.11; repo check 79 checks, 0 failed.
NOT tested by a rebuild. Malitha decided to push without one and take the earlier results as holding. The PR description says the current text has not been rebuilt and that the numbers are for the second version. Docs set `carried/d` and `runs/launch-2026-12-14-d.sh` are ready if a rebuild is wanted (3 builds + 1 control, about $60; disk is at 30 GB).
Disk cleanup done for it: removed `.tools` from the 12-14 run apps and `dist`, `.jac`, `node_modules` from the 12-12 and 12-13 run apps (all regenerable; sources, logs and scores kept). cost-experiment untouched.

## 13. Version 3 regression, the ownership fix, and the push (2026-12-14 afternoon)

- Version 3 (c03cc262, example folded into the skill's own, id + filter rules) was built once (d/b1): named edges 3, plain links 13, but the quiz question was a node with a `Tests` edge (first time in 11 builds). Two more d builds were stopped (usage 0.86); the d control never ran.
- I first guessed the cause from code alone; Malitha pointed out the interview step was skipped. Interview of d/b1 (`interview-rules.txt`, about $0.92): its `parent ++> Child` shape came from `here ++> Note(text=self.text)` in docs apps/server and crossings; "no page" says whether ownership is a named edge; it suggested the sentence that was added. Log confirms it read building-an-app in full and apps/server before writing data code, and never opened modelling-with-graphs.
- Version 4 (one sentence: owning is an edge too, `order +>:Holds:+> item`; only a top node hangs off root with a plain `++>`). Docs set `carried/e`. Three builds (e/b1-b3) hit the 5-hour limit at 19 min (15:22), were resumed in their own sessions with `tools/resume_build.sh` after the reset, all exit 0. Costs (cumulative over both runs) $13.22, $14.14, $16.72.
- Result: named edges 9, 8, 9; connections on named edges 12, 12, 11; plain links 1, 1, 2 (root to top nodes only); quiz question edge 3 of 3; filters 0 of 3 (filter rule no effect); `check` and `fmt --check` exit 0 in all three.
- Full 17 rules (`scores/full-rules-2026-12-14/e-b*.json`): same as baseline except G3 now fails in all three: Question became a node and keeps `kind: str` branched on (before, the same branch was on an obj, scored partial).
- Pushed 897717aa; PR #281 now +44 -5, still draft, CI check passed. PR body rewritten: main table released vs this PR, the four versions in a details block, the G3 side effect and the no-effect filter rule stated in Limits.
- Disk: deleted the downloaded neojac copies inside my finished build apps (bin, .bin, .neojac, tools folders, no app code) to get from 26 to 31 GB.
- Malitha decided to keep the filter rule for now.

## 14. Round 2 interviews: kinds, filters, links in records, tests, unused (2026-12-14, after the push)

Asked e/b1, e/b2, e/b3 (PR text builds) about their own failing lines. Files `runs/2026-12-14-studygraph-e/b*/interview-round2.txt`. Cost about $1.36, $1.18, $2.03.

| Rule | Saw the rule? | Example with their shape? | What they asked for |
|---|---|---|---|
| G3 kind on a node | 3 of 3 yes, did not follow | none on a node; `obj Piece { has kind: str }` in language-models-and-agents (stream record) cited by 2 | (b1, b2) habit; b3 extended its own Note.kind |
| G4 filter | 3 of 3 yes, did not follow | none; comprehension is Python habit | b2 + b3: rule says "One node", examples have one `==`; unclear whether a filter returns several nodes, joins two conditions, allows `>` |
| G1 ids in chat turns | 3 of 3 read the rule | by-and-sem "Conversations": "a program may keep a conversation in a node's field" (b3); none (b1, b2) | a worked chat example: turn node, `+>:Cites:+>` per note, order kept, view type for the page, fit with `list[Message]` history |
| C6 tests | writing-jac step 7 and starting-a-project seen; b2, b3 tested through HTTP scripts instead; none opened testing-and-formatting | b1 followed starting-a-project's `test/<module>.test.jac` | none asked |

Unused sections they named (collect only, app-dependent): modelling-with-graphs walkers (2), language-models-and-agents tool calls (2), building-an-app root.shared / CLI / deploy, apps/data several instances and data that no longer fits, apps/files by host and no-files programs, apps/crossings spawning a walker and the deployment key, writing-jac notes annex.

Main finding: the problem type has changed. For all four rules the text is now where builders read it, they saw it, and they did not follow it. Earlier fixes worked when the example changed (ownership: one sentence with the exact shape). Rules alone do not move habits; examples do.
Our own wording is part of the filter problem: "One node by a field" reads as single lookups only, while the failing lines all select several nodes.

## 15. Rules checked against the trusted sources; two reworded (2026-12-14 evening)

Malitha asked whether the PR's rules are right. Checked against examples/jaclang_org (Jason), modelling-with-graphs and the compiler repo's agent guide (private, not quoted):
- Node type per kind: correct (ClawJob(ClawNode) subtypes; every `kind` field in jaclang_org is on an obj).
- Edge per relationship, owning included: correct (every non-root connection in jaclang_org is a named edge; `root.shared +>:HasClaw:+> hub` even names one from root).
- Filter: correct (3 filters, 0 comprehensions with `if` over an edge reference).
- "A link is an edge, never an id": OVERSTATED. ClawJob keeps `tweet_id`, ClawGap and ClawTutorial keep `job_id` (ClawTutorial also has an Answered edge), and `jobj(id)` is used 7 times. It also contradicted our own RULES.md, which leaves jobj-vs-search open.
Reworded (commit 946e2423, pushed, not rebuilt by Malitha's decision): id rule now "a link between two of the app's own nodes is an edge, not an id ... an id is for what leaves the graph ... `jobj(id)` (from `stdjac`)"; filter rule now "nodes picked by their fields are a filter ... gives every match, takes several conditions", example `[order ->:Holds:-> [?:Item, sent == True, qty > 1]]` (checked and run on 0.6.11). PR body Limits says the numbers are for the wording before this change. PR #281 is no longer a draft (Malitha marked it ready); +45 -5; CI pass.
Risk to watch: the softer id wording may let builders keep `concept_id` again.

## 16. Scouting round: three app types, one build each (2026-12-14, 17:20 to 18:10)

Requests: `apps/larder/REQUEST.md` (web + AI, new), `apps/planboard/REQUEST.md` (command line, existing), `apps/plotkeeper/REQUEST.md` (AI agent with tools, new). Coverage note `apps/SCOUT-COVERAGE-2026-12-14.md`. Docs set `carried/f` = released 0.6.11 + PR #281 as pushed (946e2423). Launch `runs/launch-2026-12-14-scout.sh`.
Builds (all exit 0, check and fmt clean): Larder 19 min $8.82; Planboard 15 min $5.28 (36 tests pass); Plotkeeper 12 min $3.96 (30 tests, no AI). Interviews $2.30, $1.43, $1.37.
All three opened modelling-with-graphs and language-models-and-agents (my first log grep said none: its filter dropped skill names ending in "s"; corrected).

Full 17 rules (`scores/full-rules-2026-12-14/scout-*.json`):
- Larder: 15 pass, G5 partial (cost and allergens by hand recursion; walkers only for used-in and the loop check), no fail.
- Planboard: 11 pass, 4 partial (C5 named run, C8 hand-written arg parser, G4 show_person/show_team scan all items, G5 find_loops DFS stack, build_timeline queue, settle recursion), G8 fail (no node on root; Plan obj holds name-indexed dicts).
- Plotkeeper: 14 pass, 3 partial (C5 named run, C8 name compares and plural stripper, G4 scans instead of [p <-:Helps:<-]).
Much more idiomatic than StudyGraph: subtypes (Task/Approval/Milestone), edges for every relationship, walkers with seen sets in all three, AI done the library's way.

Interviews (`runs/2026-12-14-scout/*/interview-rules.txt`):
- Good shapes came from modelling-with-graphs (Member edge with field, Payroll walker with seen set, "kinds are types"), language/edges, the primer, and language-models-and-agents agent.jac.
- G5 hand traversals: no page shows the recursive shape (habit). Larder: Payroll adds a value but skips a node seen twice; a sub-recipe used twice must count twice; graph-queries "Compute bottom-up" and "Graphs that are not trees" ("order the work explicitly instead") were never opened. Planboard: nothing showed loop finding or ordering with a walker; same graph-queries lines.
- G4 scans: the backward read is shown (`[a <-:Member:<-]`) and both builders used it elsewhere; scans were their own choice. No page shows `b in [a ->:E:->]` (Plotkeeper).
- G8 Planboard: the skill says hang top nodes off root; "root is new in every run of a native program" (modelling-with-graphs line 126, primer line 512); nothing specific to a command-line program that loads a JSON file. Plotkeeper rebuilt the graph from JSON for the same reason. So for command-line programs, keeping data in a file is forced by the docs, and where nodes live after loading is unaddressed.
- C8 arg parsing (Planboard): docs/sys shows a hand-written argv check; primer around line 540 says argparse comes from CPython embedded, while library/argparse says all four modules are native: the docs contradict each other.
- C5: both named the entry function run; nobody asked (minor; our rule's name requirement is from AGENTS.md style, low value).

## 17. Second PR branch (docs/cli-graph-gaps) and the log reading I had skipped (2026-12-14 evening)

Malitha asked whether I had read the builders' logs. I had not (only targeted greps), so questions came from final code only. Then read the three scouting logs (`scratchpad/logread.py`: failed steps, diagnostic counts, partial reads).
- Wiring cost the most: Larder 15 and Plotkeeper 14 tool calls touched archwire.jac. Plotkeeper: E2346 x18, E1098 x14 ("'Helps' is not an edge"), E1146 x11; Larder: E2018 x14 ("unknown type 'Outcome'"), E1146 x4.
- Reproduced in a 3-file project on 0.6.11: an edge type declared in another module and not wired gives E1098 "'Holds' is not an edge"; an unwired node type gives E2018 "unknown type 'Box'"; an unwired function gives E2346 with the exact wire to add. So two of the three messages hide the real cause. Compiler side: for Jason (unfiled). Docs side: added the wiring cause to the E1098 and E2018 entries.
- Reserved words again: E0013 for match, entry, by, here, switch (2 of 3 builds). Not fixed.

Branch docs/cli-graph-gaps (from origin/main b247c8d8, separate from #281), not pushed, 4 files +7 -6:
1. primer: native-module example corrected (argparse and decimal are native in rt/stdlib; now `pickle`, `tkinter`).
2. modelling-with-graphs step 4: backward read replaces a scan; `b in [a ->:Member:->]` tests one link.
3. modelling-with-graphs, root line: a command-line program that keeps data in a file loads it into nodes under root, finds them with queries, writes the file back, not its own dict of nodes.
4. E1098 and E2018 entries: the unwired-in-a-project cause.
All forms checked on 0.6.11 (`mem.jac`); repo check 79/0/9.
Walker finding is NOT in the PR: graph-queries says bottom-up on non-trees is ordered explicitly, so our G5 was too strict; RULES.md G5 note added; question for Jason.
Test builds `runs/2026-12-14-cli/{planboard,plotkeeper}{1,2}` use docs set g (= items 1 to 3; items 4 were added after the builds started).

## 18. Test of the second branch with all edits (docs set h), and what it showed (2026-12-14, 17:57 to 19:00)

Four builds on set g were stopped at about 7 min (lacked the E1098/E2018 edit; folder runs/2026-12-14-cli-stopped-missing-edit). Six builds on set h (`runs/2026-12-14-cli/{larder,planboard,plotkeeper}{1,2}`), all exit 0, check 0; costs $7.53 $9.16 $5.79 $5.57 $3.93 $4.53. Scores in `scores/full-rules-2026-12-14/cli-*.json`.

| Rule | Planboard scout -> 1, 2 | Plotkeeper scout -> 1, 2 | Larder scout -> 1, 2 |
|---|---|---|---|
| G8 nodes under root | fail -> pass, pass | pass -> partial, partial | pass -> pass, pass |
| G4 scans | partial -> partial, pass | partial -> partial, partial | pass -> pass, pass |
| C8 hand-rolled (argparse) | partial -> partial, pass (argparse) | partial -> partial, partial | pass -> pass, pass |
| G5 | partial -> partial, partial | pass -> pass, pass | partial -> partial, pass |
| G1 | pass -> pass, pass | pass | pass -> pass, partial (Basket.got ids) |

- Planboard: the file-data line worked in 2 of 2 (nodes under root, found by query); argparse in 1 of 2.
- Plotkeeper: G8 went from pass to partial in both: a detached Garden holder node kept in a glob or an obj field. Interviews (`interview-rules.txt`): both SAW the file-data line and did not follow it; no example shows a holder node; "my own choice". Plant-to-plant scans are fixed (backward reads, `in`), but planting-of-plant is still a scan in both; both saw the "never a scan" line.
- Planboard1: never saw argparse: the primer edit removed argparse from the primer entirely, so it gives no positive signal; `porting-from-python` line 54 still said argparse is CPython-only. Fixed now (native row gains `argparse`, `decimal`; CPython-only row now `pickle`, `tkinter`, `unittest`; shlex is native). Not rebuilt: no Planboard build opened that skill.
- Error pages: NO builder opened `neojac docs E1098` or `E2018`; my earlier count matched the compiler's own hint line. So the error-page edit is unmeasured, and the drop in E1098/E2018 counts (28 -> 0, 4 and 28 -> 0, 8) cannot be credited to it.
- Pattern confirmed again: a rule present and seen loses to habit unless an example shows the exact shape (Plotkeeper G8, planting scans).
Branch docs/cli-graph-gaps now 5 files, +9 -8. Not pushed. Interview cost about $3.9 total.

## 19. Jason's review of #281 (2026-12-14 18:03 UTC)

Jason (marsninja) asked to drop the react stale-read bullet in docs/apps/components.md: the compiler fix in his #290 makes a read after an assignment give what was assigned under every ui plugin, so the page should not teach a workaround. Dropped in 201d13bb, pushed; PR title now "Skills: typed edges in building-an-app, and a page rule agents missed"; description no longer mentions the bullet or its stale-state row. PR now +39 -5 in 2 files. CI pass. Reply to his comment drafted, not posted (waiting for Malitha's go).
Lesson: a behaviour the builders trip on may be the compiler's to fix, not the docs'. Ask that before writing a workaround into a page.
The second branch docs/cli-graph-gaps is committed locally as ebeb05a5 (5 files, +9 -8), not pushed.

## 20. Second PR opened: jaseci-labs/neojac#291 (2026-12-15)

Malitha said open it without another test round. Before opening, the two diagnostic-page edits (E1098, E2018) were removed under the classify rule: they are compiler messages, to raise with Jason with the 3-file repro (`scratchpad/wire`), not a docs PR. Branch docs/cli-graph-gaps rebased on main, squashed to ff44d398: 3 files, +6 -6, all edits of existing lines (primer, porting-from-python, modelling-with-graphs). Draft. Body in `scores/pr-291-body.md`: results table scout vs two builds each; garden `root` row stated as going the other way; porting-from-python edit stated as untested.
Not done: the short example for the command-line root rule; the compiler-message issue and the language questions for Jason (walkers over shared nodes; should a native program's root persist).

## 21. The large PR: unified skills (night of 2026-12-14 to 15)

Malitha: small PRs waste money; find bigger edits (duplicates, unneeded, unclear, wrong, missing), one solid proved PR, skills and docs only, keep #281 untouched.
Evidence gathered (no new builds):
- Read usage over 23 builds on 0.6.11 (`tools/read_usage.py`, `scores/read-usage-summary.txt`): starting-a-project read in 18/23, writing-jac 16, building-an-app 13, language-models-and-agents 13, modelling-with-graphs 13, pages-and-components 10, testing-and-formatting 7; docs language/modules-layers 16, reference/jac-toml 13, language/modules-wiring 12, language/edges 12, primer 11, by-and-sem 11. Wiring is the main reason builders leave the skills.
- Content-review interview of the nine short-build builders (`runs/2026-12-14-{scout,cli}/*/interview-content.txt`, about $10 incremental), merged in `scratchpad/audit/interviews-merged.md` (101 findings). Top: human_mode and clean rules repeated in 5+ skills (9/9); missing: deleting nodes/edges (7), walker ability impl (7), an edge's ends (6), OpenAI setup (6); wrong: plugin default model (6, ecosystem, excluded); must keep: writing-jac rules and mistakes table, modelling rules and Payroll program, the archwire example.
- Three audits with claims proved on 0.6.11 (`scratchpad/audit/{core,app,graph-ai-wire}.md`).
Edit plan `scratchpad/audit/EDIT-PLAN.md`; three editor agents, one skill group each; my review of the full diff (rule 12 wording, layer paragraph).
Branch docs/skills-unified in worktree `~/Work/Jaseci/neojac-public-wt-big`, stacked on #281 (origin/docs/skills-gaps-from-agent-builds) with #291 merged in; commit 00b222ab: 15 skills, +196 -387, about -18.5 KB of skill text. Repo check 79/0/9; docs --check clean; ASCII only.
Excluded as compiler/tool/language (for Jason, not filed): missing wire reported as W2001/E2018/E1098 (only E2346 names the wire); E2346 suggests a second wire; E2099 rule-name collision; unwired edge in an impl annex passes check but fails build; E1146 counts test-annex uses in check/test but not in build; `ref=e3` vs `@e3`, refs numbered differently by snapshot -i; docstring in a function body gives E0002; `test` inside a function gives E0013 text; named module with no tests exits 0; ERRORED test location in runtime cache; plugin default gpt-5-mini; walkers over shared nodes; native root persistence.
Proof round: `runs/launch-2026-12-15-unified.sh`, docs sets carried/base (75045fa9) and carried/new (00b222ab), Larder/Planboard/Plotkeeper x 3 builds x 2 arms, three waves gated on usage 0.55 and disk 28 GB.
Follow-up after interviewing the six new-arm builders of waves 1-2 (`runs/2026-12-15-unified-new/*/interview-review.txt`): the new test-annex sentence led 3 of 6 into an E2346/E1146 loop; the docs (language/modules-wiring) already give the answer, an `include` wire (proved on 0.6.11: check, test and run pass). Three of six misread the NEOJAC_TEST_DIR line (docs toolchain/test says same dir each run, never emptied: skill line was the misleading one). Commit 2 on the branch (7d? see git log): include wire, shared wire wording, E2098 row, test dir wording, ability impl form in writing-jac, `[edge a ->:E:-> b]`. Docs set carried/new2. To be confirmed by a small wave 4 on new2.
Also from these interviews, not acted on: E2018/E1098 still not named in the table (compiler, excluded by design); `sign_in_asks`, argparse/json/datetime details (app-specific, docs pages serve them); `import` as a module name (unverified).

## 22. The large PR opened: jaseci-labs/neojac#302 (2026-12-15)

#281 was merged by Jason 2026-12-14 20:36 UTC (branch deleted). #302 is on main: commits f528dc59 (#291's change), 8faaadb6, 2d3ba160 (rebased; skills identical to the tested text except Jason's #298 lines that main added later). Draft; body in `scores/pr-302-body.md`.
Proof round (all 18 pass check; blind scoring, one scorer per app, key `scores/blind2-key.json`, numbers `scores/unified-results-2026-12-15.json`):
- Idiom score % before -> PR: web app 90,89,90 -> 93,97,93; planner 80,87,93 -> 93,87,97; assistant 90,100,93 -> 93,93,97.
- Errors per build: 37 -> 14, 63 -> 43, 44 -> 35. W3055 per build (all apps): 19 -> 2. Docs KB read: 114 -> 22 (web), 63 -> 38 (assistant). Cost about flat.
- Weekly usage limit hit at 02:10 on 12-15 cut wave 3; resumed builds; launcher now guards the weekly window too.
Not done: compiler issues for Jason (list in the PR's details block); #291 is superseded by #302 (open; decision for Malitha).

## 23. The two untested cuts, tested; #302 ready for review (2026-12-15 afternoon)

Apps `apps/moodlog` (npm: marked, chart.js, flatpickr) and `apps/focusdesk` (macOS desktop installer). One build a side, docs sets base and new2, Claude Code 2.1.347 (the extension updated from 2.1.346; scripts now find the newest binary; MODEL env var added, default claude-opus-5-5, saved per build).
- Focusdesk: both pass check and build the .dmg with the same name/identifier/version/publisher/icon; errors 29 -> 6; the PR builder opened `neojac docs installing` 3 times.
- Moodlog: the first PR-side build fetched the v0.6.11 skills from GitHub with `gh api` (set aside as `moodlog-fetched-github`); the only such case in 59 builds. Rerun with a builder rule "read skills and docs with neojac, not GitHub". Both pass check, all three packages; interop errors 6 -> 2; other errors (reserved words left out) 28 -> 9; PR side E0013 x28 all on a variable named `entry` (unchanged rule).
Comment posted on #302 (`scores/pr-302-cuts-comment.md`), limits line updated, #302 marked ready for review (Malitha's instruction). Report artifact updated (public; Part 5 and 6 added).
Compiler-side check of #302 (Malitha asked, recalling Jason's react request on #281): removed the testing-and-formatting line teaching around "a module with no tests exits 0" (runner bug, now in the PR's compiler/tool list) and reworded the browse ref comments so they do not depend on how snapshot prints a ref. Commit 28578678, pushed; CI pass; #302 +202 -391. Kept: "set model to a model your key can use" (general advice, no bug named), include wire, NEOJAC_TEST_DIR, E1144 prints the wire, E5090 class-from-obj (all documented behaviour).

## 24. Journey map (2026-12-15 evening)

`tools/journey_data.py` (per skill and per docs page, per app: builds that read it; reads in the 2026-12-15 proof rounds) and `report/journey_map.py`; one command `tools/update_journey_map.sh`. Added as section 0 of the report artifact. Current state: 7 skills changed and proven, 8 changed but tested lightly or not, 4 not covered (C/Rust, memory, kernels, designing-interfaces). Most-read docs pages never reviewed: language/by-and-sem (32 builds), language/modules-layers (28), language/edges (28), language/modules-wiring (27). toolchain/lint (the human_mode pointer) opened by 0 test builds.
Counting fixes made while building it: skill names in printed listings no longer count as reads; direct file reads of a skill (`cat .../skills/<name>/*.md`) now count.

## 25. #302 merged (2026-12-15 12:29 UTC, by Jason, commit 9e0eb4739). No change requests. Journey map and report updated (PR #302 column now merged).

## 26. Docs pages round, steps 1 to 3 (2026-12-15 evening)

Pages: language/by-and-sem (48 KB), modules-layers (18 KB), modules-wiring (24 KB), edges (7 KB). Usage from logs (`tools/page_usage.py`), five builder interviews (`runs/2026-12-15-*/*/interview-pages.txt`), findings `scores/docs-pages-round-findings-2026-12-15.md`, two audits `scores/docs-audit-*.md` (every claim run on 0.6.11). Worktree `~/Work/Jaseci/neojac-public-wt-pages`, branch docs/pages-unified from main 9e0eb473; nothing edited yet.
Proposal: by-and-sem split into three pages each under the 30 KB cut (by-and-sem ~19 KB, new llm.md ~19 KB, new by-answerers.md ~12 KB) plus moves to decorators.md and apps/files.md, a new ByError section from source, about 20 link updates and nav.json; layers simple case first and one copy of the 17-box example (17.7 -> 13.5 KB); wiring table and include-for-tests first, its Example fixed (it fails today with W3055), EBNF out (24 -> 16.5 KB); edges one example, edge abilities to visit.md (6.9 -> 4.6 KB). Wrong elsewhere: apps/building `[llm] model`, ANTHROPIC_BASE_URL, coming-from-the-reference-design "only a module-level function may be by".
New compiler/tool items: ByError has no status field; raw TimeoutError/OSError/JSONDecodeError escape instead of ByError (source only); E1229 internal message; E2346 suggests a plain wire for test-only names; check passes where build fails for test-only wires; E2201 quoted-path naming.

## 27. Docs pages round, step 4: edits (2026-12-15)

Two editors, one plan. Branch docs/pages-unified, local commit 3eacf6b6 (not pushed). 22 files changed plus 2 new, +727 -1324.
- by-and-sem 48099 -> 19310 bytes; new llm.md 19268 (with "When a call fails: ByError", every row proven on 0.6.11 against a fake API); new by-answerers.md 12788.
- modules-layers 17706 -> 18669 (simple case and a 5-box example first); modules-wiring 24083 -> 20546; edges 6936 -> 5558.
- Wrong lines fixed: [llm] model -> [llm.<plugin>] model (E5158); ANTHROPIC_BASE_URL -> JAC_LLM_ADDRESS; schema[T]() row dropped (E1145); "only a module-level function may be by" (methods may).
- Not applied: the silent-stream TimeoutError caveat (it describes a bug, which goes to Jason, not the docs).
- Conflict left open: Part/PartKind must be imported from llm.contract, but stdjac.md says programs never import contracts. Fix belongs in stdjac (export them).
- Checks: repo check 79/0/9, neojac docs --check clean, 23 blocks on the by-and-sem pages pass.
- Docs set carried/pages made with git archive of 3eacf6b6. Launcher pid 77569 waits for 01:35 12-16, then 12 builds (main302 vs pages).

## 28. Docs pages round, proof builds (2026-12-15 night)

12 builds (main302 vs pages, Larder/Planboard/Plotkeeper x 2), all pass check; blind scores, one scorer per app; numbers in `scores/pages-results-2026-12-16.json`, key `scores/blind3-key.json`.
- Idiom score: flat (mean 94 vs 95). Errors: 152 -> 124 total (noisy per build). Docs read: 333 -> 173 KB (about half).
- Ran wave 1 on the remaining weekly budget instead of waiting for the reset (Malitha's call); 12 builds cost about 3% weekly per 6.
- Larder builders all catch ByError and sort it by searching str(e) ("401", "timed out"): that is what the ByError message table invites; note for the PR, not a docs bug.

## 29. Prove every page; builds are data (2026-12-15 22:00)

Malitha: prove everything before shipping; every build is data for later rounds (logs, sessions, interviews). Saved as memory feedback-prove-all-builds-are-data.
- `tools/build_index.py` -> `scores/build-index.tsv`: one row per build in runs/ (81 builds, 41 interviewed so far). Rerun after each round (round 2 launcher does it).
- Interviews of all 12 pages-round builders (`runs/interview-2026-12-16/run.sh`, questions `*.q`): turn 1 asks each builder about its own errors and the pages it opened; turn 2 shows the old-docs builders the new section (decorators reads + by-and-sem Tools; layers + wiring first 140 lines) and asks whether it would have helped. Answers in `runs/2026-12-16-pages-*/*/interview-pages-round.txt`.
- New app `apps/receiptbox` (samples: 3 PNG receipts) aimed at the pages no builder opened: files shown to a model, an answerer of your own for tests, ByError, model settings and local server, read-only tools, deleting nodes and edges.
- `runs/launch-2026-12-16-pages2.sh` waits for 01:35 12-16: receiptbox x2 + larder3 per arm, then planboard3 + plotkeeper3 per arm (10 builds).

## 30. Round 2 builds, 18 interviews, fix list 2 (2026-12-15 22:20-23:20)

- 10 builds (receiptbox x2, larder3, planboard3, plotkeeper3 per arm) on leftover weekly budget; all exit 0. Index: 91 builds.
- 18 interviews (`runs/interview-2026-12-16/`): turn 1 on each builder's own errors and pages; turn 2 for old-docs builders reading the new section. Old-docs builders judged the new pages line by line; this found gaps the scores could not: layers page contradicts itself (ten vs five vs table), wiring page lacks "a type in an annotation / an edge type must be wired" (E2018/E1098), no page shows `dyn By` or a test stand-in for the model (E1482 in all 4 Receiptbox builds; every builder invented its own swap), @reads lacks the field-of-own-object case, edge reads allowed, the import, and a worked fix.
- Verified on 0.6.11 in scratchpad/verify: field of own object is E1643; edge reads pass; `glob reader: dyn By = llm(); ... by reader;` swaps per call; edge filter commas = and, `or` is E0001; E1643 is at the statement in one file.
- 0.6.14 on PATH honours NEOJAC_CARRIED (checked), so builders who used it read their own arm's docs.
- Fix list `scores/pages-round2-fixlist-2026-12-16.md` (27 docs items, 7 compiler items). Editors A (layers, wiring, variables del, edge-references) and B (decorators reads, by-and-sem, by-answerers, llm, files link) started 23:18.
- Disk 24 GB free after the round; ~/Library/Caches/neojac is 7.1 GB (shared with Malitha's own neojac; asked before touching).

## 31. Rounds 3-4, final fixes, draft PR #307 (2026-12-16 01:35-04:45)

- Round 3: 16 builds main302 vs pages2 (all 4 apps x 2). Scores flat (95 vs 94). 8 interviews: the new skill E1643 row fixed errors while keeping @reads; the stand-in section worked first time for reading; gaps: streamed stand-in, include for another module's tests, tool params with defaults (verified: not in `required`). Commit f4e8d658 (now 65345df0 after rebase).
- Skill change d740b635 (language-models-and-agents: E1643 row, E1482 row, tests without a model), prompted by Malitha asking about the skills.
- Round 4: Receiptbox x2 main302 vs pages3 (final). Scores 100, 64 vs 96, 100; both final builds tested the chat with a ByStreams stand-in. 2 interviews confirm the section was followed. E1482: main 6 of 6 Receiptbox builds, first version 2 of 2, final 0 of 4.
- Not changed, for next round: writing-jac rule 8 "the number types" read as the word `number` (28 E0014, one build).
- Wiring/layers error counts did not drop: builders write code first and let check list wires; compiler messages (E2018, E1098) do not name the wire.
- Draft PR jaseci-labs/neojac#307 (branch docs/pages-unified, rebased on bb12f691), body `scores/pr-pages-body.md`. 42 builds total (21 per arm), 36 interviews this round series. Results files: pages-results-2026-12-16.json, p3-results-2026-12-16.json, blind3/4/5 keys.

## 32. PR #307 CI, map and report (2026-12-16)

CI on #307: check SUCCESS, Proof SKIPPED; still a draft, no reviewers. Journey map: Receiptbox and #307 added, proof now counts 12-15 and 12-16 rounds, pages read from neojac-public-wt-pages. Public report republished (version 1797375631-4d82) with Part 6 "The docs pages agents read most" (sections 17-19); body backup report/body-v5-before-307.html.

## 33. Removed workarounds (2026-12-16)
abbeaa49 on #307: ByError table kept with 'do not branch on text'; E2346-in-annex wording and Part/PartKind llm.contract import removed (Jason's #281 rule). PR body updated; comment to Jason asks whether @reads 'field of a new object' is a rule or a checker limit.

## 34. Example audit (2026-12-16)
docs --check does not run code blocks. Of 184 jac blocks on #307's pages, 14 are new or changed (rest verbatim from main). On 0.6.11: by-answerers stand-in 2 passed with no key; decorators reads: 2x E1643 as '# expect' says, fixed version clean; edges output matches the page line for line; llm streamed chat checks clean (not run, needs a key); modules-wiring 6-file project builds and prints '1 2 shared 5 /' as the page says; layers examples 070/071 check clean with stub modules; 072 is a marked fragment. Scratch: scratchpad/exv.

## 35. Rule-8 keyword round (2026-12-16 15:22-16:31)
Branch docs/writing-jac-keywords (local, not pushed): rule 8 leads with entry, here, own, match, switch, report, graph, by, skip, wait; names int/float/bool; says number is not a type; adds own, mut. Verified on 0.6.11 (init left out: reserved as a field, not a local). First launch lost to an API outage (ENOTFOUND), kept in runs/netfail-2026-12-16-kw/. Rerun: 12 builds, Larder + Planboard x3 per side vs main bb12f691. Builds with a reserved-word error: main 5 of 6 (own; entry; by+match; report; wait), edited 2 of 6 (entry+switch; entry+own). Hits 53 vs 13. But entry/here/own, the words the edit leads with, did not drop (2 builds each side). Interviews were skipped for this edit. Bar set before results (fewer builds AND entry/here/own drop) not met on the second part; no PR opened, asked Malitha.

## 36. Rule-8 interviews (2026-12-16)
kw larder1 and larder3 (both wrote entry with the edited rule loaded; answers in runs/2026-12-16-kw-kw/<b>/interview-kw.txt, $25 total). Both printed writing-jac before any code, so the rule was in context. entry came from the type name (PlanEntry -> entry, entries -> entry); own from shortening own_recipes. Both had already hit E0013 once (switch; own) and still wrote entry next file. Both say they rely on check: one cycle per miss, and a rewording would probably not stop it. Their ideas: an example of the ...Entry trap; an E0013 row in pages-and-components; E0013 suggesting a name (compiler). Decision proposed: drop the skill edit; add 'E0013 suggests a replacement' to the compiler list.

## 37. Compiler umbrella issue filed (2026-12-16)
jaseci-labs/neojac#311: six items (E2018/E1098 no wire hint; E2346 in a test file -> E1146; E1643 cross-module at declaration; @reads enumerate/zip loop; ByError no kind; Part/PartKind not in stdjac). Repros re-run on 0.6.11 and 0.6.15 (scratchpad/issue, copied to archive). E0013 left to #192. Counts over 87 builds of 12-15/16.

## 38. Cycle 07 so far (2026-12-16)

- Step 1 on apps/data, toolchain/projects, library/datetime: no struggle; left alone.
- Loop-variable E1452 (11/21 #307-docs builds): interviews say rule known, not applied to `for`; one cycle each; small. Not shipped yet.
- Blind idiom audit of the 21 #307-docs builds (scores/blind-idiom-c07-key.json, audits in scratch idiom/): repeated misses were scans for one-hop questions, a node in the middle of a joining record, recursion for loop checks.
- Interviews: two builders quoted building-an-app's "such a record is a node itself" (from our #281) as why they made Line/Slot nodes. Fixed in #307 commit 6344be23 (narrowed, project/tasks example, routing line covers CLI). No proof round, by Malitha's call (small fix); examples checked on 0.6.11 and 0.6.15.
- Lesson: a proof round must also look for new mistakes an edit can cause, not only whether the old one went away. #281's round counted id lists and never looked for middle nodes.
- Rubric note: recursion is right when the value depends on the route (needs/allergen trails); only searches with early stop count against G5.

## 39. Method rules agreed 2026-12-16, and cycle 08 scouting (2026-12-16 night)

Two rules, agreed with Malitha on 2026-12-16 after a third fix for scans was proposed without noticing two earlier tries:
- Two tries per problem, then park it. A try is a docs edit followed by builds that show whether it moved. After two that did not move it, the problem goes on the parked list with both tries named, and it is not tried again until something new is known (a new kind of fix, a compiler change).
- Every round scores the full rubric, not only the rule being fixed, so a fix that makes something else worse is seen (the #281 lesson: its record sentence sent builders to a middle node, found only in cycle 07).

Rubric: G5 note extended. Recursion is right when the value depends on the route taken (allergen trails, needs along a path); only searches that stop early or prune count against G5.

Cycle 08 plan (PLAN-2026-12-16-overnight.md): three areas no builder had used, few builds, every build interviewed. Tidepool (game: building-a-game, raylib), Shelfnote (desktop: webwindow menus, drops, windows), Onefile (two plugins in one repo, asked as a team member would, shaped after MusabMahmoodh/neojac-postgres and neojac-kubernetes). Round 2026-12-16-c08a: 2 builds each on docs c07, neojac 0.6.15, started 23:34.

Scouting results (round 2026-12-16-c08a): all 6 exit 0, check and fmt clean, every test suite passes. All 6 interviewed (six questions, then follow-ups from each log). Findings in `scores/2026-12-16-c08a-findings.md`: 10 docs problems, each seen in both builds of its app (one desktop one seen in one build and verified by hand). Plugin builders spent 10 to 14 tool calls finding the contracts; game builders 15 to 16 keeping scores across a page reload, and 4 turns on a stale dev page; desktop builders reached the serve()-on-a-thread design themselves but called two steps "inferences until the first run proved them".

Fixes on docs/cycle-08 (local): 135db9dc plugin (contract path, interface versions, unit test with a Host stand-in), 819879bc hosts desktop paragraph, 167756b2 wait --text, 349ba2c8 game skill (reload after rebuild, page files pointer, entry:__main__, one duplicate row cut). Docs check unchanged (97, all main ahead of 0.6.15).

carried/c08 = c07 + that diff as a patch, plus abstractions/ and libraries/ from the 0.6.15 install. Trap found: NEOJAC_CARRIED naming a dir with abstractions but no libraries fails every plugin build ("has abstractions and not libraries"); with both, plugin and app tests give the same counts as c07. c07 has docs only, so the plugin skill's new `ls` line could not have worked there; noted as a confound.

Proof round 2026-12-17-c08b: 6 builds on c08, started 00:09 12-17 (weekly 0.29, five-hour 0.47).

Proof round results (2026-12-17-c08b): all 6 exit 0, check/fmt clean, tests pass; all 6 interviewed (same six questions, then the c08a counting questions worded without naming the fix); all 12 builds scored blind together (key `scores/blind6-key.json`, scores `scores/score-*.json`). Measures by `tools/c08_measures.py` (counts the same way in both rounds; first version missed contract reads done in a for-loop, fixed before use).
- Plugins: first contract read at tool call 33/36 -> 7/7; builders' count of finding calls ~14/~11 -> 3/4; both used the TestHost example (one dropped its `Secret` import: E2018 once).
- Desktop: both quoted the new hosts paragraph; SQLite 2/2 (1/2 before). New 2/2 finding: building-an-app step 8 defines a desktop app as run-a-browser-space or show(), which pointed one builder to `serve ui` first.
- Game: entry:__main__ 2/2; persistence still 13-15 calls (the pointer finds it, does not do it); my reload line was early: `starting page again` comes before `listening on` (one chrome-error). Test rule 3 sent both to a root test/ folder (`cannot read game.jac`, verified).
- Rubric flat: game 100/83 -> 100/67, desktop 88/88 -> 94/81, plugins 81/88 -> 88/88; the low ones are a hand RNG + createElement page, and a flat archwire.
- Fixed on docs/cycle-09 (73d7ab82), not re-built: test folder, listening on, building-an-app desktop pointer.
- Lesson: a line I add about timing ("after that line") must be checked against the real log order, not the builder's summary of it.
