impl Ancestors.start with Person entry {
    for par in [here<-:ParentOf:<-] {
        if par.name not in self.found {
            self.found.append(par.name);
        }
    }
    visit [here<-:ParentOf:<-];
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent is child {
        raise ValueError("a person cannot be their own parent");
    }
    if not (parent.born < child.born) {
        raise ValueError("a parent must be born strictly before their child");
    }
    existing_parents = [child<-:ParentOf:<-];
    for p in existing_parents {
        if p is parent {
            raise ValueError("parent is already linked to this child");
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
    names: list[str] = [];
    for parent in [p<-:ParentOf:<-] {
        for child in [parent->:ParentOf:->] {
            if child is not p and child.name not in names {
                names.append(child.name);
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
        g = generations(parent);
        if g + 1 > best {
            best = g + 1;
        }
    }
    return best;
}
