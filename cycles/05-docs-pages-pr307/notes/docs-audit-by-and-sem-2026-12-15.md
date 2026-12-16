# by-and-sem.md: restructuring proposal (audit, 2026-12-15)

Repo: neojac-public-wt-pages at 9e0eb473 (main). Page: docs/language/by-and-sem.md, 48,100 bytes, 1148 lines.
Binary: neojac 0.6.11 (8f062de6de8e). Scratch checks: /private/tmp/claude-501/s/974061203881/scratchpad/audit2/bs/
No repo file was edited. No model was called.

The 30 KB output cap cuts the page at line 714 (inside "The model plugins" settings table). Everything after
that is invisible on a whole-page read: More than one model, Writing a model plugin, Streaming, Conversations,
What a call used, sem, What is rejected, Differences. That matches the slices builders took (700-900).

All 23 jac blocks on the page are still correct on 0.6.11: the 8 with ```output print it exactly, the 4 unchecked
ones pass `check`, and the 11 `# expect` blocks give the stated codes.

## 1. Section map

Who: B = app builder, P = plugin or answerer writer, R = language reference reader.

| Lines | Section | Lines / bytes | Who | Notes |
|---|---|---|---|---|
| 1-5 | front matter | 5 / 1116 | all | `keywords` decide what `neojac docs <word>` prints (checked: `docs --json ByError` gives `kind: keyword`, page by-and-sem) |
| 6-20 | # By and sem (intro) | 15 / 874 | B R | typo line 19 "a answerer" |
| 21-51 | ## Syntax | 31 / 1413 | R (B for the sem target table) | |
| 52-72 | ## What a `by` function does | 21 / 1145 | R B | introduces `e` (line 54) |
| 73-95 | ### A method answered `by` | 23 / 580 | B | |
| 96-166 | ## Tools | 71 / 2330 | B | |
| 167-232 | ### Tools that only read: `@reads` | 66 / 2493 | B (167-199), R (200-232: E1643 rules) | 200-232 repeats diagnostics/e16.md E1643 |
| 233-301 | ### A parameter the answerer takes whole | 69 / 2188 | B needs 3 lines; the `Canned` example is P | uses `e` from line 54 and `ByCall.shows` / `call.decode` from line 461 before they are introduced |
| 302-354 | ### A file among the arguments | 53 / 2494 | B (302-327), R/P (328-354) | |
| 355-365 | ### The result type | 11 / 564 | B R | |
| 366-460 | ## A `by` function that streams | 95 / 3239 | B (tables, endpoint), P (`Echo` ByStreams example 377-418) | |
| 461-595 | ## Writing an answerer: `By` | 135 / 5339 | P (B only for the `ByUsage` table 495-510) | |
| 596-664 | ## Asking a model: `llm` | 69 / 3570 | B | ByError rules are one sentence, 660-663 |
| 665-681 | ### Rounds of tool calls | 17 / 860 | B | |
| 682-748 | ### The model plugins | 67 / 4046 | B | cut by the 30 KB cap at 714 |
| 749-820 | ### More than one model | 72 / 2924 | B (some) | example model IDs gpt-5-mini, gpt-5-nano |
| 821-850 | ### Writing a model plugin | 30 / 2024 | P | |
| 851-862 | ### Streaming | 12 / 493 | B | second streaming section; event order only |
| 863-936 | ### Conversations | 74 / 2918 | B | |
| 937-949 | ### What a call used | 13 / 694 | B | |
| 950-974 | ## What `sem` strings are read by | 25 / 1424 | B R | |
| 975-1119 | ## What is rejected (table 975-993, 11 expect blocks 994-1119) | 145 / 3662 | B (table), R (blocks: doc tests) | |
| 1120-1142 | ## Differences from Python and from the reference design | 23 / 1443 | R (porters) | repeats start/coming-from-the-reference-design.md |
| 1143-1148 | ## See also | 6 / 267 | all | |

## 2. Proposed split

### Why not two pages (one 25 KB page plus a writer's page)

