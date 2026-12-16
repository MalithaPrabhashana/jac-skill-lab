# Proposal: modules-layers, modules-wiring, edges (audit 2026-12-15)

Repo: neojac-public-wt-pages at 9e0eb473 (main). Every claim marked "proven" was run on
`neojac 0.6.11 (macos-aarch64, 8f062de6de8e)`. Test projects are under
`/private/tmp/claude-501/s/974061203881/scratchpad/audit2/wl/` (named per test below). No repo
file was edited.

## 0. Summary of sizes

| Page | Before | After (estimate) | Main change |
|---|---|---|---|
| language/modules-layers.md | 330 lines, 17.7 KB | about 255 lines, 13.5 KB | Simple case first; one copy of the 17-box example, moved to the end; 1-to-4 row fixed; `;`/`|`, files in other languages, module-to-layer rule answered |
| language/modules-wiring.md | 487 lines, 24.1 KB | about 360 lines, 16.5 KB | Wires table and example first; include-for-tests; import() row fixed; C/C++/Rust rows, one-target wires, command-judging detail and E2205-E2208 detail moved out or down |
| language/edges.md | 268 lines, 6.9 KB | about 165 lines, 4.6 KB | One example covering fields, both directions, `[edge b <-:E:<-]`, ends, delete; edge abilities moved to visit.md; GenericEdge to one line |

What builders read (findings.md): 17 of 29 builds `head` the layers page to line 100-230; 17 of
31 `head` the wiring page to line 100-200; the edges page is read from the top. So whatever an
app builder needs must sit in the first ~120 lines of each page.

## 1. Inbound links (grep of docs/, `neojac docs` words included)

Every proposal below keeps every heading that is a link target, so **no inbound link needs an
update unless the move says so**.

### modules-layers.md

| Anchor | Linked from |
|---|---|
| (page) | apps/archwire.md, apps/index.md, interop/python-modules.md, language/modules-wiring.md (5), language/modules.md (2), nav.json, reference/diagnostics/e00-2.md, e01-2.md, e22.md, e23.md, toolchain/arch.md, toolchain/packages.md, toolchain/projects.md (3); `neojac docs layer` (skills/starting-a-project L155, L260; start/primer.md L618) |
| #what-a-box-says-it-is-for | language/modules-docstrings.md (2), language/modules-wiring.md (2), reference/diagnostics/e20-2.md, e23.md (3), w30-2.md, toolchain/arch.md, toolchain/code.md, toolchain/lint.md |
| #a-rule-at-every-level | reference/diagnostics/e20-2.md, toolchain/arch.md |
| #rules-where-an-end-is-a-layer | language/modules-wiring.md, reference/diagnostics/e22.md, e23.md |
| #the-boxes-of-a-level-do-not-take-from-each-other | reference/diagnostics/e22.md |
| #a-box-is-a-module-or-a-layer | reference/diagnostics/e23.md |
| #a-project-with-no-layers | toolchain/packages.md |

### modules-wiring.md

| Anchor | Linked from |
|---|---|
| (page) | apps/archwire.md, apps/index.md, interop/c-modules.md, interop/index.md, interop/npm.md, interop/python-modules.md, interop/rust-modules.md, language/modules.md (3), nav.json, reference/diagnostics/e15-2.md, e20-1.md, e20-2.md, toolchain/arch.md, toolchain/projects.md; `neojac docs language/modules-wiring` (skills/starting-a-project L259, apps/index.md L211, apps/archwire.md L16); `neojac docs wire`, `neojac docs graph import` |
| #declared-wires--- | interop/c-modules.md, interop/npm.md, interop/rust-modules.md, reference/diagnostics/e22-2.md, reference/jac-toml.md, toolchain/arch.md, toolchain/fmt.md, toolchain/packages.md |
| #what-a-command-judges | interop/c-modules.md, interop/rust-modules.md, language/modules-layers.md, toolchain/arch.md, toolchain/check.md, toolchain/projects.md, toolchain/store.md |
| #edge-rules | language/modules-layers.md, reference/diagnostics/e22.md, e23.md |
| #a-rule-for-every-import-from-outside | reference/diagnostics/e22.md, reference/jac-toml.md |
| #rules-over-imports-written-in-modules | language/modules-layers.md |
| #wires | language/modules.md |
| #wires-for-one-target | reference/diagnostics/e11-1.md, and itself (L251) |

### edges.md

No anchor is linked. Page links from: language/archetypes.md (2), connecting.md, edge-references.md,
object-spatial.md (2), visit.md (L402, "the abilities for the edge's type run"), nav.json,
reference/diagnostics/e10-2.md, e11-1.md, e20-1.md, e21-1.md; `neojac docs edge`, `neojac docs
edges` (skills/modelling-with-graphs L172, start/primer.md L422, object-spatial.md L133).

The visit.md L402 link must change if "Edge abilities" moves (see 3.5).

---

## 2. modules-layers.md

### 2.1 Section map

| Lines | Size | Section | App builders need it? |
|---|---|---|---|
| 1-5 | 0.7 KB | front matter | keep (keywords drive `neojac docs layer`) |
| 6-18 | 0.9 KB | intro | yes, shorter |
| 20-24 | 0.3 KB | EBNF | no (`neojac docs graph_layers` prints it, and reference/grammar.md holds it) |
| 26-60 | 1.2 KB | 17-box nested example + note | only for 17+ boxes; it is what every builder reads first |
| 62-88 | 1.8 KB | A box is a module or a layer | yes, but quoted paths/E2310 and keyword trivia are detail |
| 89-96 | 0.5 KB | A project with no layers | **yes, most of all**; sits at line 89 |
| 97-166 | 3.2 KB | What a box says it is for | yes (bullets); its 31-line example is a second copy |
| 167-182 | 1.0 KB | Every module is placed exactly once | yes |
| 183-217 | 2.0 KB | The shape of a project | yes; the 1-to-4 row is unclear; deeper rows rarely |
| 218-224 | 0.3 KB | A layer's name | yes (short) |
| 225-243 | 1.2 KB | Rules where an end is a layer | yes |
| 244-274 | 1.9 KB | A rule at every level | only with nested layers (17+ boxes) |
| 275-300 | 1.4 KB | Boxes of a level do not take from each other | yes (E2204 is common) |
| 301-305 | 0.2 KB | Layers and spaces | marginal, keep (2 lines) |
| 306-330 | 1.2 KB | What is rejected | yes |

### 2.2 Order

Agents stop at line 100-230. Today lines 1-100 are: intro, EBNF, the 17-box example, the box
rules, and the 8-line "A project with no layers" at line 89. The ten-box rule is at line 94 and
again at 195; the depth table at 202.

Proposed order (headings that are link targets keep their text):

