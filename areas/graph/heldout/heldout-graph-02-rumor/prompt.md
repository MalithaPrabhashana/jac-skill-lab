Model who trusts whom in a small community and how a rumour spreads, in Jac, using nodes, edges and a walker.

Contract (exact names):
- `node Person` with `name: str`.
- `edge Trusts` from a person to a person they trust, with a field `weight: int` (1 to 10).
- `def trust(a: Person, b: Person, weight: int) -> None`: record that `a` trusts `b` with this weight.
  If `a` already trusts `b`, change the weight of that edge instead of adding another one.
- `def weight_of(a: Person, b: Person) -> int`: the weight of `a`'s trust in `b`, or 0 if there is none.
- `def trusted_by(p: Person, min_weight: int) -> list[str]`: names of the people who trust `p` with a
  weight of at least `min_weight`, sorted.
- `def spread(start: Person, min_weight: int, max_hops: int) -> list[str]`: a rumour starts at `start`.
  A person who hears it passes it on to everyone they trust with a weight of at least `min_weight`;
  each pass is one hop. Return the names of the people who hear it within `max_hops` hops, sorted,
  without `start`. Must use a walker. Trust can go in circles.
- `def distrust_weak(p: Person, below: int) -> int`: remove the trust edges pointing at `p` whose weight
  is less than `below`, and return how many were removed. Trust that `p` gives to others stays.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
