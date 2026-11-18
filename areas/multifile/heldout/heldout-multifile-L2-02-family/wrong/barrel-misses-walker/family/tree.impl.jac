impl Ancestors.climb {
    parents = [here <-:ParentOf:<-];
    for parent in parents {
        if parent.name not in self.found {
            self.found.append(parent.name);
        }
    }
    visit parents;
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent is child or parent.born >= child.born {
        raise ValueError("a parent must be another person born earlier");
    }
    current = [child <-:ParentOf:<-];
    if any(p is parent for p in current) {
        raise ValueError("already a parent");
    }
    if len(current) >= 2 {
        raise ValueError("a child has at most two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = p spawn Ancestors();
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    names: set[str] = set();
    for parent in [p <-:ParentOf:<-] {
        for kid in [parent ->:ParentOf:->] {
            if kid is not p {
                names.add(kid.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    best = 0;
    for parent in [p <-:ParentOf:<-] {
        best = max(best, 1 + generations(parent));
    }
    return best;
}