1. Intro, 5 lines (no EBNF).
2. `## A project with no layers` (moved from L89, expanded to answer the findings), about 25 lines.
3. `## A project with layers` (new, the 5-box example), about 40 lines.
4. `## The shape of a project` (moved up, 1-to-4 row fixed), about 30 lines.
5. `## Rules where an end is a layer` (moved up; answers module-to-layer), about 20 lines.
6. `## What a box says it is for` (bullets kept, duplicate example cut), about 30 lines.
7. `## A box is a module or a layer` (condensed), about 20 lines.
8. `## Every module is placed exactly once`, 14 lines.
9. `## The boxes of a level do not take from each other`, about 20 lines.
10. `## A layer's name`, about 8 lines (absorbs the keyword paragraph L84-87).
11. `### A rule at every level` moves under a new `## Nested layers` at the end, with the only
    copy of the 17-box example, about 55 lines. Anchor `#a-rule-at-every-level` is unchanged.
12. `## Layers and spaces`, `## What is rejected`, one-line Grammar pointer.

Everything an app of up to 16 boxes needs is then in the first ~150 lines.

### 2.3 Duplicates

**D-L1. The whole example appears twice (cut the second).** L27-55:

```jac
graph layers {
    """What the program stands on: the clock, and the machine it runs on."""
    layer platform {
        core.clock;
 ...
```

L102-133, the same block with a longer `platform` docstring and an edge-rule docstring:

```jac
graph layers {
    """What the program stands on: the clock, and the machine it runs on.

    Nothing here prints or draws. A module goes in `machine` when what it does
    differs from one system to another."""
    layer platform {
```

Keep one copy, in `## Nested layers` at the end, using the L102 version (it shows the
multi-paragraph docstring and the rule docstring). In `## What a box says it is for` replace the
second copy with a 9-line fragment (text in 2.7, change L-6).

