node Person {
    has name: str;
    has born: int;
}

edge ParentOf: Person --> Person {}

with entry:__main__ {
    p1 = Person(name="Alice", born=1950);
    p2 = Person(name="Bob", born=1980);
    p1 +>:ParentOf:+> p2;
    print("ok");
}
