impl Ancestors.collect {
    for p in [here <-:ParentOf:<- ] {
        if p.name not in self.found {
            self.found.append(p.name);
            visit p;
        }
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent == child {
        raise ValueError("a person cannot be their own parent");
    }
    if not (parent.born < child.born) {
        raise ValueError("a parent must be born strictly before their child");
    }
    existing: list[Person] = [child <-:ParentOf:<- ];
    for ep in existing {
        if ep == parent {
            raise ValueError("parent is already linked to this child");
        }
    }
    if len(existing) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = Ancestors() spawn p;
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    found: list[str] = [];
    for par in [p <-:ParentOf:<- ] {
        for child in [par ->:ParentOf:-> ] {
            if child != p and child.name not in found {
                found.append(child.name);
            }
        }
    }
    return sorted(found);
}

impl generations(p: Person) -> int {
    parents = [p <-:ParentOf:<- ];
    if len(parents) == 0 {
        return 0;
    }
    best = 0;
    for par in parents {
        g = generations(par);
        if g + 1 > best {
            best = g + 1;
        }
    }
    return best;
}
