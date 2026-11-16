node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker Collector {
    has visited: dict[str, bool] = {};
    has adjacency: dict[str, list[str]] = {};

    can collect with Person entry {
        if here.name in self.visited {
            skip;
        }
        self.visited[here.name] = True;
        kids = [here ->:Mentors:active == True:->];
        names: list[str] = [];
        for k in kids {
            names.append(k.name);
        }
        self.adjacency[here.name] = names;
        visit [here ->:Mentors:active == True:->];
    }
}

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    dan = Person(name="Dan");
    ann +>:Mentors:since=2019:+> ben;
    ann +>:Mentors:since=2019:+> cal;
    ben +>:Mentors:since=2020:+> dan;
    cal +>:Mentors:since=2020:+> dan;

    w = Collector();
    ann spawn w;
    print(w.adjacency);
}
