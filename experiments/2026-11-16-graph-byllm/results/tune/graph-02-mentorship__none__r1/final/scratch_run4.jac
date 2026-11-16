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
    ann +>:Mentors:since=2019:+> ben;
    ann +>:Mentors:since=2020:+> ben;

    edges = [ann ->:Mentors:->];
    print(len(edges));
}
