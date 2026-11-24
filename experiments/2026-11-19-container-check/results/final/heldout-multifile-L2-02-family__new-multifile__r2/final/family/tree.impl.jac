impl Ancestors.gather with Person entry {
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
    for ep in existing_parents {
        if ep is parent {
            raise ValueError("parent is already linked to this child");
        }
    }
    if len(existing_parents) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf():+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = Ancestors();
    p spawn w;
    return sorted(w.found);
}

impl siblings(p: Person) -> list[str] {
    result: list[str] = [];
    for par in [p<-:ParentOf:<-] {
        for child in [par->:ParentOf:->] {
            if (child is not p) and (child.name not in result) {
                result.append(child.name);
            }
        }
    }
    return sorted(result);
}

impl generations(p: Person) -> int {
    parents = [p<-:ParentOf:<-];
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
