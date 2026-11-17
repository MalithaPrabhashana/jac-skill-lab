import from family.people { Person, ParentOf }

impl Ancestors.collect {
    for p in [here<-:ParentOf:<-] {
        if p.name not in self.found {
            self.found.append(p.name);
            visit p;
        }
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent == child {
        raise ValueError("a parent cannot be their own child");
    }
    if not (parent.born < child.born) {
        raise ValueError("a parent must be born strictly before the child");
    }
    existing_parents = [child<-:ParentOf:<-];
    if parent in existing_parents {
        raise ValueError("parent is already a parent of this child");
    }
    if len(existing_parents) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    walker_inst = Ancestors();
    p spawn walker_inst;
    return sorted(walker_inst.found);
}

impl siblings(p: Person) -> list[str] {
    parents = [p<-:ParentOf:<-];
    names: set[str] = set();
    for parent in parents {
        for child in [parent->:ParentOf:->] {
            if child.name != p.name {
                names.add(child.name);
            }
        }
    }
    return sorted(list(names));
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
