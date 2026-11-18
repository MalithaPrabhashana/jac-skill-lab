"""The Person node and ParentOf edge that make up a family tree."""

node Person {
    has name: str,
        born: int;
}

edge ParentOf : Person --> Person {}
