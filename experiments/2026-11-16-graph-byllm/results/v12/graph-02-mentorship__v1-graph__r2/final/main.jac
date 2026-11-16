node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker Collect {
    has seen: list[Person] = [];

    can step with Person entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Mentors:active == True:->];
    }
}

def mentees_since(p: Person, year: int) -> list[str] {
    names: list[str] = [n.name for n in [p ->:Mentors:active == True, since >= year:->]];
    return sorted(names);
}

def lineage_size(p: Person) -> dict[str, int] {
    w = Collect();
    p spawn w;
    lineage: list[Person] = w.seen;

    result: dict[str, int] = {};
    for person in lineage {
        w2 = Collect();
        person spawn w2;
        result[person.name] = len(w2.seen) - 1;
    }
    return result;
}

def retire(p: Person) -> int {
    edges = [edge p ->:Mentors:->];
    count: int = len(edges);
    del [edge p ->:Mentors:->];
    return count;
}