Moving out only the writer material (answerers, model plugins, the Canned/Echo examples, Differences, the E1643
rules, the File detail) leaves about 35 KB of what builders read, about 33 KB without the expect blocks. Getting
that under 25 KB means cutting builder content (the settings table, conversations, more than one model). So the
proposal is three pages, split by topic: the language form (`by`, `sem`), the built-in `llm`, and writing your own.
Each is under 25 KB, so an agent sees each whole page in one read. A builder reads two pages, `by-and-sem` and
`llm`, both whole, where today it reads one page cut off at line 714.

Sizes below are measured from the current line ranges, plus estimates for new text.

### Page A: language/by-and-sem.md, "By and sem" (about 19 KB, about 470 lines)

Keeps the language: what `by` and `sem` mean, tools, the result type, streaming, what is rejected.

| Keep | From lines | Change |
|---|---|---|
| intro | 6-20 | fix "a answerer"; add one line: "The built-in `llm` and its settings: [Asking a model](llm.md)." |
| Syntax | 21-51 | none |
| What a `by` function does, A method answered `by` | 52-95 | none |
| Tools | 96-166 | none (optionally trim the `ByTool` list example 122-158) |
| Tools that only read: `@reads` | 167-199 | keep the paragraph and example. Replace 200-232 with one paragraph: "The compiler holds the declaration: a `@reads` function that assigns a name outside the call, changes an object it did not make or changes the graph is E1643 ([Decorators](decorators.md#reads)). Leaving `@reads` off is always safe." Rules move to decorators.md |
| A parameter the answerer takes whole | 233-243 | rewrite to 4 lines with no `e` and no `Canned` (text below). Example 244-301 moves to Page C |
| A file among the arguments | 302-327 | keep the intro and the receipt example, plus 3 bullets: the name substitution (`file-1`), "the file's `id` is never shown", and "a file the model cannot read raises `ByError` before any request". The rest (328-354) moves to apps/files.md |
| The result type | 355-365 | none |
| A `by` function that streams | 366-376, 419-460 | the `Echo` example (377-418) moves to Page C. Merge in "### Streaming" (851-862): the order of events, said once here. Link to the `llm` page for the streaming example with tools |
| What `sem` strings are read by | 950-974 | none |
| What is rejected | 975-1119 | keep the table and the 11 expect blocks (1.9 KB). No diagnostics page has a `by`-specific example for E0033, E1229, E5090, E1053, E5158 or E2366, so these are the only doc tests of the table. Move the E5158 and E2366 rows to Page B |
| See also | 1143-1148 | add llm.md and by-answerers.md |

Rewrite for "A parameter the answerer takes whole" (replaces 233-301):

```markdown
### A parameter the answerer takes whole

A parameter passed whole to the answerer as a keyword argument, as `history` is in
`def chat(message: str, history: list[Message]) -> str by llm(conversation=history);`, is the
answerer's, not the model's: it is not among the arguments sent as JSON, its `sem` is not sent, and
the answerer gets the caller's own object, so what it appends the caller sees. A parameter inside a
larger expression (`tools=[r.read_file]`) is still an argument. ([An answerer of your own](by-answerers.md#a-parameter-the-answerer-takes-whole) shows what `ByCall` holds.)
```

Front matter keywords kept on A: `by`, `sem`, `semantic string`, `tools`, `tool use`, `agent`, `ByTool`,
`ByEvent`, `ByEventKind`, `ByEnd`, `media`, `image`, `PDF`, `vision`, `multimodal`; grammar `sem_def`, `by_expr`.

### Page B (new): language/llm.md, "Asking a model: llm" (about 19 KB, about 400 lines)

Everything about the built-in `llm`, the plugins and their settings. Name it `llm.md` so `neojac docs llm`
gives this page by its path (the docs command resolves a page by the last part of its path). If the docs tree
wants a `by-` prefix for siblings, `by-llm.md`; the anchors below are the same either way.

