impl Ancestors.look {
    for p in [<-:ParentOf:<-] {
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
    existing: list[Person] = [child <-:ParentOf:<-];
    for ep in existing {
        if ep == parent {
            raise ValueError("this parent is already linked to this child");
        }
    }
    if len(existing) >= 2 {
        raise ValueError("a child cannot have more than two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = p spawn Ancestors();
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    result: list[str] = [];
    parents: list[Person] = [p <-:ParentOf:<-];
    for par in parents {
        children: list[Person] = [par ->:ParentOf:->];
        for c in children {
            if c.name != p.name and c.name not in result {
                result.append(c.name);
            }
        }
    }
    return sorted(result);
}

impl generations(p: Person) -> int {
    parents: list[Person] = [p <-:ParentOf:<-];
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
