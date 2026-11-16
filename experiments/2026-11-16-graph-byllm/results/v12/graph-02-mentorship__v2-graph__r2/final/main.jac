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
    return sorted([m.name for m in [p ->:Mentors:active == True, since >= year:->]]);
}

def descendant_names(n: Person, memo: dict[str, list[str]]) -> list[str] {
    if n.name in memo {
        return memo[n.name];
    }
    result: list[str] = [];
    for child in [n ->:Mentors:active == True:->] {
        if child.name not in result {
            result.append(child.name);
        }
        for d in descendant_names(child, memo) {
            if d not in result {
                result.append(d);
            }
        }
    }
    memo[n.name] = result;
    return result;
}

def lineage_size(p: Person) -> dict[str, int] {
    w = Collect();
    p spawn w;
    memo: dict[str, list[str]] = {};
    result: dict[str, int] = {};
    for person in w.seen {
        result[person.name] = len(descendant_names(person, memo));
    }
    return result;
}

def retire(p: Person) -> int {
    n = len([edge p ->:Mentors:->]);
    del [edge p ->:Mentors:->];
    return n;
}
