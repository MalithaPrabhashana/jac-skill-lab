node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker CollectDescendants {
    has seen: list[Person] = [];

    can step with Person entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here->:Mentors:active==True:->];
    }
}

def mentees_since(p: Person, year: int) -> list[str] {
    names: list[str] = [];
    for n in [p->:Mentors:active==True:->] {
        e = [edge p->:Mentors:active==True:->n][0];
        if e.since >= year {
            names.append(n.name);
        }
    }
    names.sort();
    return names;
}

def lineage_size(p: Person) -> dict[str, int] {
    w = CollectDescendants();
    p spawn w;
    nodes = w.seen;

    result: dict[str, int] = {};
    for n in nodes {
        wn = CollectDescendants();
        n spawn wn;
        result[n.name] = len(wn.seen) - 1;
    }
    return result;
}

def retire(p: Person) -> int {
    edges = [edge p->:Mentors:->];
    count = len(edges);
    del [edge p->:Mentors:->];
    return count;
}
