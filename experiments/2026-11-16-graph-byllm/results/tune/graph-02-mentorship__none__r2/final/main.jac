node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker LineageCollector {
    has visited: dict[str, bool] = {};
    has adjacency: dict[str, list[str]] = {};

    can collect with Person entry {
        if here.name in self.visited {
            skip;
        }
        self.visited[here.name] = True;
        children = [here->:Mentors:active==True:->];
        names: list[str] = [];
        for child in children {
            names.append(child.name);
        }
        self.adjacency[here.name] = names;
        visit [here->:Mentors:active==True:->];
    }
}

def mentees_since(p: Person, year: int) -> list[str] {
    result: list[str] = [];
    for m in [p->:Mentors:active==True, since>=year:->] {
        result.append(m.name);
    }
    result.sort();
    return result;
}

def lineage_size(p: Person) -> dict[str, int] {
    collector = LineageCollector();
    p spawn collector;

    memo: dict[str, dict[str, bool]] = {};

    def descendants(name: str) -> dict[str, bool] {
        if name in memo {
            return memo[name];
        }
        result: dict[str, bool] = {};
        for child in collector.adjacency[name] {
            result[child] = True;
            for d in descendants(child) {
                result[d] = True;
            }
        }
        memo[name] = result;
        return result;
    }

    sizes: dict[str, int] = {};
    for name in collector.adjacency {
        sizes[name] = len(descendants(name));
    }
    return sizes;
}

def retire(p: Person) -> int {
    edges = [edge p->:Mentors:->];
    count = len(edges);
    for e in edges {
        del e;
    }
    return count;
}