| Section | From lines | Change |
|---|---|---|
| intro + `llm` example + argument table | 596-664 | the page's top; the ByError sentence (660-663) becomes the new section |
| NEW ### When a call fails: `ByError` | new | text in section 4 below (about 1.7 KB) |
| ### Rounds of tool calls | 665-681 | link `@reads` to by-and-sem.md#tools-that-only-read-reads |
| ### The model plugins | 682-748 | fix the `timeout` row (section 5). Optionally drop the Gemini 2.5/3 sentence (section 5) |
| ### More than one model | 749-820 | placeholders for the example model IDs (section 5); 816-820 (E5158/E2366 prose) shortened to the two rows of a small "What is rejected" table at the end of this page |
| ### Conversations | 863-936 | add "A call that raises adds nothing to the list." Say where `Part` and `PartKind` come from (section 5) |
| ### What a call used | 937-949 + `ByUsage` table 495-510 | the `ByUsage` table moves here from "Writing an answerer"; builders read it for `cost` |
| ### What is rejected | 975-993 rows E5158, E2366 | moved from Page A |
| See also | new | by-and-sem.md, by-answerers.md, apps/plugins.md, reference/jac-toml.md |

Front matter keywords moved to B: `llm`, `LLM`, `language model`, `AI`, `ByError`, `ByUsage`, `cost`, `rates`,
`on_usage`, `latest_turns`, `IterationContext`, `Effort`, `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `JAC_LLM_KEY`,
`JAC_LLM_ADDRESS`, `JAC_LLM_MODEL`, `anthropic`, `openai`, `Gemini`, `pdf_part`, `more than one model`,
`llm.models`, `a model's class`, `model router`, `model tiers`. Add `Message`, `IterationAction`,
`conversation`, `system_prompt` (`neojac docs Message` and `neojac docs Shown` name nothing on 0.6.11).

### Page C (new): language/by-answerers.md, "Answerers and model plugins of your own" (about 12 KB)

For plugin and answerer writers; no app builder needs it.

| Section | From lines |
|---|---|
| short intro: a class conforming to `By`, `ByStreams` or `ByChooser` answers a `by` | new, about 0.4 KB |
| ## Writing an answerer: `By` (table, paragraph, Canned example, Wrong/CodecError example) | 461-494, 511-595 (fix the `schema[T]()` row, section 5) |
| ### A parameter the answerer takes whole (the `Canned` with `notes` example) | 244-301 |
| ## An answerer that streams: `ByStreams` (the `Echo` example) | 377-418 |
| ## Writing a model plugin | 821-850 |
| ## Differences from Python and from the reference design | 1120-1142 (or cut to 3 lines pointing at start/coming-from-the-reference-design.md, which says the same) |

Front matter keywords moved to C: `By`, `ByCall`, `ByStreams`, `ByChooser`, `ByChoice`, `Model`,
`ModelRequest`, `ModelReply`; add `Shown`, `Reads`, `Stop`.

### Moves to existing pages

| What | From | To | Size |
|---|---|---|---|
| The E1643 rules for `@reads` (what the compiler follows, the call's own objects, destructors, what is the declaration's word) | 200-232 | language/decorators.md, a new `### reads` after `### fast_math` (anchor `#reads`), as `align`, `packed` and `fast_math` have. flow-for.md already sends `@reads` readers to decorators.md#the-facts, so the rules serve both users there | +1.5 KB (15.8 to 17.3 KB) |
| File detail: "the file's id is never shown" reasoning, `ByCall.files`, keeps nothing, plugin limits, a tool's result holding a `File`, a `File` in a result is refused, `visit ... by` shows files, a page's `File` | 328-354 | apps/files.md, a new `## Shown to a model` after "Who may read a file" (anchor `#shown-to-a-model`), replacing the bullet at files.md 99-101 | +1.6 KB (15.6 to 17.2 KB) |

Do not move anything into apps/plugins.md: it is 43,850 bytes, already over the cap.

### Link updates

Inbound links to by-and-sem.md (grep of docs/, every one listed):

