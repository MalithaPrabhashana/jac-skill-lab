impl Ancestors.collect with Person entry {
    for parent in [here<-:ParentOf:<-] {
        if parent.name not in self.found {
            self.found.append(parent.name);
            visit parent;
        }
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent == child {
        raise ValueError("a person cannot be their own parent");
    }
    if not (parent.born < child.born) {
        raise ValueError("parent must be born before the child");
    }
    existing = [child<-:ParentOf:<-];
    if parent in existing {
        raise ValueError("already a parent of this child");
    }
    if len(existing) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    result = p spawn Ancestors();
    return sorted(result.found);
}

impl siblings(p: Person) -> list[str] {
    names: set[str] = set();
    for parent in [p<-:ParentOf:<-] {
        for child in [parent->:ParentOf:->] {
            if child.name != p.name {
                names.add(child.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    parents = [p<-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best = 0;
    for parent in parents {
        depth = generations(parent);
        if depth > best {
            best = depth;
        }
    }
    return best + 1;
}
