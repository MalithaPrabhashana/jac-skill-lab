Faked the walking: `find_route` in `store.jac` no longer uses a `walker` (no `spawn`/`visit`/`can ... entry`).
It builds up `dist`/`prev` with a plain `while frontier { ... }` loop that re-scans the frontier list each
time and calls `[node_here ->:Road:->]` itself, i.e. a textbook Dijkstra written as an ordinary function
instead of a graph walk. Place/Road nodes and edges are still real, and the shortest-path results (stops,
order, total distance) come out identical to the reference, so a user clicking around the UI has nothing
to notice. Only someone reading `store.jac` would see that the area's core idiom - a walker that traverses
the graph via `visit` - is simply absent.
