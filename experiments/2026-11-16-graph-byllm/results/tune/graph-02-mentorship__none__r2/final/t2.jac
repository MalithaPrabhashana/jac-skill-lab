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
    ben +>:Mentors:since=2021:+> cal;
    print([ann ->:Mentors:active, since >= 2019:-> ]);
}
