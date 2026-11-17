impl Ancestors.collect {
    for parent in [here <-:ParentOf:<-] {
        if parent.name not in self.found {
            self.found.append(parent.name);
            visit parent;
        }
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent is child {
        raise ValueError("a person cannot be their own parent");
    }
    if not (parent.born < child.born) {
        raise ValueError("parent must be born strictly before child");
    }
    existing_parents = [child <-:ParentOf:<-];
    for ep in existing_parents {
        if ep is parent {
            raise ValueError("parent is already linked to child");
        }
    }
    if len(existing_parents) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = p spawn Ancestors();
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    result: set[str] = set();
    for parent in [p <-:ParentOf:<-] {
        for child in [parent ->:ParentOf:->] {
            if not (child is p) {
                result.add(child.name);
            }
        }
    }
    return sorted(result);
}

impl generations(p: Person) -> int {
    parents = [p <-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best: int = 0;
    for parent in parents {
        depth = generations(parent);
        if depth + 1 > best {
            best = depth + 1;
        }
    }
    return best;
}
