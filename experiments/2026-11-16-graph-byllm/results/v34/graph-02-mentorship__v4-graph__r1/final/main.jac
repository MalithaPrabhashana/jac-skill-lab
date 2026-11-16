node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker Reach {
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
    return sorted([m.name for m in [p ->:Mentors:active == True, since >= year:->]]);
}

def lineage_size(p: Person) -> dict[str, int] {
    w = Reach();
    p spawn w;
    result: dict[str, int] = {};
    for person in w.seen {
        sub = Reach();
        person spawn sub;
        result[person.name] = len(sub.seen) - 1;
    }
    return result;
}

def retire(p: Person) -> int {
    n = len([edge p ->:Mentors:->]);
    del [edge p ->:Mentors:->];
    return n;
}
