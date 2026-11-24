"""Implementations for the family-tree declarations in tree.jac."""

impl Ancestors.collect with Person entry {
    for par in [here<-:ParentOf:<-] {
        if par.name not in self.found {
            self.found.append(par.name);
            visit par;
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
    existing_parents = [child<-:ParentOf:<-];
    for ep in existing_parents {
        if ep == parent {
            raise ValueError("this parent is already linked to the child");
        }
    }
    if len(existing_parents) >= 2 {
        raise ValueError("a child cannot have more than two parents");
    }
    parent +>:ParentOf():+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = Ancestors();
    w spawn p;
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    names: set[str] = set();
    for par in [p<-:ParentOf:<-] {
        for child in [par->:ParentOf:->] {
            if child != p {
                names.add(child.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    parents = [p<-:ParentOf:<-];
    if not parents {
        return 0;
    }
    best = 0;
    for par in parents {
        depth = 1 + generations(par);
        if depth > best {
            best = depth;
        }
    }
    return best;
}