| File:line | Today | After |
|---|---|---|
| nav.json:199 | `language/by-and-sem.md` | keep; add `{"title": "Asking a model: llm", "page": "language/llm.md"}` and `{"title": "Answerers of your own", "page": "language/by-answerers.md"}` after it |
| start/primer.md:574 | `neojac docs by-and-sem` | `neojac docs by-and-sem` and `neojac docs llm` |
| language/principles.md:20 | by-and-sem.md ("Which model") | llm.md |
| language/decorators.md:89 | by-and-sem.md#tools-that-only-read-reads | keep (anchor stays); point the E1643 rule text at the new `#reads` below it |
| language/visit.md:29 | by-and-sem.md | keep |
| language/visit.md:211 | by-and-sem.md#a-file-among-the-arguments | keep (anchor stays) or ../apps/files.md#shown-to-a-model |
| language/visit.md:314 | by-and-sem.md (sem) | keep |
| language/visit.md:325 | by-and-sem.md#asking-a-model-llm | llm.md |
| language/impl.md:33, :608 | by-and-sem.md | keep |
| language/reflection.md:251, :344, :438 | by-and-sem.md | keep |
| skills/language-models-and-agents/SKILL.md:22 | `neojac docs by-and-sem # by, sem, tools, streaming, conversations, every argument of llm()` | two lines: `neojac docs by-and-sem # by, sem, tools, streaming` and `neojac docs llm # every argument of llm(), ByError, the plugins, conversations` |
| same, :139 | by-and-sem, "The model plugins" | `neojac docs llm`, "The model plugins" |
| same, :142 | by-and-sem, "More than one model" | `neojac docs llm`, "More than one model" |
| same, :219 | by-and-sem: llm() arguments, settings, ByUsage, Message, latest_turns, an answerer or plugin of one's own, visit by llm | `neojac docs llm` for the first five; `neojac docs by-answerers` for an answerer or plugin; `neojac docs visit` for visit by |
| skills/porting-from-the-reference-design/SKILL.md:173 | `neojac docs by-and-sem` (rates, latest_turns) | `neojac docs llm` |
| apps/plugins.md:224 | by-and-sem.md#more-than-one-model | llm.md#more-than-one-model |
| apps/plugins.md:346, :347 | by-and-sem.md#the-model-plugins | llm.md#the-model-plugins |
| apps/index.md:207 | by-and-sem row | keep the row; add a row for llm.md (`neojac docs llm`) |
| apps/building.md:502, :511 | by-and-sem.md | llm.md#the-model-plugins (and fix the two errors in section 5) |
| apps/stdjac.md:37 | by-and-sem.md#asking-a-model-llm | llm.md |
| apps/stdjac.md:60 | by-and-sem.md (By, ByCall, ...) | by-answerers.md |
| apps/stdjac.md:61 | by-and-sem.md (LLM, Effort, Message, ...) | llm.md |
| apps/stdjac.md:75 | by-and-sem.md (llm.contract) | by-answerers.md#writing-a-model-plugin |
| apps/files.md:100 | by-and-sem.md#a-file-among-the-arguments | becomes the new `## Shown to a model`; link back to by-and-sem.md#a-file-among-the-arguments |
| reference/jac-toml.md:466 | by-and-sem.md#more-than-one-model | llm.md#more-than-one-model |
| reference/environment.md:102 | by-and-sem.md | llm.md#the-model-plugins |
| reference/diagnostics/e16.md:679 | by-and-sem.md#tools-that-only-read-reads | keep |
| reference/diagnostics/e22-4.md:1403 | by-and-sem.md#more-than-one-model | llm.md#more-than-one-model |
| reference/diagnostics/e51.md:795 | by-and-sem.md#more-than-one-model | llm.md#more-than-one-model |
| reference/diagnostics/e01-2.md:423 | by-and-sem.md (E0156) | keep |
| reference/diagnostics/e21-2.md:362 | by-and-sem.md (E2198) | keep |

No source outside docs/ names by-and-sem (grep of the whole repo), so no compiler message changes.

Links inside the page that become cross-page:

| Line | Link | After |
|---|---|---|
| 341, 498, 793, 943 | #the-model-plugins | from Page A: llm.md#the-model-plugins; inside Page B unchanged |
| 616, 988 | #more-than-one-model | inside Page B unchanged; from Page A's table row (moved) n/a |
| 650 | #tools | from Page B: by-and-sem.md#tools |
| 672 | #tools-that-only-read-reads | from Page B: by-and-sem.md#tools-that-only-read-reads |
| 655 | #conversations | inside Page B unchanged |
| 935 | #a-parameter-the-answerer-takes-whole | from Page B: by-and-sem.md#a-parameter-the-answerer-takes-whole |
| 474, 476 | #tools, #a-by-function-that-streams | from Page C: by-and-sem.md#... |
| 64, 66, 18, 31, 175, 349, 981, 985 | | stay on Page A |
| 824 | ../apps/plugins.md#what-a-plugin-imports | moves with "Writing a model plugin" to Page C, same target |

