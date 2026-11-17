Build a small transit map in Jac as a package, using nodes, an edge and a walker.

Files and names (hidden tests import them, run from the project root):

- `transit/stops.jac`: `node Stop` with fields `name: str` and `zone: int`.
- `transit/links.jac`: `edge Link` that goes from a `Stop` to a `Stop`, with a field `minutes: int`.
- `transit/routes.jac`:
  - `def connect(a: Stop, b: Stop, minutes: int)`: adds a one-way `Link` from `a` to `b`.
  - `walker Reach`: started on a `Stop`, it follows outgoing `Link` edges only (ignore every other edge
    type) and collects the stops it reaches. The map can have cycles.
  - `def reachable(start: Stop) -> list[str]`: spawns `Reach` on `start` and returns the names of every
    stop reachable from `start` (any number of hops), sorted alphabetically, each name once, `start`
    itself excluded even when a cycle leads back to it.
  - `def max_zone(start: Stop) -> int`: the highest `zone` among `start` and every stop reachable from it.
  - `def travel_time(path: list[Stop]) -> int`: the sum of `minutes` over the `Link` edges between each
    consecutive pair in `path` (from the earlier stop to the later one). A path of 0 or 1 stops takes 0.
    If a consecutive pair has no direct `Link` from the first to the second, raise `ValueError`.
- `transit/__init__.jac`: re-exports `Stop`, `Link`, `Reach`, `connect`, `reachable`, `max_zone` and
  `travel_time`, so callers can write `import from transit { Stop, connect, reachable }`. The names
  must be the same objects as the ones in the inner files.
- `main.jac` at the project root: builds a map of at least five stops with one cycle, using only
  imports from `transit`, and prints what is reachable from one stop and the travel time of one path.
  Put the demo under `with entry:__main__ { ... }`.

`jac check .` must report no errors and `jac run main.jac` must run.
