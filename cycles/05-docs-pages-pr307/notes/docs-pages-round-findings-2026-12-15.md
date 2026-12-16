# Docs pages round: findings so far (2026-12-15)

## Usage (tools/page_usage.py over all builds)
- language/by-and-sem, 48 KB, 1148 lines (over the 30 KB output cap): 44 builds; read whole 38, sliced 26 (mostly lines 1-200 and 700-900), grep 29 for openai / plugin / model / conversation / message / ByEvent.
- language/modules-layers, 18 KB, 329 lines: 29 builds; 17 of them `head` (first 100-230 lines); almost never past line 230.
- language/edges, 7 KB, 267 lines: 32 builds; head/slice of the top; 14 greps for source / target / endpoint / del.
- language/modules-wiring, 24 KB, 486 lines: 31 builds; head 17 (first 100-200 lines); greps for test / annex / include.

## Interviews (five builders, files runs/2026-12-15-*/*/interview-pages.txt)
by-and-sem (larder3, plotkeeper1):
- Looked for: OpenAI setup ("The model plugins"), llm() arguments, result types, streaming event kinds, conversations, what happens with no key. All found, scattered (lines 1-100, 340-364, 591-900).
- Hard to find: what a ByError holds (no section; builders match substrings "401", "429", "timeout"); `neojac docs ByError` lands on the top of this page; the no-key behaviour is buried in the `key` row of the settings table; "A parameter the answerer takes whole" uses `e` before introducing it (unconfirmed).
- Not needed for app builders: Writing an answerer (By, Canned examples), Writing a model plugin, A file among the arguments, More than one model, the E1643 internals of @reads, visit ... by.
- Both proposed: keep syntax, what a by function does, result type, llm() argument table, tools short, rounds of tool calls, streaming events table, conversations, plugin settings table; move answerer and plugin-writing to their own page(s), files to apps/files, E1643 detail to @reads/decorators.
- Wrong: default openai model gpt-5-mini is retired (PLUGIN DEFAULT IN CODE: excluded, report to Jason); the "More than one model" example uses gpt-5-mini and gpt-5-nano (example values in docs: could use neutral placeholders).
modules-layers (larder3, moodlog base, focusdesk):
- Read only the first 120-230 lines. The page opens with a 17-box nested example; the simple case ("A project with no layers", up to ten at the top) comes after it. Move the simple case first.
- The whole example appears twice ("What a box says it is for" repeats it with a longer docstring): cut the second copy (3 of 3 said so).
- Unclear: the 1-to-4 row of the shape table ("no layer but one that holds a pattern"); whether a module placed by name needs an edge rule into a layer; `;` vs `|` (fmt rewrites `;` to `|`); a pattern only inside a layer, so a small project lists modules by name; a .ts/.js/.py file is placed by its path without extension (only on modules-wiring).
- Not needed: arch/code drawing details, quoted paths and E2310, the fixtures exception, deeper rows of the depth table.
modules-wiring (planboard1, moodlog base):
- The include bullet ("the consumer need not use them itself (no E1146)") never mentions tests, the main reason to need it.
- The per-language table row "none for import * as m, import "./m", require and import()" read as "import() gets no wire".
- Not needed for these apps: wires for one target (host.windows), C/C++/Rust rows, extension modules, E2205-E2208 detail.
- E2346's message suggests a plain wire where a test-only name needs include: COMPILER MESSAGE, excluded.
- Vite cannot resolve an npm import from a project .ts file outside eco/web: unclear if docs gap or tool; not covered by these pages.
edges (planboard1):
- Found everything (fields on edges, an edge's ends). Not needed: EBNF line, "The default edge" (GenericEdge), union-endpoint TypeError paragraph, edge abilities. Second full example repeats the first.
- `[edge i <-:E:<-]` (incoming edges with fields) is not on this page; it points to edge-references.