Run `neojac docs --check` after the edit; it lists links that lead nowhere.

## 3. Duplicates

1. Tools. Skill step 2: "A tool is an ordinary typed function with a `sem`, given in the `by` call: `by llm(tools=[add_task, list_tasks])` ... **Tools are values, `ByTool`s** (from `stdjac`): a module may keep `glob TOOLS: list[ByTool] = [add_task, list_tasks];`". Page 96-104: "A tool is a `ByTool` ... **A function, or a method of an object, given where a `ByTool` is taken is its tool.**" and 119-121 "A `ByTool` is a value like any other. A module keeps a list of them". Fine as reference vs playbook; no action.
2. `@reads` rules. Page 216-220: "An object is the call's own when every value bound to its local is made there: a display (`[]`, `{}`), a comprehension, a constructor call, `list()`, `set()`, `sorted()`, or a list joined, repeated or sliced." reference/diagnostics/e16.md (E1643): "An object is the call's own when every value bound to its local is made there: a list, dict or set display, a comprehension, a constructor call, `list()`, `set()`, `sorted()`, or a list joined (`a + b`), repeated or sliced." Same rule, twice. Action: move to decorators.md `### reads`; e16 keeps its own copy (a diagnostic page is per code).
3. Streaming, twice inside the page. 366-438 ("An event is a `ByEvent`. Its `kind` ... says which of its fields it carries") and 851-862 ("The events of one call, in order: for each request it makes: a `TEXT` for each piece ..., then a `USAGE` ..."). Skill step 3: "`TEXT` pieces, a `TOOL_CALL` and a `TOOL_RESULT` for each tool it runs, a `USAGE` after each request, then `DONE`". Action: one streaming section on Page A.
4. Conversation example. Page 888-923 (stream, `conversation=history`, `tools=[lookup]`, `on_usage`) and the skill's `agent.jac` (stream, `conversation=history`, `tools=[add_task, list_tasks]`, `ByError`). Both show the same loop; the skill's is better (it catches `ByError`). Action: keep the page's (it shows `on_usage`), add the `except ByError` lines.
5. What is rejected vs skill "Mistakes to expect". Page: "E0033 | A `by` function with no return type", "E1229, E0109 | A `by` function whose result type has no JSON schema", "E1643 | A `@reads` function that changes what it did not make". Skill: "E0033 | A `by` function with no result type", "E1229, E0109 | A result type with no JSON schema", "E1643 | A `@reads` tool changes something". Fine (skill adds the fix); no action.
6. `ByChooser`/`ByChoice`. Page 467-475: "`ByChoice` | The choice a chooser is asked to make: `name: str`, `asker: dict[str, any]`, `at: dict[str, any]`, `options: list[dict[str, any]]`, `files: dict[str, any]`". visit.md:211: "`ByChoice` | What is to be chosen: `name: str`, `asker: dict[str, any]`, `at: dict[str, any]`, `options: list[dict[str, any]]`, and `files: dict[str, any]`". Action: Page C row links to visit.md instead of repeating the fields.
7. Differences. Page 1124-1127: "Which model `llm()` asks is the project's `llm` plugin, in `jac.toml`, where the reference design's byllm names a model in source". start/coming-from-the-reference-design.md:274-277: "Which model answers is not said in source: it is the project's `llm` plugin and its settings". Page 1128-1132 (`mark_serialize`, `parallelize`) repeats that page's line 130; page 1139-1141 (`sem x is`) repeats its line 45. Action: Page C keeps a 3-line pointer.
8. More than one model. Page 788-797: "**`[llm.models.<Class>]` binds a class to a plugin.** `plugin` names it, and the table's other keys are that plugin's settings". apps/plugins.md 219-225 ("### A class's plugin": "Each is a class of the program that derives from stdjac's `LLM`, and a table named for the class binds it"), and reference/jac-toml.md:466 ("Binds a class of the program that derives from `LLM` to a plugin of its own: `plugin`, a string, names it, and every other key is a setting of that plugin"). Three statements; fine as reference rows. No action beyond the link change.
9. Files. Page 340-341: "**Showing a file keeps nothing.** A `File` made to be shown once is never written anywhere". apps/files.md:99-101: "**Showing a file to a model keeps nothing.** A `File` in a `by` function's arguments is given to the model as the file it is". Action: one copy, in files.md's new section.
10. Key and model. Page `key` row (747): "Without one, `anthropic` raises `ByError`, and `openai` sends none". Skill step 4: "Without it a call raises `ByError` (`ANTHROPIC_API_KEY isn't set`), a streamed call where its first event is read." The skill has the message, the page does not. Action: the new ByError section carries the message.

