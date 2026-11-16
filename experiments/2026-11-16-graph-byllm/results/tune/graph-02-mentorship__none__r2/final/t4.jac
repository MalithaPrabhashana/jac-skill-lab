node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors:since=2019:+> ben;
    ann +>:Mentors:since=2020, active=False:+> cal;
    edges = [edge ann ->:Mentors:->];
    print(edges);
    print(len(edges));
    for e in edges {
        del e;
    }
    print([ann ->:Mentors:->]);
}
