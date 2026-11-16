node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

def mentees_since(p: Person, year: int) -> list[str] {
    names = [m.name for m in [p ->:Mentors:active == True, since >= year:->]];
    return sorted(names);
}

walker LineageWalker {
    has children_map: dict[str, list[str]] = {};
    has visited: dict[str, bool] = {};

    can visit_children with Person entry {
        if self.visited.get(here.name) is None {
            self.visited[here.name] = True;
            self.children_map[here.name] = [k.name for k in [here ->:Mentors:active == True:->]];
            visit [here ->:Mentors:active == True:->];
        }
    }
}

def descendants_of(name: str, children_map: dict[str, list[str]], cache: dict[str, dict[str, bool]]) -> dict[str, bool] {
    if cache.get(name) is not None {
        return cache[name];
    }
    result: dict[str, bool] = {};
    for child in children_map.get(name, []) {
        result[child] = True;
        child_set = descendants_of(child, children_map, cache);
        for k in child_set.keys() {
            result[k] = True;
        }
    }
    cache[name] = result;
    return result;
}

def lineage_size(p: Person) -> dict[str, int] {
    w = p spawn LineageWalker();
    cache: dict[str, dict[str, bool]] = {};
    sizes: dict[str, int] = {};
    for name in w.children_map.keys() {
        sizes[name] = len(descendants_of(name, w.children_map, cache));
    }
    return sizes;
}

def retire(p: Person) -> int {
    edges = [edge p ->:Mentors:->];
    count = len(edges);
    del [edge p ->:Mentors:->];
    return count;
}