## 4. Missing

### What a `ByError` holds (builders asked; no section today)

Source: `obj ByError(Exception) {}` at abstractions/llm/contract.jac:100. It has no fields: a message and nothing
else. Checked on 0.6.11 (`bs/t1.jac`): `str(ByError("the model's API answered 429: slow down"))` is the message,
`e.args` the one-item tuple. Builders who match `"401"`, `"429"` match the status in the message. Builders who
match `"timeout"` match nothing: Python's timeout message is `timed out`.

Proposed text, Page B, after the argument table (replaces lines 660-663):

```markdown
### When a call fails: `ByError`

A call raises `ByError` (from `stdjac`) when it gets no answer of its type. A `ByError` is an
exception with a message and nothing else, no status or kind field: a program tells failures apart
by `str(e)`.

| `str(e)` | When |
|---|---|
| `ANTHROPIC_API_KEY isn't set` | The `anthropic` plugin has no key where the call runs. The program starts; its first call raises |
| `the model's API answered <status>: <body>` | The API refused the request: 400 (a bad request, or a model it does not serve), 401 (a wrong key, or `openai` with no key against a provider that needs one), 403, 404, and 408, 409, 429 or 5xx once the plugin's `retries` are used up (0 by default) |
| `the model's API can't be reached: <reason>` | No connection, or no reply within `timeout` (`<reason>` then says `timed out`) |
| `the model's API failed: <message>` | The API reported an error in the middle of a streamed reply |
| `<function>: the model declined this request` | The model refused |
| `<function>: the model's reply doesn't fit its result (<why>): <reply>` | The reply did not decode as the result type after `max_output_retries` corrections; `<reply>` is its first 300 characters |
| `<function>: file-1 is <type>, which the model does not read: ...` | A `File` the model's plugin does not take, or too many bytes or files. No request is made |
| `[llm.anthropic] rates: ...`, `[llm.openai] pdf_part is ...` | A bad setting in `jac.toml`, at the first call |

