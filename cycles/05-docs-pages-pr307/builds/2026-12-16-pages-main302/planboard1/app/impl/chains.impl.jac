impl by_item_name(xs: list[Item]) -> list[Item] {
    return sorted(xs, key=lambda (i: Item) -> str { i.name });
}

impl Reach.spread with Item entry {
    d = self.steps.get(jid(here), 0);
    self.steps[jid(here)] = d;
    nexts = [here ->:WaitsFor:->] if self.forward else [here <-:WaitsFor:<-];
    for n in by_item_name(nexts) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            self.found.append(Step(item=n, steps=d + 1));
            visit n;
        }
    }
}

impl FirstUnowned.look with Item entry {
    d = self.steps.get(jid(here), 0);
    if not self.steps {
        self.steps[jid(here)] = 0;
    } elif needs_owner(here) {
        self.found = Step(item=here, steps=d);
        disengage;
    }
    for n in by_item_name([here ->:WaitsFor:->]) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            visit n;
        }
    }
}

impl PathTo.follow with Item entry {
    self.seen.add(jid(here));
    for n in by_item_name([here ->:WaitsFor:->]) {
        if jid(n) in self.seen {
            continue;
        }
        self.seen.add(jid(n));
        self.came_from[jid(n)] = here;
        if jid(n) == self.goal {
            self.reached = True;
            disengage;
        }
        visit n;
    }
}

impl ordered(found: list[Step]) -> list[Step] {
    return sorted(found, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.item.name) });
}

impl blocked_by(it: Item) -> list[Step] {
    return ordered((it spawn Reach(forward=True)).found);
}

impl impact(it: Item) -> list[Step] {
    return ordered((it spawn Reach(forward=False)).found);
}

impl needs_owner(it: Item) -> bool {
    return not isinstance(it, Milestone) and not is_done(it) and owner_of(it) is None;
}

impl first_unowned(it: Item) -> Step | None {
    return (it spawn FirstUnowned()).found;
}

impl ready_items -> list[Item] {
    found: list[Item] = [];
    for it in all_items() {
        if isinstance(it, Milestone) or is_done(it) {
            continue;
        }
        if all([is_done(on) for on in [it ->:WaitsFor:->]]) {
            found.append(it);
        }
    }
    return found;
}

impl path_between(src: Item, dst: Item) -> list[Item] {
    if src is dst {
        return [src];
    }
    w = src spawn PathTo(goal=jid(dst));
    if not w.reached {
        return [];
    }
    path: list[Item] = [dst];
    while path[-1] is not src {
        path.append(w.came_from[jid(path[-1])]);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(it: Item, on: Item) -> list[Item] {
    back = path_between(on, it);
    if not back {
        return [];
    }
    return [it] + back;
}

impl find_loop -> list[Item] {
    for it in all_items() {
        for on in by_item_name([it ->:WaitsFor:->]) {
            cycle = loop_if_waits(it, on);
            if cycle {
                return cycle;
            }
        }
    }
    return [];
}

impl loop_text(cycle: list[Item]) -> str {
    return " waits for ".join([i.name for i in cycle]);
}
