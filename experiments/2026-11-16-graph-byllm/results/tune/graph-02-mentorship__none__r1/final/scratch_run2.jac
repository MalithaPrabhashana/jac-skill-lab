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
    dee = Person(name="Dee");
    ann +>:Mentors:since=2019:+> ben;
    ann +>:Mentors:since=2015:+> cal;
    ann +>:Mentors:since=2020, active=False:+> dee;
    for n in [ann ->:Mentors:active == True, since >= 2019:->] {
        print(n.name);
    }
}
