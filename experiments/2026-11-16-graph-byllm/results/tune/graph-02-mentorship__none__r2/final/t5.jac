node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker Collector {
    has names: list[str] = [];

    can collect with Person entry {
        self.names.append(here.name);
        visit [here ->:Mentors:active == True:->];
    }
}

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors:since=2019:+> ben;
    ben +>:Mentors:since=2021:+> cal;

    w = Collector();
    ann spawn w;
    print(w.names);
}
