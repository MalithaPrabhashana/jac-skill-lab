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

def below(p: Person) -> list[Person] {
    w = Collect();
    p spawn w;
    return w.seen[1:];
}

def mentees_since(p: Person, year: int) -> list[str] {
    return sorted([m.name for m in [p ->:Mentors:active == True, since >= year:->]]);
}

def lineage_size(p: Person) -> dict[str, int] {
    sizes: dict[str, int] = {p.name: len(below(p))};
    for m in below(p) {
        sizes[m.name] = len(below(m));
    }
    return sizes;
}

def retire(p: Person) -> int {
    n = len([edge p ->:Mentors:->]);
    del [edge p ->:Mentors:->];
    del [edge p <-:Mentors:<-];
    return n;
}
