node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker LineageWalker {
    has seen: list[Person] = [];

    can step with Person entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Mentors:active == True:->];
    }
}

def _descendants(p: Person, memo: dict[str, set[str]]) -> set[str] {
    if p.name in memo {
        return memo[p.name];
    }
    result: set[str] = set();
    children = [p ->:Mentors:active == True:->];
    for c in children {
        result.add(c.name);
        result = result.union(_descendants(c, memo));
    }
    memo[p.name] = result;
    return result;
}

def mentees_since(p: Person, year: int) -> list[str] {
    return sorted([m.name for m in [p ->:Mentors:active == True, since >= year:->]]);
}

def lineage_size(p: Person) -> dict[str, int] {
    w = LineageWalker();
    p spawn w;
    memo: dict[str, set[str]] = {};
    output: dict[str, int] = {};
    for person in w.seen {
        output[person.name] = len(_descendants(person, memo));
    }
    return output;
}

def retire(p: Person) -> int {
    n = len([edge p ->:Mentors:->]);
    del [edge p ->:Mentors:->];
    return n;
}
