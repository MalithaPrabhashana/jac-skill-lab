### Problem

Agents building apps read four docs pages more than any others, and those pages had gaps and a few wrong lines. The page on asking a model was also too long to read in one go.

`language/by-and-sem` was 48 KB. An agent's tool output stops at about 30 KB, so an agent that printed the page saw only its first two thirds. The last third held the model plugins, conversations and the rejected-forms table. Of the 44 builds that opened it, the rest read it in slices found by grep. `modules-layers` and `modules-wiring` put the common case late, and agents mostly read only the first 140 to 230 lines with `head`.

This PR splits by-and-sem into three pages, reorders the layers and wiring pages so the common case comes first, and fills the gaps agents hit when they used them. It also fixes four lines that are false on 0.6.11.

![42 builds, 26 interviews, 26 docs files changed, main vs PR scored blind. E1482: 6 of 6 builds on main, 0 of 4 on this PR. Tested the AI without a model: 1 of 2 on main, 2 of 2 on this PR. The 48 KB AI page is now 3 pages under the ~30 KB an agent reads. Blind code-quality score level: 94 to 95, 95 to 94.](https://raw.githubusercontent.com/MalithaPrabhashana/neojac/screenshots/screenshots/307-results.png)

### How I found it

The method was the same as #302: fresh Claude Code sessions (Opus 5.5) building apps on 0.6.11 from a request text alone, with each build's docs set by `NEOJAC_CARRIED` so only the text differs. I used four apps: a recipe web app with AI, a command-line planner, a command-line gardening assistant with tools, and a new one, a receipt reader that shows photos to a model, keeps a read-only chat, and must test without calling the model.

After each round I interviewed the builders about their own errors and the pages they opened (26 interviews). Builders on the old docs were also shown the new section and asked whether it would have stopped their error. That second question found most of the gaps fixed in the later commits. Every sentence added was compiled or run on 0.6.11 first.

### What changed

- `language/by-and-sem` (48 KB to 20 KB) keeps `by`, `sem`, tools, the result type and streaming. `language/llm` (new, 19 KB) has `llm()`, the plugins and their settings, conversations, usage, and a new "When a call fails: `ByError`" table. Each of its rows was produced against a local fake API. `language/by-answerers` (new, 16 KB) has writing an answerer or a model plugin. It also has a new section on standing in for the model in tests: keep the answerer in a `dyn By` global and assign a stand-in. No page showed `dyn By` before.
- `@reads` rules moved to `decorators.md` `### reads`, with the import, the case of a field read back out of a new object, reading edges being allowed, and a worked mistake and fix. The file-shown-to-a-model details moved to `apps/files`.
- `modules-layers`: the small-project case and a five-box example come first. It no longer contradicts itself on when layers are allowed: never required up to ten modules, required from eleven. It also covers E2206 and E2098.
- `modules-wiring`: the example comes first. It now says that a type used only in an annotation and an edge type used only in `+>:E:+>` must be wired, and that with `|` every consumer uses every name. The false sentence "one wire joins each provider to each consumer" is gone.
- `edges` is one example shorter. `variables` (`del`) points to disconnecting, and `edge-references` says commas mean "and" and there is no "or".
- `language-models-and-agents` skill: the E1643 row now gives the real causes and fix, and two new rows cover `dyn By` and tests without a model.
- About 20 links were updated, and `nav.json` was updated.

Fixed lines, each checked on 0.6.11:
- `apps/building.md`: `[llm] model` becomes `[llm.<plugin>] model` (E5158), and `ANTHROPIC_BASE_URL` becomes `JAC_LLM_ADDRESS` (nothing reads the first).
- `schema[T]()` is no longer listed as importable from `stdjac` (E1145).
- `coming-from-the-reference-design.md`: a method may be `by`.

### Results

I ran 21 builds against main (9e0eb473) and 21 against this branch, the same night, in four rounds. Each round tested the branch as it stood then. The branch is now rebased on bb12f691; the two commits that came in (#305, #306) touch other pages. All 42 pass `neojac check`. In rounds 1, 3 and 4, one scorer per app, who did not know which docs a build had, scored each build against the same 17 idioms as #302.

The idiom scores did not move. Code quality was already high after #302, and these pages were not where it was lost:

| | main | this branch |
| --- | --- | --- |
| Round 1 (first commit), 12 builds | 94 | 95 |
| Round 3 (after the interviews), 16 builds | 95 | 94 |
| Round 4 (final), receipt reader, 4 builds | 82 (100, 64) | 98 (96, 100) |

What the branch does change shows up in what builders did and said:

- A model answerer kept in a variable has to be typed `dyn By`. On main, all 6 receipt-reader builds hit E1482 for writing plain `By`. On the final branch none of the 4 did, and they used the documented `glob reader: dyn By` form.
- In round 4, both builds on the final branch tested the streamed chat through a `ByStreams` stand-in, and one passed its 8 stand-in tests first time. One of the two main builds did that. The other tested the chat with a plain generator and kept its data in SQLite with no graph at all, which is where its 64 comes from.
- Three builders fixed E1643 from the new skill row (a field or item read back out of a new object; build in locals) and kept `@reads`. On main the row says to drop it.
- In round 1, builders on the new pages read about half as much docs text (173 KB to 333 KB). Later rounds did not repeat that, because builders opened the new pages as well, so I am not claiming it.

Error counts swing too much between single builds to show a difference (one build alone had 172). Wiring errors did not drop. The interviews say why: builders write the code first and let `check` list what to wire. They knew the rule from `starting-a-project`, and E2018 and E1098 do not name the wire the way E2346 does.

<details><summary>Which changed pages builders used</summary>

Of the 21 builds on the branch, how many opened each changed page, and what else proves it:

| Page | Builds that opened it | Also proven by |
| --- | --- | --- |
| by-and-sem | 13 | its blocks run on 0.6.11 |
| llm | 14 | each ByError row produced against a fake API |
| by-answerers | 8 | the stand-in example passes `neojac test` with no key |
| decorators `### reads` | 1, plus 3 builders who fixed E1643 from the skill row | 4 main-docs builders judged the section; `# expect` blocks run |
| modules-layers | 7 | 4 main-docs builders judged it line by line; each rule checked |
| modules-wiring | 4 | the same 4 judged it; the example runs |
| edge-references | 5 | the filter rule checked |
| edges, variables | 2, 1 | blocks run |

The 26 interview transcripts and the per-build numbers are kept with the runs. I can attach them.
</details>

### Not changed here

These look like compiler or tool issues rather than docs:

- E2018 "unknown type" and E1098 "is not an edge", for a declared type or edge type that is only missing from a wire. E2346 names the wire to add; these two do not.
- E2346 in a test annex suggests a plain wire. That wire then fails `neojac build` with E1146; `include` is the fix.
- E1643, for a statement in an impl annex reached through a call, is reported at the called function's declaration, not at the statement.
- `@reads`: `for (i, c) in enumerate(row)` and `for (x, y) in zip(a, b)` over a parameter are E1643, while the same loop in a comprehension passes.
- `ByError` has only a message, so a program cannot tell a missing key from a timeout without matching English text. The `ByError` table in `llm` is for people reading a failure and says programs must not branch on the text.
- The `openai` plugin's default model, `gpt-5-mini`, was not available to the key builders used; each had to list the key's models to pick one.

`Part` and `PartKind` must be imported from `llm.contract`, while `apps/stdjac.md` says programs do not import contracts. The page no longer tells programs to do that; stdjac exporting them would remove the conflict.