A streamed call raises it where its events are read. A call that raises adds nothing to its
`conversation`.
```

Source lines for each row:
- key: abstractions/llm/anthropic/impl/model.impl.jac:157-158 (`if self.given_key == "" { raise ByError(self.key.variable + " isn't set"); }`); openai sends no header when the key is empty, openai/impl/model.impl.jac:193-195.
- answered: anthropic/impl/model.impl.jac:176-182, openai/impl/model.impl.jac:206-212 (retry set 408, 409, 429, >= 500; `retries` default 0 at anthropic/model.jac:38, openai/model.jac:38).
- can't be reached: anthropic :184-187, openai :214-217 (`except OSError`; a timeout in `urlopen` is an OSError).
- failed: anthropic :254-256, openai :246-249.
- declined: stdjac/impl/llm.impl.jac:206-207 (`Stop.REFUSED`).
- doesn't fit: stdjac/impl/llm.impl.jac:285-293 (`text[:300]`).
- files: stdjac/impl/llm.impl.jac:57-90, called while the first message is built, before the first `ask` (:157).
- settings: anthropic :140-153, openai :169-187 (raised in `open`).
- conversation untouched on failure: `kept.extend` only at stdjac/impl/llm.impl.jac:262 and :281, both just before the DONE event.

Caveat to resolve before writing the `timeout` row (see section 6): a streamed reply that stops for longer than
`timeout`, or a connection cut mid-reply, raises the runtime's `TimeoutError` / `OSError`, not `ByError`
(anthropic :200, :302-313; openai :233, :356-367 read outside the `try`). If that is not fixed first, add:
"A streamed reply that goes silent for longer than `timeout` raises `TimeoutError`, not `ByError`."

### Other gaps builders hit

- Where the no-key behaviour is: today only in the `key` row (747). The ByError table puts it first.
- Where to set the key for a served app: the skill says "the server's for an app (a page's call runs there)"; the page does not. One line in Page B's plugins section.
- A model ID with a dot or a slash in `rates` must be quoted: `rates = { "openai/gpt-oss-120b" = [...] }`. TOML bare keys take only letters, digits, `-` and `_`; Together and OpenRouter IDs have `/`. One sentence after the `rates` example.
- A conversation is unchanged when the call raises (source above). One sentence in Conversations.

## 5. Wrong or stale

On by-and-sem.md:

1. Line 19: "has a answerer choose" should be "has an answerer choose".
2. Line 484: `schema[T]()` is in the table of names "A program imports ... from `stdjac`" (line 465-466). On 0.6.11 `import from stdjac { schema }` is E1145 "module 'stdjac' has no 'schema'" (bs/t2.jac). stdjac/surface.toml has no `schema`. It is `stdjac.by`'s `def:pub schema[T]` (stdjac/by.jac:78); `import from stdjac.by { schema }` checks and runs (bs/t4.jac), though surface.toml says "A program never names one of those modules". Fix: drop the row, or say "`schema[T]()` (stdjac's `by` module)" once the team decides (section 6).
3. Lines 870-876, Conversations table: lists `Part` and `PartKind` right after "(`Message` is imported from `stdjac`)". `import from stdjac { Part, PartKind }` is E1145 (bs/t1.jac first run). They are `llm.contract`'s: `import from llm.contract { PartKind }` checks and runs, in a script and in a `neojac create` project (bs/t3.jac, bs/p2). Fix: "`Part` and `PartKind` are `llm.contract`'s: `import from llm.contract { PartKind }`", or export them (section 6).
4. Line 742, `timeout` row: "Seconds one request may take". The plugins pass it to `urllib.request.urlopen(req, timeout=...)` (anthropic/impl/model.impl.jac:175, openai :205), which limits each wait on the socket (to connect, and each read), not the whole request. A streamed reply may run far longer. Fix: "Seconds the API may stay silent: to connect, and between the pieces of a reply".
5. "More than one model" example (775-785): `model = "gpt-5-mini"` and `model = "gpt-5-nano"` are example values that builders report as retired. Replace with placeholders: `model = "<a model your key can use>"` and `model = "<a small, fast model>"`, as the skill does (SKILL.md:134). Same for the Gemini example `model = "gemini-3-flash-preview"` (line 697), a preview ID: `"<a Gemini model>"`. The `rates` numbers in the example at 750-754 (`[2.0, 10.0, 0.1, 2.5]`) read as prices; say "example numbers".
6. Line 727-728: "Gemini 2.5 refuses tools and a schema in one request; Gemini 3 takes them." A provider's behaviour, dated, with nothing in the repo to check it against. Drop it, or keep it in Page C. Not proven wrong.
7. "A parameter the answerer takes whole" (233-301): uses `e` (defined at line 54) and `call.shows`, `call.decode`, `ByCall.args`, `arg_docs` (defined at 461-494) before they are introduced. Confirms the builders' point. Fix is the rewrite in section 2.
8. Two streaming sections (366-460 and 851-862); see section 3.
9. Line 660-663 ByError sentence: correct but incomplete; replaced by section 4's table.

Checked and correct on 0.6.11: all 23 examples; E5158 for a table naming no class and for one with no `plugin`; E2366 for a class deriving from two bound classes (bs/p2); E2234 on `import from stdjac { llm }` (bs/t7.jac); E1229 for a static method, generic, `async` and generator tool and a `dict[int, str]` result (bs/t6.jac); `ByUsage.add` (cost summed, `None` when one side is unpriced, `model` taken; bs/t1.jac); the enum `sem`s in the schema description (bs/t4.jac); both plugins' defaults in the settings table against abstractions/llm/*/model.jac; retry statuses and the 2, 4, 8 s backoff; `llm`'s argument table against stdjac/llm.jac:38-70; interface version 3 (abstractions/llm/jac.toml).

On other pages (found while checking links; not this page's edit, but wrong):

10. apps/building.md:502: "The model `by llm()` asks | `[llm] model`". On 0.6.11 `[llm] model = "x"` is E5158 "`llm` has no settings of its own, and a plugin's setting is written under the plugin it is of, [llm.<plugin>]" (bs/p2). Fix: `[llm.<plugin>] model`.
11. apps/building.md:510-511: "`ANTHROPIC_API_KEY` and `ANTHROPIC_BASE_URL`". Nothing in the repo reads `ANTHROPIC_BASE_URL` (grep: the one hit is this line). The address variable is `JAC_LLM_ADDRESS`. Fix: `ANTHROPIC_API_KEY` and `JAC_LLM_ADDRESS`.
12. start/coming-from-the-reference-design.md:278: "Only a module-level function may be `by`". A method may be: by-and-sem's "A method answered `by`" example (line 80) checks clean on 0.6.11 (bs/b01_L80.jac), and the skill says so too. Fix: "A function or a method may be `by`".

## 6. Compiler, runtime and tool issues (not docs edits)

1. The `openai` plugin's default model is `gpt-5-mini` (abstractions/llm/openai/model.jac:35), which builders report as retired. The docs table states what the code does. Report to Jason; the docs follow the code.
2. `ByError` has no fields (abstractions/llm/contract.jac:100), so programs match substrings of the message to tell a bad key (401) from a rate limit (429) from a timeout. A `status: int` (0 when there was no reply) and a kind (`KEY`, `REFUSED`, `LIMIT`, `UNREACHABLE`, `DECLINED`, `NO_FIT`, `FILE`, `SETTING`) would let them branch on data.
3. A streamed reply that goes silent past `timeout`, or a connection cut mid-reply, raises the runtime's `TimeoutError` / `OSError`, not `ByError`: `read_events` calls `r.readline()` outside the `try` in `post` (anthropic/impl/model.impl.jac:200, :302-306; openai :233, :356-360). Same for a non-streamed body: `json.loads(r.read())` at anthropic :313, openai :367, so a gateway's HTML error page raises `JSONDecodeError`. A program that catches only `ByError` (as the skill's agent does) dies. From source; not run (a local server that stalls would show it).
4. The E1229 messages for a `by` result type or a tool with no schema are internal: `by_call() cannot be specialized for tuple[int, int], File, f=pair` and `by_tool() cannot be specialized for File, f=s` (bs/b16, bs/t6.jac). They name `File`, which the code does not use, and are followed by a cascade of E0109, E0033, E1248 and E1053 located in ~/Library/Caches/neojac/carried/.../rt/stdjac/impl/by.impl.jac and codec.impl.jac. The useful message (`a `by` result's type has no JSON schema: no any, bytes, tuple, walker or function value`) is the third line.
5. `neojac docs ByError` (and `llm`, `LLM`, `on_usage`, `JAC_LLM_MODEL`, `llm.models`, `ByEvent`) prints the page from its top: a keyword maps to a page, not to a section. Pointing a keyword at its section would make even the current page usable. `neojac docs Shown` names nothing: `Shown`, `Message`, `Part`, `PartKind` are no keywords.
6. stdjac's surface (stdjac/surface.toml) has `Message` but not `Part` and `PartKind`, which a program needs to read a kept conversation's parts, and not `schema`, which the page tells answerer writers to use. Either export them or the docs say `llm.contract` / `stdjac.by` (section 5).
7. `E5090` for `by` on an ability or an `impl` says "neojac does not support ... yet", which reads as planned; the page lists it as rejected. Minor wording question.
