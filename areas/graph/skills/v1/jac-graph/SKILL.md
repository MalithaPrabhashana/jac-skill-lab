---
name: jac-graph
description: Write Jac graph code on jac 0.39 - nodes, typed edges, walkers, traversal, edge filters, deletion. Load before writing or fixing any Jac node/edge/walker code.
---

# Jac graph rules (jac 0.39)

Jac is not Python: blocks use `{ }`, statements end with `;`, every parameter, return and `has` field is typed.

- Every edge names its endpoints: `edge Follows: User --> User { has since: int = 0; }`. `edge E {}` is error E2086.
- Connect with a typed edge: `a +>:Follows(since=2020):+> b;`
- Out-neighbours `[a ->:Follows:->]`, in-neighbours `[a <-:Follows:<-]`.
- Filter on edge fields: `[a ->:Follows:since >= 2020:->]`. Compare booleans explicitly, `active == True`: the bare `:active:` form passes `jac check` but crashes `jac run`, even though warning W2075 suggests it.
- Narrow by node type with `[a -->][?:Post]`. Backtick filters like `(\`?Post)` and `-->:E:-->` are old syntax and do not parse.
- Edge objects: `[edge a ->:Follows:->]` (read `e.since`). Delete edges: `del [edge a ->:Follows:since < 2000:->];`
- Walker with cycle guard, then read its fields after spawning:
  `walker Reach { has seen: list[User] = []; can step with User entry { if here in self.seen { skip; } self.seen.append(here); visit [here ->:Follows:->]; } }`
  `w = Reach(); a spawn w; print(len(w.seen));`
- In a walker `here` is the current node and `self` the walker. `visit` takes nodes or edges, never names or strings.
- A walker ability on the root node is `with Root entry` (capital R); `root` is the value.
- Reserved words cannot be variable names: `walker`, `node`, `edge`, `root`, `here`, `visitor`, `visit`, `skip`, `spawn`.
- Parameterise generic types: `list[Task]`, `dict[str, int]`. Bare `list` or `dict` is E1036.
- Lambdas: `lambda (p: Post) -> int { return -p.ts; }`. Python's `lambda p: ...` does not parse.
- Optional fields: check before use, `if self.ticket is not None { here +>:Holds:+> self.ticket; }`.
- `root` persists between `jac run` calls (stored in `.jac/data`): anything you attach to `root` is still there next run. Build demo graphs on fresh nodes, or check for existing ones first.

Check with `jac check main.jac`, then `jac run main.jac`.
