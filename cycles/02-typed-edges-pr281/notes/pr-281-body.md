### Problem

An agent that builds an app from the skills alone copies the one data example in the app-building skill, which has a single kind of node and a plain link. Most never open the graph modelling skill, so their data model has one or two named edges and plain links everywhere else. The same builds also lose time on a page mistake.

### How I found it

I gave a fresh Claude Code session (Opus 5.5, nothing but the request text) a study app to build: courses, notes, concepts, quizzes and a tutor chat. After each build I reopened the same session and asked it what it copied, what failed and which page each thing came from, then checked the answers against the build log. Nine builds on 0.6.7 (six of this app, three of a second one) gave the list of problems. Fourteen more on 0.6.11 tested the fixes.

### What changed

- `building-an-app` now says when to read `modelling-with-graphs` first. Its step 2 example is edited in place to keep notes and tags joined by a typed edge, and four rules follow it: a node type per kind of thing, an edge type per relationship (owning included; only a top node hangs off `root` with a plain `++>`), a link between two of the app's own nodes is an edge and not an id, and nodes picked by their fields are a filter and not a loop.
- `pages-and-components` says its examples write bodies inline and that `neojac fmt --fix .` goes before `check`. `building-an-app` already says this, but agents that copied page examples met W3055 anyway.

### Results

Builds of the same app on 0.6.11. Every build got its docs through `NEOJAC_CARRIED`, so the only difference is the text. Released means the docs as released in v0.6.11.

| | Released | This PR |
| --- | --- | --- |
| Named edge types in the data model | 2, 2, 2, 1 | 9, 8, 9 |
| Connections that use a named edge | 3, 3, 3, 1 | 12, 12, 11 |
| Plain `++>` links, root included | 8, 7, 8, 7 | 1, 1, 2 |
| Quiz question linked to its concept by an edge | 0 of 4 | 3 of 3 |
| Edge references that filter by a field | 0 of 4 | 0 of 3 |

With the released docs only the note to concept and concept to concept links are named. With this PR every relationship is a named edge, and the only plain links left are `root ++> Course` and `root ++> Profile`, which the rule allows. All seven apps pass `neojac check` and `neojac fmt --check`.

The filter rule had no effect: no build in either column filters by a field. I left it in because it is right, but nothing here shows it working.

<details><summary>How the text got here, and every version's numbers</summary>

The rules went through four versions, each built three times. The second one tests whether builders only copy the example: its example is about authors, books and topics, nothing like the test app.

| | Released | 1: example about courses | 2: example about books | 3: books example folded into the skill's own | 4: this PR |
| --- | --- | --- | --- | --- | --- |
| Named edge types | 2, 2, 2, 1 | 6, 9, 6 | 7, 7, 7 | 3 | 9, 8, 9 |
| Plain `++>` links | 8, 7, 8, 7 | 2, 2, 2 | 0, 2, 2 | 13 | 1, 1, 2 |
| Quiz question edge | 0 of 4 | 0 of 3 | 0 of 3 | 1 of 1 | 3 of 3 |

Version 3 was built once. Folding the books example into the skill's own example dropped its one named ownership edge (`ada +>:Wrote:+> Book`), and the builder went back to `course ++> Note`. Asked which page had that shape, it pointed at `here ++> Note(text=self.text)` and said no page it read says whether ownership is a named edge or a plain link. Version 4 adds the one sentence that says so.

Edge declarations in this PR's three builds:

```
1:  HasNote: Course --> Note          HasConcept: Course --> Concept
    FromNote: Concept --> Note        Relates: Concept --> Concept
    HasQuiz: Course --> Quiz          Asks: Quiz --> Question
    Tests: Question --> Concept       HasChat: Course --> ChatLog
    HasSummary: Course --> SummaryRecord
2:  HasNote: Course --> Note          HasConcept: Course --> Concept
    FromNote: Concept --> Note        Relates: Concept --> Concept
    HasQuiz: Course --> Quiz          Asks: Quiz --> Question
    About: Question --> Concept       HasMsg: Course --> ChatMsg
3:  HasNote: Course --> Note          HasConcept: Course --> Concept
    FromNote: Concept --> Note        Link: Concept --> Concept
    HasQuiz: Course --> Quiz          Asks: Quiz --> Question
    Tests: Question --> Concept       HasChat: Course --> Chat
    HasReport: Course --> Report
```

The released-docs builds name two edges at most, for example `Mentions: Note --> Concept` and `Relates: Concept --> Concept`.

</details>

The page change was measured on the first six builds:

| | Released | First version |
| --- | --- | --- |
| W3055 lines met during the build | 12, 12, 16 | 10, 0, 0 |

The edited example and each form the rules show compile and run on 0.6.11, and `neojac python -I scripts/check.py` gives 79 checks, 0 failed, 9 left out.

### Limits

- One app, three or four builds a side. The edge counts do not overlap.
- The changes did not move everything: tests written unasked and `kind: str` fields on nodes look the same in every group, and the filter rule had no effect.
- Scored on our full list of 17 idiom rules, nothing else got better or worse except one: all three builds now make the quiz question a node, as the id rule asks, and all three keep its `kind` string and branch on it, which breaks "a node type per kind of thing". The same branch was there before on a plain object, so the habit is not new; the rule for it in this PR did not change it.
- This PR's three builds hit a usage limit after 19 minutes and were resumed in their own sessions to finish. The data model was written before the stop.
- I did not run the app's functional checks on these builds.
- After those builds I reworded two rules and did not rebuild. The id rule said "never an id", but the reference app keeps ids where the other node is out of reach (`ClawJob.tweet_id`, a job handed to the runner) and finds them with `jobj`, so it now says an id is for what leaves the graph. The filter rule said "one node by a field", and two builders read that as single lookups only, so it now says a filter gives every match and takes several conditions. Both forms compile and run on 0.6.11. The numbers above are for the wording before this change.
