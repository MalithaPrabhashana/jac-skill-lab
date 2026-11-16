In `main.jac`, write Jac code for a mentorship graph.

Declare exactly these names, because other code will import them from `main.jac`:

- `node Person` with a field `name: str`
- `edge Mentors` from `Person` to `Person`, with fields `since: int` and `active: bool` (default `True`). An edge from A to B means A mentors B.
- `def mentees_since(p: Person, year: int) -> list[str]`
- `def lineage_size(p: Person) -> dict[str, int]`
- `def retire(p: Person) -> int`

What each function does:

- `mentees_since` returns the names of the people `p` directly mentors through active `Mentors` edges whose `since` is `year` or later, sorted alphabetically.
- `lineage_size` looks at `p` and everyone below `p` (following active `Mentors` edges outward, any number of hops). For each of those people, keyed by name, it gives how many distinct people are below them. A person can have more than one mentor, so the same person can be reachable by more than one path; count them once. People with nobody below them map to 0. Use a walker for the traversal.
- `retire` deletes every outgoing `Mentors` edge of `p`, active or not, and returns how many it deleted. Edges coming into `p` stay. The people themselves stay.

Assume names are unique and there are no mentorship cycles. Keep `main.jac` free of top-level code that runs on import.

Example: if Ann mentors Ben since 2019 and Ben mentors Cal since 2021, then `mentees_since(ann, 2019)` is `["Ben"]` and `lineage_size(ann)` is `{"Ann": 2, "Ben": 1, "Cal": 0}`.

The `jac` command is installed. Check your work before you finish.
