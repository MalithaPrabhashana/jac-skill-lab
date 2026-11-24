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
        raise ValueError("a parent must be born strictly before their child");
    }
    if child in [parent->:ParentOf:->] {
        raise ValueError("parent is already a parent of this child");
    }
    if len([child<-:ParentOf:<-]) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors(p: Person) -> list[str] {
    w = Ancestors();
    w spawn p;
    result = w.found;
    result.sort();
    return result;
}

impl siblings(p: Person) -> list[str] {
    result: list[str] = [];
    for parent in [p<-:ParentOf:<-] {
        for child in [parent->:ParentOf:->] {
            if child != p and child.name not in result {
                result.append(child.name);
            }
        }
    }
    result.sort();
    return result;
}

impl generations(p: Person) -> int {
    parents = [p<-:ParentOf:<-];
    if len(parents) == 0 {
        return 0;
    }
    best: int = 0;
    for parent in parents {
        depth = generations(parent);
        if depth > best {
            best = depth;
        }
    }
    return best + 1;
}
