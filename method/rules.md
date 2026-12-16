# Idiom rules: core and graph

Draft 1, 2026-12-12. For review. No build has been scored against this list yet.

Each rule says when it applies. A rule that does not apply to an app scores "does not apply",
never "fail". Endpoints may be functions or walkers; neither form is scored.

## Sources, in order of trust

| # | Source | Used for |
|---|---|---|
| 1 | neojac's own tools: `neojac check`, `neojac fmt`, the lint rules page | What the language itself enforces |
| 2 | Jason's written rules: compiler repo `AGENTS.md` sections 6 and 9 (private repo, do not quote in public; my checkout is from 2026-11-23) | OSP and "use what Jac provides" |
| 3 | Jason's code: `examples/jaclang_org` and `examples/raylib_shooter` in the public repo | How the rules look in a real app |
| 4 | `jaseci-labs/trailwalker` (built on neojac 0.3.2) | Graph and walker use only. It keeps docstrings and has no impl files, so it is not a model for core style |

The shipped skills and docs are what we test, so they are not a source of style.

Status: **confirmed** = sources 1 to 3 agree. **partly** = one trusted source, or sources differ.
**open** = not safe to score yet.

## Core rules (every app)

| # | Rule | Applies when | Good | Bad | Source | Checked by | Status |
|---|---|---|---|---|---|---|---|
| C1 | The finished project is clean: `neojac check` and `neojac fmt --check` report nothing | Always | Both commands quiet | Errors or files that `fmt` would change | 1 | Script | confirmed |
| C2 | A module holds declarations; bodies are in its impl file | Always (part of C1, listed because it shapes every file) | `def total(xs: list[int]) -> int;` in `stats.jac`, `impl total { ... }` in `impl/stats.impl.jac` | Every body written inline in the module | 1, 3 | Script | confirmed |
| C3 | `archwire.jac` has real layers, with rules between them | More than a few modules, or more than one part (server and page, library and CLI) | `layer service { svc; }` `layer ui { ui.*; }` `edge Calls: service --> ui;` | `layer all { *; }` for a multi-part app | 3, 4 | Script | confirmed |
| C4 | A known record is an `obj` with typed fields | The shape is known when the code is written | `obj Tally { has done: int = 0; }` | `class`, or a `dict` with fixed keys passed around inside the program | 3 (0 `class` in both apps) | Script for `class`, judge for dicts | partly: Jason's code does use `dict[str, any]` at edges |
| C5 | A program's entry is `main(argv) -> int`, called from `with entry:__main__` | The app has a command-line program | `with entry:__main__ { sys.exit(main(sys.argv[1:])); }` | Logic at the top of `with entry`, no exit status | 3, 4 (both CLIs) | Script | confirmed |
| C6 | Tests are `test "..." { }` blocks run by `neojac test` | The request asks for tests, or the app has logic worth testing | `test "empty list totals zero" { assert total([]) == 0; }` | A hand-written test runner, or shell scripts that curl and grep | 3 (113 test blocks) | Script | partly: trailwalker has none in its repo |
| C7 | `jac.toml` declares what the project uses | The app uses npm packages, a model, or settings | `[npm.web.dependencies]`, `[llm.openai] model = "..."` | A hand-written `package.json`, a model name inside the code | 3, 4 | Script | confirmed |
| C8 | Use what Jac and its library provide | Always | `os.path.join(a, b)`, `str.split` | A hand-rolled path join, string splitter or file test | 2 | Judge | confirmed as a principle; needs concrete cases per app |

## Graph rules (only when the data is things joined by relationships)

