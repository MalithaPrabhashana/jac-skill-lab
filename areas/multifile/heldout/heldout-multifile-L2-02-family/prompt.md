Build a family-tree program in Jac as a small package: people are nodes, parent links are edges, and a walker finds ancestors.

Contract (exact paths and names, because hidden tests import them):

- `family/people.jac`:
  - `node Person` with fields `name: str` and `born: int` (birth year).
  - `edge ParentOf` that goes from a parent `Person` to their child `Person`.
- `family/tree.jac` holds only declarations: the walker with its ability declared but without a body,
  and the four functions below declared with `;` and no body. Their bodies go in the annex file
  `family/tree.impl.jac` (inside the `family/` folder, next to `tree.jac`).
  - `walker Ancestors` with a field `found: list[str]` that starts empty. Spawned on a `Person`, it
    fills `found` with the name of every ancestor of that person (parents, grandparents, and so on),
    each name once and never the start person. The order of `found` does not matter.
  - `def add_parent(child: Person, parent: Person) -> None`: link `parent` to `child` with a `ParentOf`
    edge. Raise `ValueError`, and add nothing, if the parent is the child, if the parent is not born
    strictly before the child, if the parent is already a parent of the child, or if the child already
    has two parents.
  - `def ancestors(p: Person) -> list[str]`: the ancestor names, sorted. It must spawn `Ancestors`.
  - `def siblings(p: Person) -> list[str]`: the names of the other people who share at least one parent
    with `p` (half-siblings count), sorted, each once, never `p` itself.
  - `def generations(p: Person) -> int`: the number of generations recorded above `p`, following the
    longest line of parents. A person with no parents gives 0; one with parents but no grandparents
    gives 1.
- `family/__init__.jac`: re-exports `Person`, `ParentOf`, `Ancestors`, `add_parent`, `ancestors`,
  `siblings` and `generations`, so tests can write
  `import from family { Person, ParentOf, Ancestors, add_parent, ancestors, siblings, generations }`.
  Tests also import `Person` from `family.people` and expect it to be the same type.
- `main.jac` at the project root: imports from `family` and builds a small demo tree under
  `with entry:__main__ { ... }`. No top-level code may run when another file imports any of these
  modules.

Every person in the tests has a different name.

`jac check .` must report no errors and `jac run main.jac` must run.
