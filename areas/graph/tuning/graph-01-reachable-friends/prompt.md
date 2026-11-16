In `main.jac`, write Jac code for a small friendship graph.

Declare exactly these names, because other code will import them from `main.jac`:

- `node Person` with a field `name: str`
- `edge Friend` with no fields
- `def count_reachable(start: Person) -> int`

`count_reachable` returns how many distinct people can be reached from `start` by following `Friend` edges in their outgoing direction, any number of hops. Do not count `start` itself. Ignore every edge that is not a `Friend` edge. The graph can contain cycles.

Use a walker to do the traversal. Keep `main.jac` free of top-level code that runs on import.

Example: if Alice has a Friend edge to Bob, and Bob has a Friend edge to Carol, then `count_reachable(alice)` is 2.

The `jac` command is installed. Check your work before you finish.
