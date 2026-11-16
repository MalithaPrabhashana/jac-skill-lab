node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker CollectDescendants {
    has seen: set[str] = set();
    has nodes: list[Person] = [];

    can on_person with Person entry {
        key = jid(here);
        if key in self.seen {
            skip;
        }
        self.seen.add(key);
        self.nodes.append(here);
        visit [here ->:Mentors:active == True:->];
    }
}

def mentees_since(p: Person, year: int) -> list[str] {
    names = [n.name for n in [p ->:Mentors:active == True, since >= year:->]];
    return sorted(names);
}

def _descendant_names(n: Person, memo: dict[str, set[str]]) -> set[str] {
    key = jid(n);
    if key in memo {
        return memo[key];
    }
    acc: set[str] = set();
    for child in [n ->:Mentors:active == True:->] {
        acc.add(child.name);
        acc = acc | _descendant_names(child, memo);
    }
    memo[key] = acc;
    return acc;
}

def lineage_size(p: Person) -> dict[str, int] {
    result = p spawn CollectDescendants();
    memo: dict[str, set[str]] = {};
    out: dict[str, int] = {};
    for n in result.nodes {
        out[n.name] = len(_descendant_names(n, memo));
    }
    return out;
}

def retire(p: Person) -> int {
    victims = [edge p ->:Mentors:->];
    count = len(victims);
    del victims;
    return count;
}
