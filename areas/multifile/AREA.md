# Area: multifile

How an agent splits one Jac program over several files and folders, and imports between them.
Server-side (plain `jac run`) programs only; client, multi-app workspaces and archwire are out of scope.
Grading checks every `.jac` file (`check_whole_program`), because `jac check main.jac` reads imports as
interfaces only.

## Sub-topics (coverage map)

| Id | Sub-topic | What it covers |
|---|---|---|
| S1 | Layout + entry | which files and folders; packages without `__init__.jac`; `main.jac` with `with entry:__main__`; no top-level code that runs on import |
| S2 | Import forms | `import from pkg.mod { A, b }` (no `;`), `import pkg.mod;` plus qualified use, `as` aliases |
| S3 | Path resolution | no-dot (project-root) vs dotted relative imports; nested depth; imports from a `tests/` folder; same-named module shadowing |
| S4 | Package barrels | `pkg/__init__.jac` that re-exports names so callers write `import from pkg { X }` |
| S5 | Types across files | obj, enum, node, edge, walker declared in one file and used, constructed, spawned or subclassed in another |
| S6 | Module state | `glob` values shared across modules, registries, mutation through functions, code that runs on import |
| S7 | Dependency shape | avoiding or handling circular imports; splitting shared types into a lower module |
| S8 | Decl/impl split | `.impl.jac` annex files next to their declaration file, inside package folders |

## Levels

| Level | Size of a good solution | Shape for this area |
|---|---|---|
| L1 | under 80 lines, 1 to 2 files | `main.jac` plus one helper module, or one module in one subfolder |
| L2 | 80 to 200 lines, 3 to 5 files | a small app with one or two package folders, maybe a barrel or an impl annex |
| L3 | 200 to 400 lines, 6 or more files | several packages that depend on each other, nested folders, shared state, tests in `tests/` |
