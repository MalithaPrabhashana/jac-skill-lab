impl Ancestors.visit_person with Person entry {
    for parent in [<-:ParentOf:<-] {
        if parent.name not in self.found {
            self.found.append(parent.name);
        }
        visit parent;
    }
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent.name == child.name {
        raise ValueError("A person cannot be their own parent.");
    }
    if not (parent.born < child.born) {
        raise ValueError("A parent must be born strictly before their child.");
    }
    existing: list[Person] = [child <-:ParentOf:<-];
    for ep in existing {
        if ep.name == parent.name {
            raise ValueError("This person is already a parent of the child.");
        }
    }
    if len(existing) >= 2 {
        raise ValueError("The child already has two parents.");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    aw = p spawn Ancestors();
    return sorted(aw.found);
}

impl siblings(p: Person) -> list[str] {
    names: set[str] = set();
    parents: list[Person] = [p <-:ParentOf:<-];
    for parent in parents {
        children: list[Person] = [parent ->:ParentOf:->];
        for c in children {
            if c.name != p.name {
                names.add(c.name);
            }
        }
    }
    return sorted(names);
}

impl generations(p: Person) -> int {
    parents: list[Person] = [p <-:ParentOf:<-];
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
