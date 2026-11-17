impl Ancestors.traverse {
    for p in [here <-:ParentOf:<-] {
        if p.name not in self.found {
            self.found.append(p.name);
            visit p;
        }
    }
}

impl add_parent {
    if parent == child {
        raise ValueError("parent cannot be the child");
    }
    if not (parent.born < child.born) {
        raise ValueError("parent must be born strictly before the child");
    }
    if child in [parent ->:ParentOf:->] {
        raise ValueError("parent is already a parent of the child");
    }
    if len([child <-:ParentOf:<-]) >= 2 {
        raise ValueError("child already has two parents");
    }
    parent +>:ParentOf:+> child;
}

impl ancestors {
    res = p spawn Ancestors();
    return sorted(set(res.found));
}

impl siblings {
    names = set();
    for par in [p <-:ParentOf:<-] {
        for kid in [par ->:ParentOf:->] {
            if kid.name != p.name {
                names.add(kid.name);
            }
        }
    }
    return sorted(names);
}

impl generations {
    depth = 0;
    frontier = [p];
    while True {
        next_frontier = [];
        for n in frontier {
            for par in [n <-:ParentOf:<-] {
                if par not in next_frontier {
                    next_frontier.append(par);
                }
            }
        }
        if len(next_frontier) == 0 {
            break;
        }
        depth += 1;
        frontier = next_frontier;
    }
    return depth;
}
