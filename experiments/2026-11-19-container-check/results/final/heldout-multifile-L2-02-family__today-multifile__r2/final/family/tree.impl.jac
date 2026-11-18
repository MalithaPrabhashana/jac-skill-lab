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
        raise ValueError("a parent must be born strictly before the child");
    }
    existing: list[Person] = [child<-:ParentOf:<-];
    for other in existing {
        if other == parent {
            raise ValueError("this parent is already linked to the child");
        }
    }
    if len(existing) >= 2 {
        raise ValueError("a child can only have two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = Ancestors();
    w spawn p;
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    names: list[str] = [];
    for parent in [p<-:ParentOf:<-] {
        for child in [parent->:ParentOf:->] {
            if child.name != p.name and child.name not in names {
                names.append(child.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    parents: list[Person] = [p<-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best = 0;
    for parent in parents {
        g = generations(parent);
        if g > best {
            best = g;
        }
    }
    return best + 1;
}
