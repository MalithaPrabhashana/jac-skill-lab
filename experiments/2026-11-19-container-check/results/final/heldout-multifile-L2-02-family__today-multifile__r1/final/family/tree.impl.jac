impl Ancestors.collect {
    if not self.visited_root {
        self.visited_root = True;
    } elif here.name not in self.found {
        self.found.append(here.name);
    }
    visit [<-:ParentOf:<-];
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent == child {
        raise ValueError("a person cannot be their own parent");
    }
    if not (parent.born < child.born) {
        raise ValueError("a parent must be born before their child");
    }
    existing_parents = [child<-:ParentOf:<-];
    if parent in existing_parents {
        raise ValueError("this parent is already linked to this child");
    }
    if len(existing_parents) >= 2 {
        raise ValueError("a child can only have two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = p spawn Ancestors();
    return sorted(w.found);
}

def _children_of(p: Person) -> list[Person] {
    return [p->:ParentOf:->];
}

impl siblings(p: Person) -> list[str] {
    names: set[str] = set();
    for parent in [p<-:ParentOf:<-] {
        for child in _children_of(parent) {
            if child.name != p.name {
                names.add(child.name);
            }
        }
    }
    return sorted(names);
}

def _max_generation(p: Person) -> int {
    parents = [p<-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best = 0;
    for parent in parents {
        depth = 1 + _max_generation(parent);
        if depth > best {
            best = depth;
        }
    }
    return best;
}

impl generations(p: Person) -> int {
    return _max_generation(p);
}
