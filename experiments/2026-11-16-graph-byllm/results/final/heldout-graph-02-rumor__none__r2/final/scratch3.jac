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

    nodes = [a ->:Trusts:-> ];
    es = [edge a ->:Trusts:-> ];
    i = 0;
    for e in es {
        print(e.weight, nodes[i].name);
        i += 1;
    }

    incoming_nodes = [b <-:Trusts:<- ];
    incoming_edges = [edge b <-:Trusts:<- ];
    print(incoming_nodes);
    print(incoming_edges);
}
