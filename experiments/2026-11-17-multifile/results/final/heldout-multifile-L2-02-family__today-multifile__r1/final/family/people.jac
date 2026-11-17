node Person {
    has name: str;
    has born: int;
}

edge ParentOf: Person --> Person {}
