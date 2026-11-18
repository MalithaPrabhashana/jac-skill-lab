impl Ancestors.collect with Person entry {
    for par in [<-:ParentOf:<-] {
        if par.name not in self.found {
            self.found.append(par.name);
            visit par;
        }
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent == child {
        raise ValueError("A person cannot be their own parent.");
    }
    if not (parent.born < child.born) {
        raise ValueError("A parent must be born strictly before the child.");
    }
    existing = [child <-:ParentOf:<-];
    if parent in existing {
        raise ValueError("This person is already a parent of the child.");
    }
    if len(existing) >= 2 {
        raise ValueError("A child can have at most two parents.");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    result = p spawn Ancestors();
    return sorted(result.found);
}

impl siblings(p: Person) -> list[str] {
    names: list[str] = [];
    for par in [p <-:ParentOf:<-] {
        for ch in [par ->:ParentOf:->] {
            if ch.name != p.name and ch.name not in names {
                names.append(ch.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    parents = [p <-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best = 0;
    for par in parents {
        g = 1 + generations(par);
        if g > best {
            best = g;
        }
    }
    return best;
}
