node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

with entry {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    a +>:Trusts(weight=5):+> b;
    a +>:Trusts(weight=9):+> c;
    es = [edge a ->:Trusts:-> ];
    print(es);
    for e in es {
        print(e.weight);
    }
    filtered = [a ->:Trusts:weight >= 6:-> ];
    print(filtered);
}
