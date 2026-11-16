node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

def mentees_since(p: Person, year: int) -> list[str] {
    names: list[str] = [];
    for n in [p ->:Mentors:active == True, since >= year:->] {
        names.append(n.name);
    }
    return sorted(names);
}

walker GatherSubtree {
    has adjacency: dict[str, list[str]] = {};

    can start with Person entry {
        if here.name in self.adjacency {
            return;
        }
        children: list[str] = [];
        for n in [here ->:Mentors:active == True:->] {
            children.append(n.name);
        }
        self.adjacency[here.name] = children;
        visit [here ->:Mentors:active == True:->];
    }
}

def descendant_set(name: str, adjacency: dict[str, list[str]], memo: dict[str, set[str]]) -> set[str] {
    if name in memo {
        return memo[name];
    }
    result: set[str] = set();
    for child in adjacency[name] {
        result.add(child);
        for d in descendant_set(child, adjacency, memo) {
            result.add(d);
        }
    }
    memo[name] = result;
    return result;
}

def lineage_size(p: Person) -> dict[str, int] {
    w = GatherSubtree();
    w spawn p;
    memo: dict[str, set[str]] = {};
    result: dict[str, int] = {};
    for name in w.adjacency {
        result[name] = len(descendant_set(name, w.adjacency, memo));
    }
    return result;
}

def retire(p: Person) -> int {
    count = len([p ->:Mentors:->]);
    del [p ->:Mentors:->];
    return count;
}
