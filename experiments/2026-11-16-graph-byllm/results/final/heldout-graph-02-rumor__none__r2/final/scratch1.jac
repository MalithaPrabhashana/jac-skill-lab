node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

with entry {
    a = Person(name="A");
    b = Person(name="B");
    a +>:Trusts(weight=5):+> b;
    print([a ->:Trusts:-> b]);
}
