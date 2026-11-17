import from .people { Person, ParentOf }

impl Ancestors.collect with Person entry {
    for p in [<-:ParentOf:<-] {
        if p.name not in self.found {
            self.found.append(p.name);
        }
    }
    visit [<-:ParentOf:<-];
}

impl add_parent(child: Person, parent: Person) -> None {
    if parent.name == child.name {
        raise ValueError("a person cannot be their own parent");
    }
    if parent.born >= child.born {
        raise ValueError("a parent must be born before their child");
    }
    existing_parents = [child <-:ParentOf:<-];
    if len(existing_parents) >= 2 {
        raise ValueError("a child cannot have more than two parents");
    }
    for existing in existing_parents {
        if existing.name == parent.name {
            raise ValueError("this parent is already linked to the child");
        }
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    result = p spawn Ancestors();
    return sorted(result.found);
}

impl siblings(p: Person) -> list[str] {
    parents = [p <-:ParentOf:<-];
    names: set[str] = set();
    for par in parents {
        for child in [par ->:ParentOf:->] {
            if child.name != p.name {
                names.add(child.name);
            }
        }
    }
    return sorted(list(names));
}

impl generations(p: Person) -> int {
    parents = [p <-:ParentOf:<-];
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