**D-L2. Fixtures exception, three times:** L148-150 ("In a project of fixtures, a layer and a
module need none..."), L216 ("A project of fixtures is held to none of these."), L297-299 ("In a
project of fixtures, a cycle made only of modules placed by name is none."). Keep one line at the
end of `## The shape of a project`: "A [project of fixtures](../toolchain/projects.md#a-project-of-fixtures)
is held to none of this page's shape rules: its layers and modules need no docstring, its
summaries no limit, and modules placed by name may take from each other." Saves 5 lines.

**D-L3. Quoted paths and E2310** on both pages: layers L68-72 ("A module whose path a dotted name
cannot say, a file stem holding a dot, is named by its quoted path ... A quoted path the dotted
name could say is E2310.") and wiring L240-243 ("A stem that holds a dot is quoted too ... A quoted
name that a dotted one could say is E2310"). Keep the full rule on the wiring page (it owns module
names); layers keeps one clause: "A stem that holds a dot is quoted: `"web/twice.gen"`
([Wires](modules-wiring.md#declared-wires---))."

**D-L4. Edge-rule rules on both pages.** Layers L230-236 ("A rule's ends are layers, and modules
that `graph layers` places by name (E2210) ... A rule between modules alone is E2375") and wiring
L262-268 ("A rule names layers, and modules `graph layers` places by name (E2210), and at least
one of its ends is a layer: a rule between modules alone is E2375 ... A wire needs one rule at
each level"). Layers stays the owner of "which rules a wire needs" (it has the levels); wiring
keeps the syntax and the payload and keeps a 2-line pointer. Docstring bullet: wiring L269-271
repeats layers L139-144 and wiring L41-43 repeats it again; keep layers only, wiring L41-43 drops
the docstring sentence and L269-271 becomes "A rule may open with a docstring ([What a box says it
is for](modules-layers.md#what-a-box-says-it-is-for))."

**D-L5. Ten-box rule twice on one page:** L94-95 and L195-197. Keep it in `## A project with no
layers` (the first place read) and in the shape list; the shape-list copy shrinks to the code.

**D-L6. "A project of more than ten modules" in L94-95, L196-197** and E2201 explained at L93
and L172-176. One each after the reorder.

**D-L7. Against starting-a-project step 4 ("Layers." paragraph, SKILL.md L155-178).** The skill
says: "A project of four modules or fewer lists them at the top, as above, and has no layer
(E2381). Up to ten modules may stand at the top; more need layers (E2380). A layer holds two to
ten boxes ... in a project of 16 boxes or fewer, layers stand at the top and hold no layer", then
the data/ui example and the two rule bullets. The page's new `## A project with no layers`,
`## A project with layers` and the table say the same. Both stay: the skill is the recipe, the page
the reference. Two edits keep them consistent:

- The skill's "has no layer (E2381)" is true but for a layer that holds a pattern (proven, 2.4
  Q1). Leave the skill as is (simple is right there); the page states the exception.
- The skill's bullet "A wire into or out of a layer needs an `edge` rule from the box it leaves to
  the box it enters" and the page's new module-to-layer sentence must use the same words; the
  proposed text in 2.7 L-3 does.

The page's lead example should not be the skill's data/ui example word for word; the proposal
uses a small shop (data.items/stock, app.view/menu), proven in `wl/px`.

### 2.4 Missing or unclear (each proven on 0.6.11)

**Q1. The 1-to-4 row: "Modules at the top, and no layer but one that holds a pattern".**
Proven (`wl/a1`, `wl/v`):

| archwire | boxes | result |
|---|---|---|
| `layer data { data.a \| data.b; }` + `main \| util` | 4 | E2381 "layer 'data' is 2 levels down: a project of 4 boxes needs 1 level at most" |
| `layer data { data.*; }` + `main \| util` | 3 | passes |
| `layer library { lib.* \| main; }` + `tools.one` (pattern plus a name) | 3 | passes |
| `layer library { lib.*; }` + `layer tl { tools.one \| main; }` | 3 | E2381 on `tl` only |
| `layer outer { layer library { lib.*; } tools.one; }` + `main` | 3 | E2381 on `outer`, not on `library` |

So the rule is: **a layer that holds a pattern is never too deep itself; every other layer is held
to the table.** The row should say: "Modules at the top. No layer, except one that holds a
pattern (`layer lib { lib.*; }`)". And under the table: "A layer that holds a pattern (`lib.*`) is
never E2381, whatever the project's size; a layer around it is." (L212-214 says this only for "a
layer at the top"; the nested case shows the exemption is the pattern layer's own, not its
parent's.)

**Q2. Does a module placed by name need an edge rule into a layer?** Yes, both ways. Proven
(`wl/b1`): with `layer data { data.a | data.b; }` and `main` at the top, `data.a ++> main` is
"error[E2099]: 'data.a --> main' crosses from layer 'data' into module 'main', and no rule admits
it; add `edge Data: data --> main;`"; and `extra ++> data.a` (extra placed by name) is "crosses
from module 'extra' into layer 'data' ... add `edge Extra: extra --> data;`". A wire between
modules of one layer (`data.a ++> data.b`) needs none. The page says it only in the table of L253
and the abstract sentence at L250-251 ("A side with no layer left is its module"). Proposed text in
2.7 L-3.

**Q3. `;` versus `|`.** Proven (`wl/b1`): `layer data { data.a; data.b; }` and `main; extra;`
check the same as `data.a | data.b;` and `main | extra;`. `neojac fmt archwire.jac` joins adjacent
name lines into one `|` line (`main;\n\n extra;` became `main | extra;`), but leaves names apart
when a layer stands between them (`main;` ... layers ... `extra;` stayed as written). The page
says only "Names that follow each other are one line, `main | tools;`" (L67-68). Proposed bullet in
2.7 L-2. In wires `|` means "several consumers" and `;` ends a wire with no payload; the wiring
page already says so (L117, L120).

**Q4. A .ts/.js/.py file placed by its path without extension.** Proven (`wl/b1`): `helper.py`,
`kit.ts` and `web/twice.gen.ts` unplaced give E2201 "'helper' is placed nowhere", "'kit' ...",
"'/web/twice.gen' ..."; placing `helper | kit | "web/twice.gen"` passes; `kit.ts` is "E2098 ...
pattern 'kit.ts' matches no module". Today only the wiring page says it (L225: "A file's module
name is its path from the archwire, without its extension"). Proposed bullet in 2.7 L-2.

**Q5. A pattern only inside a layer, so a small project lists modules by name** (findings). Proven
(`wl/v`): `lib.* | tools.* | main;` at the top is E2374 "'lib.*' names many modules at the top of
`graph layers`: a group has a name, so give them a layer", and the modules are then E2201 too.
Proposed sentence in 2.7 L-2 ("Patterns stand only in a layer").

**Q6. "A project starts so" (L93) is stale beside `neojac create`.** `create` writes
`graph layers { main; }` (proven, `wl/base/archwire.jac`), so a new project does not start with
no block. The page should tell the builder to add each module to that line. (Not wrong about the
no-block behaviour, which is proven: `wl/n`, ten modules and no block pass; eleven are E2380 at
`archwire.jac:1:1`.)

### 2.5 Not for app builders (move, do not drop)

| Content | Lines | Move to |
|---|---|---|
| EBNF | L20-24 | Delete the block, keep `grammar:` front matter; add a last line "Grammar: `neojac docs graph_layers`, `neojac docs layer_decl`." `neojac docs graph_layers` already prints the rule and links this page (proven). |
| 17-box nested example and its notes | L26-60, L253-261 | `## Nested layers` at the end of this page (one copy) |
| Quoted paths, E2310 | L68-72 | one clause, owner is wiring (D-L3) |
| Keyword trivia (`layers`/`layer` are keywords only in archwire; a module named `layer`) | L84-87 | `## A layer's name`, 3 lines. Keep the E0013 part: a layer named `app` is "E0013: 'app' is a keyword and cannot be used as a layer name" (proven, `wl/px`), a real trap since `app` is a natural layer name. |
| Fixtures exceptions | L148-150, L216, L297-299 | one line (D-L2) |
| Depth rows 17-256 | L206-207 | stay in the table (2 rows, cheap) |
| `neojac code` and arrow-card detail of summaries | L141-144 | shorten to "It is what the box shows in `neojac arch` and `neojac code`." |
| E0001/E0115/E2089 list of where a docstring may not go | L151-154 | keep the first sentence (a string before a module name is E0001, proven: "expected a layer after a docstring, found 'main'"); the rest is in the rejected table of wiring (E2089) |

### 2.6 Wrong or stale

- L93 "A project starts so" (with no `graph layers` block): stale since `create` writes
  `graph layers { main; }` (Q6).
- L204 row "no layer but one that holds a pattern" is right but unreadable; L212-214 limits the
  exemption to "a layer at the top", while a pattern layer at any depth is exempt (Q1).
- Everything else checked holds on 0.6.11: the 17-box example checks and runs (`wl/l17`, prints
  `7 h7`); with `core.wasm` gone it is "E2381: layer 'machine' is 3 levels down: a project of 16
  boxes needs 2 levels at most" (L209-210 right); E2374, E2379, E2378, E2310, E2375, E0001 as
  listed (`wl/v`); `layer core { core.clock | core.*; }` form passes (`wl/v`, as `lib`); E2380
  with and without the block (`wl/n`).

### 2.7 Proposed text (layers)

**L-1. Replace L6-24 (intro + EBNF), 19 lines, with 6 lines:**

```markdown
# Layers

A project's architecture is a picture of **boxes**, and a box is a module or a layer, a named
group of boxes. The `graph layers` block of `archwire.jac` places every module it governs exactly
once: by its name, as a box of its own, or in a layer. [`neojac arch`](../toolchain/arch.md) draws
the boxes, and the wires between them are the arrows.
```

**L-2. Move `### A project with no layers` (L89-96) here as `## A project with no layers`, and
replace its 8 lines with about 24:**

````markdown
## A project with no layers

A project of up to ten modules names each at the top of `graph layers`, and has no layer.
`neojac create` writes `graph layers { main; }`; add each new module to that line:

```jac
graph layers {
    main | store | report;
}
```

- **A module is named by its path** from the archwire's directory, with dots, as a wire names
  it: `lib/money.jac` is `lib.money`. A file in another language is named so too, without its
  extension: `helper.py` is `helper`, `web/kit.ts` is `web.kit`. A stem that holds a dot is
  quoted: `"web/twice.gen"`.
- **`|` and `;` both separate names**: `main | store;` and `main; store;` place the same boxes.
  `neojac fmt` writes a run of names as one `|` line.
- **Patterns stand only in a layer**: `lib.*` at the top is E2374, so a project with no layers
  names each module.
- **A wire between two modules placed by name needs no edge rule**, and a rule there is E2375.
- **The top holds ten boxes at most** (E2380). A project of more modules groups some in layers.
- An `archwire.jac` with no `graph layers` block has each module as a box at the top, under the
  same limit.
````

**L-3. New `## A project with layers` (about 40 lines), after L-2. Proven in `wl/px`
(`neojac check` quiet, `neojac run base` prints `1 ink menu`, `fmt --check` clean):**

````markdown
## A project with layers

From five boxes, a project may group its modules in layers. A layer is `layer <name> { ... }`,
holds two to ten boxes, and opens with a docstring that says what it holds. A wire into or out of a
layer needs an `edge` rule:

```jac
graph layers {
    """What the shop keeps: its items and the stock."""
    layer store { data.items | data.stock; }

    """What the shop shows: its pages."""
    layer screen { app.view | app.menu; }

    main;
}

graph import {
    edge Kept: store --> screen | main;
    edge Shown: screen --> main;

    data.items ++> data.stock | app.view { Item }
    data.stock ++> main { count }
    app.view ++> main { render }
    app.menu ++> main { menu }
}
```

- `data.items ++> data.stock` stays inside `store`, and needs no rule.
- `data.items ++> app.view` goes from the layer `store` into the layer `screen`: `Kept` admits it.
- **A module placed by name is a box like a layer.** `data.stock ++> main` goes from `store` into
  `main`, so it needs a rule too: `Kept` names `main`. Without one it is E2099, and the message
  gives one: `add edge Store: store --> main;` (proven; adding `main` to `Kept` does the same with one rule per box). A wire from `main` into a layer needs one
  the same way.
- One rule names all of a box's targets: `edge Kept: store --> screen | main;`. Write it with
  its first wire: a rule no wire uses is E2205.
````

**L-4. `## The shape of a project` (L183-216, 34 lines): keep the four bullets, replace the
table and L212-216 (about 12 lines) with 11:**

```markdown
  | Boxes | Levels | What may stand where |
  |---|---|---|
  | 1 to 4 | 1 | Modules at the top. No layer, except one that holds a pattern (`layer lib { lib.*; }`) |
  | 5 to 16 | 2 | Layers at the top, holding modules and patterns |
  | 17 to 64 | 3 | Layers inside those ([Nested layers](#nested-layers)) |
  | 65 to 256 | 4 | Layers inside those |

  Each module named and each pattern is one box. A layer that holds a pattern is never E2381,
  whatever the project's size; a layer around it is held to the table.

A [project of fixtures](../toolchain/projects.md#a-project-of-fixtures) is held to none of this
page's shape rules: its layers and modules need no docstring, its summaries no limit, and modules
placed by name may take from each other.
```

**L-5. `## Rules where an end is a layer` (L225-243), keep; insert after L229 one line:** "A
module placed by name is a box as a layer is: a wire between it and a layer needs a rule
([A project with layers](#a-project-with-layers))."

**L-6. `## What a box says it is for` (L97-165): replace the example L101-134 (34 lines) with
this 10-line fragment; shorten L141-144 to one sentence; L148-150 goes to D-L2:**

````markdown
```jac
graph layers {
    """What the program stands on: the clock, and the machine it runs on.

    Nothing here prints or draws. A module goes in `machine` when what it does
    differs from one system to another."""
    layer platform { ... }
}

graph import {
    """The program and its view read the platform, and the platform reads neither."""
    edge Core: platform --> screen | main;
}
```
````

(Mark it `<!-- example: not checked: a fragment of the archwire in Nested layers -->`.)

**L-7. `## A box is a module or a layer` (L62-88, 27 lines) to about 16:** keep the three bullet
heads; drop the name-spelling detail now in L-2, the quoted-path sentence (D-L3) and L84-87 (to
L-9).

**L-8. New `## Nested layers` at the end (before `## Layers and spaces`), about 55 lines:** "A
project of 17 boxes or more may put layers inside layers." + the single copy of the example
(L102-133 version) + the note L57-60 + `### A rule at every level` (L244-273 unchanged).

**L-9. `## A layer's name`: add** "`layers` and `layer` are keywords only in `archwire.jac`. A
layer is not named with a keyword (E0013), the archwire's own among them: the layer that holds
`app.*` is `apps`, or `` `app ``."

**L-10. Last line:** "Grammar: `neojac docs graph_layers` and `neojac docs layer_decl`."

Net: about -75 lines, -4.2 KB.

---

## 3. modules-wiring.md

### 3.1 Section map

| Lines | Size | Section | App builders need it? |
|---|---|---|---|
| 1-5 | 0.5 KB | front matter | keep |
| 6-20 | 0.9 KB | intro | yes, shorter |
| 21-44 | 1.2 KB | Syntax: EBNF (14 lines) + archwire holds only graph blocks | the last paragraph yes; EBNF no |
| 45-68 | 1.5 KB | What an archwire.jac governs | yes (E1144, body imports, E1146) |
| 69-103 | 2.4 KB | What a command judges | rarely; toolchain detail (store record, dependencies) |
| 104-146 | 2.8 KB | Wires (table + bullets) | **yes, the core**, starts at line 104 |
| 147-152 | 0.3 KB | A scoped block | sometimes |
| 153-177 | 1.4 KB | Wires for one target | no (target variants) |
| 178-252 | 4.9 KB | Declared wires `-->` | Python and TS rows yes; C/C++/Rust rows, extension modules no |
| 253-275 | 1.3 KB | Edge rules | yes, short |
| 276-290 | 0.8 KB | A rule says only what the wires do | 2 lines worth; detail is in diagnostics |
| 291-313 | 1.1 KB | Rules over imports written in modules | rarely |
| 314-326 | 0.5 KB | A rule for every import from outside | rarely |
| 327-432 | 2.0 KB | Example | yes; at line 327 and fails lint as written |
| 433-487 | 2.5 KB | What is rejected | yes |

### 3.2 Order

Lines 1-103, all a builder reads, hold no wire syntax but the EBNF. Proposed:

1. Intro, 6 lines.
2. `## Wires` (table, bullets, include-for-tests), about 45 lines.
3. `## Example` (moved from L327, lint-clean), about 85 lines.
4. `## What an archwire.jac governs`, about 20 lines.
5. `## Edge rules`, about 15 lines, with `### A rule says only what the wires do` at 5 lines,
   `### Rules over imports written in modules` and `### A rule for every import from outside`
   kept.
6. `### Declared wires: -->` (heading text unchanged, so `#declared-wires---` survives), with
   the Python and TS rows, about 45 lines.
7. `### A scoped block`.
8. `### What a command judges` (heading unchanged, condensed to about 12 lines).
9. `### Wires for one target` (unchanged, now near the end; see 3.5 for the alternative of moving
   it to modules.md).
10. `## What is rejected`, one-line Grammar pointer.

Anchors `#wires`, `#edge-rules`, `#declared-wires---`, `#what-a-command-judges`,
`#wires-for-one-target`, `#a-rule-for-every-import-from-outside`,
`#rules-over-imports-written-in-modules` all survive.

### 3.3 Duplicates

**D-W1. `-->` into a Jac module, twice on the page.** L201: "A `++>` wire into such a file is
E1142." (about the other-language file) and L249-251: "A `-->` wire into a Jac module is E1142. A
Jac module writes no import of a project module, so a wire into it is the import, `++>`; a module
whose imports differ by target takes a wire for each target." Keep both facts in one bullet in the
`-->` list: "A `++>` wire into a file in another language, and a `-->` wire into a Jac module, are
E1142." Saves 4 lines.

**D-W2. Docstring rules, three places.** L41-43 ("A layer opens with a docstring that says what it
owns (E2376), and an edge rule may open with one ..."), L269-271 (rule docstring, 120 chars), and
layers L136-144. Keep layers; wiring keeps "a wire may not (E0001)" and one pointer (D-L4).

**D-W3. Rule ends and levels**, wiring L262-268 vs layers L230-270 (D-L4). Wiring keeps 2 lines.

**D-W4. "What a command judges" vs toolchain.** Wiring L69-103 (35 lines) vs
toolchain/projects.md L119 ("Each command judges it whole, as `neojac arch` does: every module
under it is placed, whether the program at hand loads the module or not, and every import between
the project's files, in Jac and in Python, JavaScript, TypeScript, Rust, C and C++, is a wire it
declares") and toolchain/arch.md L186-205 ("The whole project is checked", which lists the same
codes). Keep the long form once, in toolchain/arch.md "The whole project is checked" (it already
has the code list); wiring keeps a 10-line summary under the same heading (text 3.7 W-6). Move
"The judgment is made once ... ([The archwire's record](../toolchain/store.md#the-archwires-record))"
(L92-95) and "A dependency's archwire is its own project's" (L96-99) to arch.md under that section.

**D-W5. E2205-E2208 explained twice.** L280-285 bullets vs reference/diagnostics/e22.md (`## E2205`
... `## E2208`, with examples) and the page's own rejected table L458-459. Keep the diagnostics
pages and the table; L276-289 becomes 4 lines (3.7 W-5).

**D-W6. Against starting-a-project step 4 (SKILL.md L110-153).** Skill: "A wire is `provider ++>
consumer { names }`, and it lists every name the consumer spells of the provider ...", "One wire
per provider and consumer ... Consumers that each spell all of the same names share a wire, `store
++> main | report { Shelf }`; different names, `core ++> [main { now }, view { Tick }]`", "Unsure of
a wire? Write the import as in a loose file: E1144 rejects it and prints the exact wire", "A
subdirectory is a dotted path". Page: the Wires table L108-115 and bullets L117-129, E1144 at L54-55.
The page stays the reference; the skill stays the recipe. Two conflicts to fix on the page:

- The skill says "One wire per provider and consumer", while the page's Example (L355-360) writes
  two wires from `core.clock` into `main` (`core.clock ++> [main { now }, ...]` and
  `core.clock as clk ++> main;`). Both check (proven, `wl/w`), but the example teaches the habit
  the skill forbids. Proposed: keep the `as clk` wire but make it the only `core.clock` wire into
  `main` (W-3).
- The skill's "Unsure of a wire? Write the import, E1144 prints the wire" is the fastest path and
  the page says it only in passing (L54-55). Add it to the Wires bullets (W-2).

Also: include-for-tests is in the skill (step 3 L94 and E1146 row L186) and not on any reference
page (grep of language/tests.md, toolchain/test.md, toolchain/projects.md#test-annexes: none). The
page should own it (Q-W1).

### 3.4 Missing or unclear (proven)

**Q-W1. The include wire and tests.** Proven (`wl/e1`, `store.jac` with `COUNT` and `reset`;
`main.test.jac` uses `reset`, `main.jac` uses only `COUNT`):

| archwire | `check main.jac` | `check base` | `test` | `run base` / `build` |
|---|---|---|---|---|
| `store ++> main { COUNT }` | E2346 "'reset' is a name of 'store', and no wire brings it into 'main': add `store ++> main { reset }`" | same | fails to build | (not reached) |
| `store ++> main { COUNT, reset }` (what E2346 says) | **passes** | **passes** | **passes** | **E1146 'reset' is wired into 'main', which never uses it** |
| `store ++> main { COUNT }` + `include store ++> main { reset }` | passes | passes | 1 passed | runs, prints `1` |

So a name only the tests use must be an `include` wire. The page's include bullet (L125-127)
gives the mechanism ("the consumer need not use them itself (no E1146)") but not this use. Proposed
bullet in W-2.

**Q-W2. The per-language `import()` row.** Proven (`wl/f1`): `kit.ts` with
`const m = await import("./other")` and no wire is "E1575: 'kit' imports 'other' whole, and no
'-->' wire declares it: add `other --> kit;`"; with `other --> kit;` it passes; with
`other --> kit { loud }` it is E1147 plus E1575. So `import()` needs a wire, one with no names. The
cell "none for `import * as m`, `import "./m"`, `require` and `import()`" means "no names", and
reads as "no wire". Proposed cell in W-4.

**Q-W3. `;` vs `|` in a wire.** Already on the page (L117 "ends with `;`", L120 `|` for several
consumers) and correct; the confusion in the findings was in `graph layers` (layers Q3). No change
beyond W-2's wording.

**Q-W4. The example fails as written in a project.** Proven (`wl/w`): the four blocks, put in a
project, are four "error[W3055]: the body of 'now' belongs in an impl" (`now`, `later`, `helper`,
`render`), and `neojac build cli` refuses. After `neojac fmt --fix .` (bodies moved to
`core/impl/clock.impl.jac` etc.) it builds and prints `1 2 shared 5 /` as the page says. Fix in W-3.

### 3.5 Not for app builders (move, do not drop)

| Content | Lines | Move to | Link updates |
|---|---|---|---|
| EBNF (Syntax) | L23-37, L255-257 | delete blocks; last line "Grammar: `neojac docs graph_import`, `neojac docs import_wire`, `neojac docs import_rule`" (each prints the rule and links this page, proven for `import_wire`) | none |
| C/C++ and Rust rows of the per-language table | L217-218 | interop/c-modules.md#a-c-modules-files and interop/rust-modules.md#a-crates-files already say the same at length (c-modules L1702-1740: "An `#include` is not one ... A function or a variable belongs to the file that defines it"; rust L937-954). Replace the two rows by one line under the table: "C and C++ files: [A C module's files](../interop/c-modules.md#a-c-modules-files). Rust files: [A crate's files](../interop/rust-modules.md#a-crates-files)." | none (those pages already link back to #declared-wires---) |
| Extension modules paragraph | L220-223 | reference/jac-toml.md#extensionspath (already defines the table) or interop/python-modules.md; add there: "A Python file that imports it is wired from it, `spamlib._tally --> spamlib.core;`, and any name is taken of it." | none |
| Wires for one target | L153-177 | Preferred: move to the end of this page (no link change). Alternative: language/modules.md under "Variants" (L526), which owns target variants; then update reference/diagnostics/e11-1.md and this page's L251 to `modules.md#wires-for-one-target`. | only with the alternative |
| What a command judges, detail | L89-99 | toolchain/arch.md "The whole project is checked" (D-W4) | none (heading stays) |
| E2205-E2208 detail | L280-289 | reference/diagnostics/e22.md (already there) | none |
| Python package-head dotted wire (`fastlib.api ++> checks.run`) | L133-136 | stays, as the last bullet of a "Less common forms" list after the Wires bullets, with `comptime`/`type` (L129-130) and the E5090 forms (L144-145) | none |

### 3.6 Wrong or stale

- **L86-87** "an `archwire.jac` that one command takes, every command takes" is false on 0.6.11
  for a test-only name in a plain wire: `check` and `test` take it, `build` and `run` refuse it
  (Q-W1). The fix belongs in the compiler (C-2); until then W-2's include bullet keeps builders out
  of the case. Do not weaken the sentence in the docs.
- **The Example** fails W3055 in a project (Q-W4).
- **L479** E1144 output shows `main.jac:2:26:`; 0.6.11 reports `main.jac:2:1:` for
  `import from core.clock { Tick }` on line 2 (proven, `wl/w`). The message text matches. Change
  the column to `2:1` and unwrap the line (it is one line in the output).
- **L355-360** two wires from one provider into one consumer, against the skill's rule (D-W6).
- Proven true as written: E5090 for a `{ * }` payload ("neojac does not support a wire of every
  name ('*') yet"), E0089 for `as` on a wire with a payload, E1575/E1147 for TS imports, E1144's
  message text, the Example's output after the lint fix.

### 3.7 Proposed text (wiring)

**W-1. Replace L6-43 (intro + Syntax), 38 lines, with 9:**

```markdown
# Import wiring

A module of a project writes no import of another module of the project. `archwire.jac` holds
each such import as a **wire**, in a `graph import` block, and the names a wire gives a module are
in scope there as if the module had imported them. Imports of anything else (`import os;`, a Python
or npm package) stay in the module. **Edge rules** say which [layers](modules-layers.md) may feed
which boxes.

`archwire.jac` holds `graph` blocks and nothing else: no statement, comment or docstring of its own
(E2089). A wire takes no docstring (E0001).
```

**W-2. `## Wires` (L104-145), moved up: keep the table; replace the bullets with (about 26
lines):**

```markdown
- **Unsure of a wire? Write the import** as in a loose file: E1144 rejects it and prints the exact
  wire. Paste the wire, delete the import.
- A payload `{ ... }` lists names, each once (E0090), and is never empty (E0044). A wire without a
  payload binds the module and ends with `;`.
- **`|` names several consumers** that take the same payload: `core.clock ++> main | app.view { now }`.
  A bracketed list gives each consumer its own: `core.clock ++> [main { now }, app.view { Tick }]`.
  A wire names one provider (E0087).
- `as` on the provider aliases the module, on a wire without a payload (E0089); a name is
  aliased inside the payload.
- **Every name a wire binds is used where it lands** (E1146). A wire that binds a module with no
  alias need not be: it loads the module for its `with entry` code.
- **A name only the module's tests use is an `include` wire.** A test annex (`main.test.jac`) sees
  what is wired into its module, but a build leaves the annex out, so a plain wire of a name only
  the tests spell is E1146 when the program is built. `include store ++> main { reset }` gives
  `main` the name as its own, which it need not use (no E1146), and which modules that import
  `main` take from it, as [`include from`](modules.md#include-and-a-re-export) does.
- The provider may be a `.py` file of a [cpython space](../apps/hosts.md): `helper ++> api { shout }`
  binds what `from helper import shout` binds. It may be a JavaScript or TypeScript file of the
  project, for a module that can import JavaScript
  ([A project's own JavaScript](../interop/npm.md#a-projects-own-javascript)): an export
  (`kit.loud ++> page { shout }`), the default export (`{ default as pick }`), or the namespace
  (`kit.loud as loud ++> page;`).

Less common forms: `comptime` and `type` before the provider are `comptime import` and
`import type`. A dotted wire whose head is a Python package, `fastlib.api ++> checks.run;`, binds
`fastlib`, with the Jac module `fastlib.api` as its member. A payload of `*`, an `include` of a
Python module, and a consumer that is a function rather than a module are refused today (E5090).
```

(L131-136 and L137-142 condense into the last two blocks; nothing dropped.)

**W-3. `## Example` moved up after `## Wires`; same project, lint-clean (proven in `wl/w`
after `fmt --fix`: checks quietly, `neojac build cli -o main && ./main` prints `1 2 shared 5 /`).**
Changes against L327-431:

- Layout block gains `core/impl/clock.impl.jac`, `core/impl/shared.impl.jac`,
  `app/impl/view.impl.jac`.
- `core/clock.jac` declares `def now -> int;` and `def later -> int;`; add the annex block
  (`impl now -> int { return 1; }` / `impl later -> int { return 2; }`, 7 lines) and one sentence:
  "Each body is in the module's impl annex (`neojac docs impl`); the other two modules' annexes
  are written the same way."
- `core/shared.jac` declares `def helper -> str;`, `app/view.jac` declares
  `def render(n: int) -> str;` (their annex bodies are the current bodies).
- archwire wires (D-W6): replace L355-360 with
  ```jac
      core.clock ++> app.view { Tick, now as current }
      core.clock as clk ++> main;
      include core.shared ++> main;
      app.view ++> main { render }
  ```
  and `main.jac` calls `clk.now()` and `clk.later()`. Proven in `wl/w` with the annexes and
  `with entry:__main__`: `check` quiet, `fmt --check .` clean, `neojac build cli -o main && ./main`
  prints `1 2 shared 5 /`.
- `main.jac` uses `with entry:__main__`, as the skills teach (writing-jac rule 2).
  Net +10 lines.

**W-4. The per-language table (L213-218): two rows, and the TS cell fixed:**

```markdown
| Files | Read by | An import is | The wire's names |
|---|---|---|---|
| `.py` | CPython | `import m`, `from m import a`, `from . import m`, resolved from the file's package and from the project | the names `from` lists; `import m` is a wire with no names: `m --> file;` |
| `.js`, `.mjs`, `.cjs`, `.jsx`, `.ts`, `.mts`, `.cts`, `.tsx` | TypeScript | `import`, `export ... from`, `require("./m")`, `import("./m")`, resolved as the file's `tsconfig.json` says | the names the statement lists, `default` for a default import. `import * as m`, `import "./m"`, `require` and `import()` take the module whole: a wire with no names, `m --> file;` |

C and C++ files: [A C module's files](../interop/c-modules.md#a-c-modules-files). Rust files:
[A crate's files](../interop/rust-modules.md#a-crates-files).
```

**W-5. Replace L276-289 (`### A rule says only what the wires do`, 15 lines) with 5:**

```markdown
### A rule says only what the wires do

Every rule, every end of a rule and every name in its payload is reached by some wire or import
(E2205, E2206, E2207), and one rule admits each flow (E2208). Write a rule with its first wire, and
take it out with its last.
```

**W-6. `### What a command judges` (L69-103, 35 lines) moved to after `### A scoped block`,
condensed to 12:**

```markdown
### What a command judges

Every command that loads a program (`neojac check`, `build`, `run`, `test`, and the editor)
judges the whole `archwire.jac`, as [`neojac arch`](../toolchain/arch.md#the-whole-project-is-checked)
does, whatever the program at hand loads: every module under it is placed (E2201), every import
between the project's files, in any language, is held to its wire both ways, and every rule, layer
and docstring is judged. A module no program loads is read, not compiled. The judgment is recorded
and made again only when the wiring changes. A project has an `archwire.jac`, or says in `jac.toml`
that it has none ([Projects](../toolchain/projects.md#archwirejac), E2231).
```

The removed detail (L75-80 file kinds, L89-99 the three bullets) is added to toolchain/arch.md
"The whole project is checked".

**W-7. Edge rules (L253-274): drop the EBNF (3 lines), and replace L262-271 with:**
"- **Which wires need a rule, and at which level**, is on the layers page
([Rules where an end is a layer](modules-layers.md#rules-where-an-end-is-a-layer)): a wire
between two modules placed by name needs none (a rule there is E2375); one into or out of a layer
needs one at each level it crosses (E2099). A rule may open with a docstring
([What a box says it is for](modules-layers.md#what-a-box-says-it-is-for))."

**W-8. D-W1 merge, L201 and L249-251.**

**W-9. L479-481:** column `2:1`, one line.

**W-10. Last line:** "Grammar: `neojac docs graph_import`, `neojac docs import_wire`,
`neojac docs import_rule`." L484-486 ("`archwire.jac` also holds `graph layers` blocks ...") is
then redundant with W-1 and the intro of the layers page: cut.

Net: about -125 lines, -7.5 KB (with "Wires for one target" kept at the end; -150 lines if it moves
to modules.md).

---

## 4. edges.md

### 4.1 Section map

| Lines | Size | Section | App builders need it? |
|---|---|---|---|
| 1-4 | 0.2 KB | front matter | keep; description should add "incoming edges" |
| 5-14 | 0.4 KB | intro | yes |
| 15-33 | 0.8 KB | Syntax (EBNF of `archetype`, the whole rule, 1 line of 200 chars) + bullets | bullets yes, EBNF no |
| 34-84 | 1.4 KB | What the endpoints do + example 1 | yes; the TypeError paragraph is detail |
| 85-94 | 0.4 KB | Fields on edges | yes |
| 95-103 | 0.4 KB | The default edge | one line (connecting.md L31-33 has the table) |
| 104-145 | 1.0 KB | An edge's ends + example 2 | yes (14 builds grep source/target/endpoint) |
| 146-204 | 1.3 KB | Edge abilities + example 3 | no (walkers visiting edges) |
| 205-261 | 0.7 KB | What is rejected | yes |
| 262-268 | 0.4 KB | Differences | keep |

### 4.2 Order

Top is fine; the problem is that the two examples overlap and the answers builders grep for
(source, target, incoming edges with fields, delete) are spread or missing. Proposed: intro,
declaring (no EBNF), **one example**, then Fields, Ends, Endpoints and types, Default edge (3
lines), Edge abilities (3-line pointer, heading kept), rejected, differences.

### 4.3 Duplicates

**D-E1. Two examples** (findings): example 1 (L50-77) shows fields, a method, outgoing nodes and
edges, and one incoming hop; example 2 (L119-137) shows ends, a field written through the edge,
and an unconnected edge. Replace both with one (E-2), proven.

**D-E2. "An edge's ends" vs edge-references.md "From an edge" (L238-243):** "When the source is
an edge, the reference gives the edge's own ends: `[e -->]` is a list holding its destination,
`[e <--]` its source, and `[e <-->]` both, destination first ... See [Edges](edges.md)." Keep the
table on edges.md (builders look there), and edge-references keeps its 4 lines (they point here).

**D-E3. GenericEdge** (L95-102) vs connecting.md L31-33 (the operator table, `GenericEdge` per
row). Keep connecting.md; edges.md keeps one line (E-4).

**D-E4. Edge abilities** (L146-203) vs visit.md "Visiting edges" (L398-409: "The walker then arrives
at each edge as it would at a node. `here` is the edge, and the abilities for the edge's type run
... A walker at an edge does not continue to the edge's destination by itself") and abilities.md
(L42-43, L60, L69-70, triggers on edge types). The prose is already in both; the Trip/Road example
exists only here. Move the example and the two-bullet list (L151-154) to visit.md "Visiting edges";
edges.md keeps a 3-line pointer.

**D-E5. Against modelling-with-graphs** step 2 and step 4 (SKILL.md L25, L27): "`[edge a
->:Member:->]` gives the edges with their fields (`[edge a ->:Member:-> b]`, the ones to `b`), and
on such an edge `e`, `[e <--][0]` is its source and `[e -->][0]` its target (an edge has no
`source` or `target` field)". The page lacks the last clause and the "to `b`" filter. Both stay;
the page gains them (E-3), and the skill's link `neojac docs edges` then lands on them.

### 4.4 Missing or unclear (proven)

**Q-E1. Incoming edges with fields, `[edge i <-:E:<-]`.** Proven (`wl/loose/g1.jac`): with two
authors writing one book, `[e.year for e in [edge b <-:Wrote:<-]]` is `[1999, 2004]`, and
`[[e <--][0].name for e in ...]` is `['Ann', 'Bo']`; `[edge b <-:Wrote:<- ann]` is
`[Wrote(year=1999)]`. Not on this page (edge-references.md L126 has it in a type table, L227 in an
example). Added in E-2 and E-3.

**Q-E2. "An edge has no `source` or `target` field".** Proven (`wl/loose/h1.jac`): `e.source` is
"E1030: L has no field 'source'". 14 builds grepped for source/target/endpoint. Added in E-3.

**Q-E3. Deleting an edge** (builders grep `del`). Proven (`wl/loose/h2.jac`, `prop_edges.jac`):
`del e;` on an edge from `[edge a ->:L:->]` removes it (both `[a -->]` and `[edge a -->]` are then
0); `a del ->:L:-> b` removes the `L` edges from `a` to `b`. Not on this page; connecting.md owns it
(`## Deleting a node or an edge`, `## Disconnecting`). Add one line and a link (E-3).

### 4.5 Not for app builders

| Content | Lines | Move to | Link updates |
|---|---|---|---|
| EBNF of `archetype` | L20-22 | delete; `neojac docs archetype` prints it (grammar.md L57); keep "An edge is an `archetype` whose keyword is `edge`, with its endpoints after the name." | none |
| Union-endpoint TypeError paragraph | L46-48 | shorten to one sentence (E-5); the full text is in reference/diagnostics/e11-1.md E1136 ("checked as it connects, and raises `TypeError: expected Author, found Shelf`") | none |
| The default edge | L95-102 | connecting.md (table already there); keep one line | none |
| Edge abilities + example | L146-203 | language/visit.md "Visiting edges" (example + bullets), pointer stays | visit.md L402: "the abilities for the edge's type run ([Edges](edges.md))" becomes "([Abilities](abilities.md))", since the example now sits in visit.md itself |

### 4.6 Wrong or stale

None found. Every example runs with the output shown (`wl/loose/ex0..ex6.jac`: the three
programs print exactly the `output` blocks; E2086, E2102, E2018, E1177 fire as expected). E1136
for both sides, the union TypeError, `a <++> b` making two edges (`len([edge p <-->])` is 2), and
"An edge type you declare is not a subtype of GenericEdge" (`[b <-:GenericEdge:<-]` is empty while
a `Wrote` edge exists) all hold.

### 4.7 Proposed text (edges)

**E-1. Replace L15-33 (Syntax) with 9 lines:**

```markdown
## Declaring an edge

`edge Name: A --> B { ... }` declares an edge type that leads from a node of type `A` to one of
type `B`. Each is a node type or a union (`City | Town`).

- The endpoints are required (E2086). An edge type that extends another states them again:
  `edge Highway(Road): City --> City {}`.
- The body holds `has` fields, `def` methods and `can` abilities, as a node's does.
```

(Renames `## Syntax`; nothing links to it.)

**E-2. Replace example 1 (L50-83) and example 2 (L119-144) with one, placed right after E-1.
Proven (`wl/loose/prop_edges.jac`, `check` quiet, `fmt --check` clean):**

````markdown
```jac
node Author {
    has name: str;
}

node Book {
    has title: str;
}

edge Wrote: Author --> Book {
    has year: int = 0;
}

with entry {
    ann = Author(name="Ann");
    bo = Author(name="Bo");
    first = ann +>:Wrote(year=1999):+> Book(title="First");
    ann +>:Wrote(year=2004):+> Book(title="Second");
    bo +>:Wrote(year=2001):+> first;
    print([b.title for b in [ann ->:Wrote:->]]);
    print([a.name for a in [first <-:Wrote:<-]]);
    print([e.year for e in [edge first <-:Wrote:<-]]);
    e = [edge ann ->:Wrote:-> first][0];
    print([e <--][0].name, "wrote", [e -->][0].title, "in", e.year);
    e.year = 1998;
    print([edge ann ->:Wrote:->][0]);
    del e;
    print(len([ann ->:Wrote:->]), len([first <-:Wrote:<-]));
}
```

```output
['First', 'Second']
['Ann', 'Bo']
[1999, 2001]
Ann wrote First in 1999
Wrote(year=1998)
1 1
```
````

It drops the `recent()` method (L62-64) and the unconnected-edge line (L135-136); both stay as
prose (E-3).

**E-3. `## Fields on edges` + `## An edge's ends` (L85-117), 33 lines to about 24:**

```markdown
## Fields on edges

An edge's fields are set when it is made, in the connect operator:
`a +>:Wrote(year=2004):+> b` or `a +>:Wrote:year=2004:+> b`. They are read and written through the
edge object, which an edges-only reference returns: `[edge a ->:Wrote:->]` the edges out of `a`,
`[edge b <-:Wrote:<-]` the edges into `b`, and `[edge a ->:Wrote:-> b]` those from `a` to `b`
([Edge references](edge-references.md)).

An edge is an object like any other: it prints as its type and fields, has methods, has an id
(`jid(e)`, see [Nodes](nodes.md)), and compares by identity. `del e;` removes it, and
`a del ->:Wrote:-> b` removes the `Wrote` edges from `a` to `b`
([Connecting nodes](connecting.md#deleting-a-node-or-an-edge)).

## An edge's ends

An edge has no `source` or `target` field (E1030). An edge reference whose source is the edge
gives its ends:

| Reference | Value |
|---|---|
| `[e <--][0]` | the source |
| `[e -->][0]` | the destination |
| `[e <-->]` | a list holding the destination, then the source |

Each end has the type of its endpoint, or `Node` when that endpoint is a union. An edge made and not
yet connected, or disconnected since, has no ends: each list is empty.
```

**E-4. `## The default edge` (L95-102) to 3 lines:** "`a ++> b` makes an edge of the built-in
type `GenericEdge`, which joins any two nodes and has no fields. `[a -->]` follows every type;
`[a ->:GenericEdge:->]` only default edges. A declared edge type is not a subtype of `GenericEdge`."

**E-5. `## What the endpoints do` (L34-48) to about 10 lines:** keep L36-44; L45-48 becomes "A
node known only as the program runs (typed as a base node type or a union) is checked as it
connects, and one of the wrong class raises `TypeError` ([E1136](../reference/diagnostics/e11-1.md))."

**E-6. `## Edge abilities` (L146-203) to 4 lines:** "A walker can visit an edge as well as a node
(`visit [edge -->]`). There the walker's abilities for the edge's type run with `here` the edge, and
the edge's own abilities for the walker's type run with `visitor` the walker
([Visiting edges](visit.md#visiting-edges), [Abilities](abilities.md))." The Trip/Road example
(L160-203) and L151-158 move to visit.md "Visiting edges", after its first paragraph.

**E-7. Front matter description:** "Edge archetypes: declaring an edge type with its endpoints and
fields, reading its fields and its ends, edges in both directions, deleting one, and the default
edge." Keywords add `source, target, incoming edge`.

Net: about -100 lines, -2.3 KB on edges.md; visit.md +50 lines.

---

## 5. Compiler and tool issues (not docs edits)

**C-1. E2346 suggests a wire that then fails the build, for a name only a test annex uses.**
`wl/e1`: `main.test.jac` calls `reset` of `store`; E2346 says "add `store ++> main { reset }`".
Doing so passes `check` and `test`, and `run`/`build` then fail with E1146 "'reset' is wired into
'main', which never uses it". When the use is in a test annex, the message should give
`include store ++> main { reset }`.

**C-2. `check` and `build` disagree on E1146 for a test-only name.** Same project: with
`store ++> main { COUNT, reset }`, `neojac check main.jac`, `neojac check` and `neojac check base`
exit 0; `neojac build base` and `neojac run base` exit 1 with E1146. The wiring page's design
statement (L86-87, "an archwire.jac that one command takes, every command takes") says this cannot
happen. Either check must report E1146 (it judges the build's view) or build must count the
annex's use.

**C-3. E1146 gives no hint for the test case.** "'reset' is wired into 'main', which never uses
it" could add "if only its tests use it, make it an `include` wire" when a test annex of the
consumer spells the name.

**C-4. E2201 names a quoted-path module in a form that cannot be written.**
`web/twice.gen.ts` unplaced is "error[E2201]: '/web/twice.gen' is placed nowhere" (leading `/`,
no quotes). The name to write is `"web/twice.gen"`. (`wl/b1`)

**C-5. (Behaviour, not a defect) `neojac fmt` joins adjacent `;`-ended name lines in
`graph layers` into one `|` line** (`main;` + `extra;` become `main | extra;`, across a blank line),
but keeps names separated by a layer apart. Worth stating in docs (layers L-2), nothing to fix.

**C-6. (Minor) E2381 at 1-4 boxes does not mention the pattern exemption.** "a project of 4 boxes
needs 1 level at most" could add "list its modules at the top, or group a package with a pattern
(`lib.*`)". Optional.

## 6. The ten biggest changes

1. Layers: "A project with no layers" moves from L89 to the top and grows to answer `;`/`|`,
   files in other languages by name without extension, patterns only in a layer, and `create`'s
   `graph layers { main; }`.
2. Layers: the 17-box example appears once, in a new `## Nested layers` at the end; the copy in
   "What a box says it is for" becomes a 10-line fragment.
3. Layers: new 5-box `## A project with layers` example (proven) that says a module placed by name
   needs a rule into or out of a layer (E2099 gives it).
4. Layers: depth table's 1-to-4 row rewritten; "a layer that holds a pattern is never E2381" at any
   depth (proven), not only at the top.
5. Wiring: Wires table, its bullets and the Example move to the top; EBNF out (`neojac docs
   import_wire` prints it).
6. Wiring: new bullet "a name only the module's tests use is an `include` wire", with the proof
   that a plain wire passes check/test and fails build.
7. Wiring: per-language table cut to Python and TS; `import()` and the other whole-module forms
   say "a wire with no names, `m --> file;`"; C/C++/Rust rows become links to the interop pages.
8. Wiring: Example made lint-clean (bodies in impl annexes; it fails W3055 today) and one wire per
   provider and consumer, matching the skill.
9. Wiring: "What a command judges" condensed and moved down, detail merged into toolchain/arch.md;
   E2205-E2208 detail cut to one paragraph (diagnostics pages hold it).
10. Edges: two examples become one (fields, incoming edges with fields, ends, field write,
    delete); "no `source`/`target` field" added; edge abilities move to visit.md (link in visit.md
    L402 updated); GenericEdge to 3 lines.