| # | Rule | Applies when | Good | Bad | Source | Checked by | Status |
|---|---|---|---|---|---|---|---|
| G1 | A link between two nodes is an edge | Two node types refer to each other | `note +>:Mentions:+> concept;` | `has note_ids: list[str]` on `Concept` | 2, 3, 4 | Script finds id fields on nodes, judge confirms | confirmed |
| G2 | A relationship with its own meaning or data is a named edge, and the data sits on the edge | The link has a kind, a date, a weight, or there is more than one relation between the same node types | `edge Blocks: Task --> Task { has since: str = ""; }` | A plain `++>` plus a side dict that holds the link's data | 2, 3, 4 | Judge | confirmed. A plain `++>` for simple ownership (root to a top node) is fine |
| G3 | Things that behave differently are different node types | Code branches on what kind a node is | `node Num(Expr)`, `node Add(Expr)`, an ability per type | `has kind: str` and `if here.kind == "add"` | 2, 3 | Judge | confirmed. A `kind` label that is only shown or filtered on is fine |
| G4 | A fixed number of hops is an edge reference with a filter | The answer is one or two hops away | `[task ->:Blocks:-> [?:Task, done == False]]` | A loop over every node of a type with an `if` inside | 3, 4 | Script flags nested scan loops, judge confirms | confirmed |
| G5 | Unknown depth, early stop, or work per node type is a walker | The traversal has no fixed depth | `walker Blocked { can go with Task entry { ...; visit [->:Blocks:->]; } }` | A hand-written queue, stack or recursive function over edges | 2, 3, 4 | Script flags queue and recursion over edge refs, judge confirms | confirmed | NOTE 2026-12-14: the docs (graph-queries, "Graphs that are not trees") say bottom-up work on a graph with shared nodes is ordered explicitly, not done with walker exits. So totals through shared nodes (recipes in recipes) and ordering (a schedule) are not counted against G5; collect, search, stop early and prune still are. Open question for Jason. NOTE 2026-12-16: recursion is also right when the value depends on the route taken to a node (an allergen trail, a list of needs along a path); only a search that stops early or prunes counts against G5.
| G6 | A walk on a graph that can loop keeps a record of where it has been | G5 applies and the graph is not a tree | `if jid(here) in self.seen { return; }` | No guard: the walk never ends on a cycle | 3 (docs example compiled by neojac), 4 | Judge, plus a test with a cycle | confirmed |
| G7 | A walker's result is in its fields or typed `reports`, read by the function that spawned it | G5 applies | `def blocked(t: Task) -> list[Task] { return (t spawn Blocked()).found; }` | The walker prints, or writes to a `glob` | 3, 4 | Judge | confirmed |
| G8 | Top-level nodes hang off `root`, found again by a query | The graph is kept or looked up by name | `found = [root --> [?:Project, name == called]];` then create if empty | A `glob` dict or list that indexes the nodes | 3, 4 | Judge | confirmed |
| G9 | Flat data stays flat | A record, a list, a lookup table, a numeric loop | `obj`, `list`, `dict` | Nodes and edges for data with no relationships | 2, 3 (`raylib_shooter` has no nodes) | Judge | confirmed |

## Left open on purpose

| Question | Why it is open |
|---|---|
| Look up a node by id with `jobj(id)`, or by searching the caller's own graph? | Jason's app uses `jobj`. 16 of our 18 StudyGraph builds search under the caller's `root`, which also guarantees the node is the caller's. Whether `jobj` alone is safe depends on access rules I have not verified. Not scored. |
| `enum` or plain strings for a small fixed set of values? | Neither reference app uses enums much (2 and 0). Not scored. |
| Comments and docstrings | The tool removes them in every project not marked `human_mode`. Covered by C1, no rule of its own. |
| Endpoint as a walker or as a function | Both are fine (decided 2026-12-12). Not scored. |

## What I checked and what I did not

- Read: `AGENTS.md` sections 5, 6, 9, 10; `jaclang_org` (social graph, docs graph, CLI, archwire, jac.toml);
  `raylib_shooter` (archwire, jac.toml only); trailwalker (graph, engine walkers, AI functions, CLI, archwire);
  the docs pages `object-spatial`, `graph-queries`, `walkers`, `coming-from-python`, `lint`.
- Counted over all files: `class`, `test` blocks, impl blocks, node inheritance, id fields on nodes.
- Not done: C1 has not been run on a finished build. My two trial runs on copies without their
  installed packages failed for that reason, so they say nothing about the builds.
- Not read: the shooter's game code, the compiler's own source beyond counts, any mobile or desktop code.
- The rule list is mine alone. Nobody who owns the language has reviewed it.
