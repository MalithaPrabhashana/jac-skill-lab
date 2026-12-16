node Person {
    has name: str,
        age: int = 0;
}

edge Knows: Person --> Person {
    has since: int = 2020;
}

with entry {
    ann = root ++> Person(name="Ann", age=31);
    bo = Person(name="Bo", age=27);
    cy = Person(name="Cy", age=45);
    ann +>:Knows(since=2015):+> bo;
    ann +>:Knows:+> cy;
    bo ++> cy;
    print([p.name for p in [ann ->:Knows:->]], [p.name for p in [ann ->:Knows:since < 2020:->]]);
    print(len([ann -->]), len([cy <--]), [e.since for e in [edge ann ->:Knows:->]]);
    print([p.name for p in [ann ->:Knows:->][?age > 30]], [p.name for p in [root --> [?:Person]]]);
}
