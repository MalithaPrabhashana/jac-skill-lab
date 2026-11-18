node Person {
    has name: str,
        born: int;
}

edge ParentOf : Person --> Person {}
