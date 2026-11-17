# Findings: multifile

Explore batch of 2026-11-17-multifile: 10 jobs x (none, today-multifile) x 1 = 20 runs, all passed.
Turns/run: none 47.6, today 25.6. Counts below are runs that hit the stumble (none / today).
"Rule" = seen in 2 or more runs, or cost 5 or more turns once.

## Explore batch

| # | Sub-topic | Kind | Wrong code | Fix | Code | Runs (none / today) | Turns lost | Rule? |
|---|---|---|---|---|---|---|---|---|
| F1 | S5 | Trap | `edge Track { has minutes: int; }` in `graph/lines.jac` with the nodes in another file | import the node type into the edge file and give endpoints: `import from graph.stations { Station }` then `edge Track: Station --> Station { has minutes: int; }` | E2086 | 2 / 2 (metro, warehouse) | 2 to 3 each | yes |
| F2 | S6 | Trap | `def record(p: str) { global total_count; total_count += 1; }` | declare `glob total_count: int = 0;` at module level; functions assign it directly, no `global` | E0002, W2001 | 1 / 0 (counter) | 3 | with F3 |
| F3 | S6 | Trap | top-level `PARAGRAPH = """..."""` or `x = 1;` outside any block | `glob PARAGRAPH: str = """...""";` | E0005, E0030 | 2 / 0 (textkit, pipeline) | 1 to 2 each | yes |
| F4 | S6 | Trap | a multi-line text constant in `"..."` | `"""..."""` for text spanning lines | E0100 | 1 / 1 (pipeline) | 1 to 2 each | yes |
| F5 | S3 | Missing knowledge | from `tests/test_shapes.jac`: `import from shape { Circle }` (W1100 Module not found), then `import from ..shapes.shape { Circle }` (check passes, `jac test` fails "attempted relative import beyond top-level package") | `import from shapes.shape { Circle }`: no-dot paths start at the project root from every folder | W1100 | 1 / 0 (shapes) | about 10 (built a jac.toml experiment to find out) | yes (5+ turns) |
| F6 | S1 | Trap | experiments left inside the project: `scratch/models/book.jac` beside `models/book.jac`, `probe.jac`, `cleanup.jac` | `jac check .` checks every `.jac` file under the folder; a second copy of a package gives "Cannot assign Book to parameter 'book' of type Book"; probe in one file and leave it valid, or keep it outside the project | E1053 | 3 / 2 (library, pipeline, metro / bank, warehouse) | library 8, pipeline 8, others 1 to 3 | yes |
| F7 | S3 | Missing knowledge (tests folder) | `test basic_sanity { ... }` | `test "basic sanity" { ... }` | E0001 | 1 / 2 (bank, shapes) | 1 to 4 each | yes |
| F8 | S1 | Jac oddity | `jac run main.jac` prints `note: ... preferred native but did not lower; compiled in the server codespace (error[E5092]: ...)` before the real output | it is a note; the run succeeded (exit 0) | E5092 (in a note) | 3 / 3 (textkit, pipeline / textkit, bank, pipeline) | 1 to 3 each (reruns with `echo $?`, cache cleans) | yes |
| F9 | S8 | Missing knowledge | `obj Shape { def area -> float; }` with no body anywhere, then guessing the annex syntax | bodies in `shapes/shape.impl.jac` as `impl Circle.area -> float { ... }`, no import between the pair | E2087 | 1 / 0 (shapes) | about 8 | yes (5+ turns) |
| F10 | basics | Trap | `def add_book(self, book: Book)` in an obj | no `self` parameter; `self` is implicit | E2015 | 1 / 1 (library) | 1 to 2 each | yes |
| F11 | S2 | Trap | `import report;` where `report.jac` is a module | `report` is a keyword: `import from report { summary }` or name the file `reporting.jac` | E0013 | 1 / 0 (counter) | 2 | no |
| F12 | S2 | Trap | Python `from pkg.mod import add;` | `import from pkg.mod { add }` | E0005 | 1 / 0 (dice) | 1 | no |
| F13 | graph | Noise | walker `can x with root entry`, backtick filter, `len(walker)` | (graph area) | E1116, E0105, E1053 | 1 / 0 (metro) | 3 | no |
| F14 | harness | Noise for the score | today's skills point to `jac guide <x>`, which is denied in the sandbox | our skill must be self-contained, never "run jac guide" | n/a | 0 / 6 (17 denied calls) | 1 each | no |

What did not cause trouble: `__init__.jac` barrels (textkit, pipeline: both arms right first time),
`import a.b;` plus qualified use, sibling `.x` relative imports, circular imports (accepted by jac),
`glob` values imported by name (they stay live across modules on 0.39.2), self-registering modules.

No-skill students spent most turns learning Jac itself: `jac --help`, `jac create --kind cli` to read a
sample `main.jac` / `AGENTS.md` / `jac.toml` (10 of 10 runs), and scratch projects.

## Baseline batch (tuning tasks, none 2 + today 2 per task, 12 runs)

none 5/6 pass, 44.3 turns/run; today 6/6, 33.7 turns/run.

| # | Sub-topic | Kind | Wrong code | Fix | Code | Runs (none / today) | Turns lost | Rule? |
|---|---|---|---|---|---|---|---|---|
| F15 | S3 | Jac bug | inside `transit/`, `import from stops { Stop }` (bare sibling name) | `import from .stops { Stop }` or `import from transit.stops { Stop }` | none: check and run pass; `jac test` of any file importing the package prints `1 skipped`, exit 0 | 1 / 0 (transit none r1: the run's hidden tests all skipped, run failed) | whole run | yes (caused a fail) |
| F16 | S5 | Missing knowledge | `[a ->:Link:->:edge]`, backtick filters, `e.target` | `[edge a ->:Link:-> b]` gives the Link objects; read `.minutes` | E0105, E0003, E1030 | 2 / 1 (transit) | 3 to 10 each (transit none r2: 71 turns) | yes |
| F17 | basics | Trap | `sorted(ws, key=lambda w: (-c[w], w))` | `key=lambda (w: str) { (-c[w], w); }` | E0022 | 2 / 0 (tally) (+1 explore) | 1 to 2 each | yes |
| F1 again | S5 | Trap | `edge Link { has minutes: int; }` | typed endpoints + import | E2086 | 2 / 1 | 1 to 2 | already |
| F8 again | S1 | Jac oddity | E5092 note on a successful run | ignore | E5092 | 5 / 5 | 1 to 3 (reruns with `echo EXIT:$?`) | already |
| F7 again | S3 | | `test name {` | `test "name" {` | E0001 | 0 / 1 | 3 | already |
| F9 again | S8 | | no impl | `impl Event.price_for ...` | E2087 | 1 / 0 | 2 | already |
| F18 | S5 | Trap | `edge Link: Stop -> Stop` | `-->` | E0001 | 0 / 1 | 1 | no |
