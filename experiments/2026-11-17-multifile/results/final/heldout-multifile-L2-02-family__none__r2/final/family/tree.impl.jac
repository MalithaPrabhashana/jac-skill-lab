impl Ancestors.collect with Person entry {
    for p in [<-:ParentOf:<-] {
        if p.name not in self.found {
            self.found.append(p.name);
            visit p;
        }
    }
}

impl add_parent {
    if parent == child {
        raise ValueError("parent cannot be the child");
    }
    if not (parent.born < child.born) {
        raise ValueError("parent must be born strictly before child");
    }
    existing: list[Person] = [child <-:ParentOf:<-];
    if parent in existing {
        raise ValueError("parent is already a parent of this child");
    }
    if len(existing) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors {
    result = p spawn Ancestors();
    return sorted(result.found);
}

impl siblings {
    names: list[str] = [];
    for parent in [p <-:ParentOf:<-] {
        for sib in [parent ->:ParentOf:->] {
            if sib.name != p.name and sib.name not in names {
                names.append(sib.name);
            }
        }
    }
    return sorted(names);
}

impl generations {
    parents = [p <-:ParentOf:<-];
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
    return 1 + best;
}
