"""People in the tree and the parent link between them."""

node Person {
    has name: str;
    has born: int;
}

"""Goes from a parent to their child."""
edge ParentOf: Person --> Person {}
