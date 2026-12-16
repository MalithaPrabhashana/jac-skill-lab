def path_back(walk: Reach, start: str) -> list[str] {
    names: list[str] = [walk.last];
    while names[-1] != start {
        names.append(walk.came_from[names[-1]]);
    }
    names.reverse();
    return names;
}

impl MilestoneCheck.at_item with Item entry {
    self.seen.add(here.name);
    for before in [here ->:WaitsFor:->] {
        if before.name in self.seen {
            continue;
        }
        if isinstance(before, Milestone) {
            self.seen.add(before.name);
            visit before;
        } elif not before.done {
            self.blocked = True;
            disengage;
        }
    }
}

impl Reach.at_item with Item entry {
    if not self.depth {
        self.depth[here.name] = 0;
    }
    d = self.depth[here.name];
    nexts = [here <-:WaitsFor:<-] if self.forward else [here ->:WaitsFor:->];
    for n in nexts {
        if self.goal and n.name == self.goal {
            self.reached = True;
            self.last = here.name;
            disengage;
        }
        if n.name in self.depth {
            continue;
        }
        if self.skip_done and is_done(n) {
            continue;
        }
        self.depth[n.name] = d + 1;
        self.came_from[n.name] = here.name;
        self.order.append(n);
        visit n;
    }
}

impl FirstUnowned.check with Item entry {
    if self.depth[here.name] == 0 or isinstance(here, Milestone) {
        return;
    }
    if is_open(here) and owner_of(here) is None {
        self.found.append(here);
        disengage;
    }
}

impl is_done(it: Item) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    walk = it spawn MilestoneCheck();
    if walk.blocked {
        return False;
    }
    for m in items() {
        if m.name in walk.seen and isinstance(m, Milestone) {
            if (m spawn Reach(goal=m.name)).reached {
                return False;
            }
        }
    }
    return True;
}

impl is_open(it: Item) -> bool {
    return not is_done(it);
}

impl blocked_by(it: Item) -> list[Step] {
    walk = it spawn Reach();
    return [Step(item=n, steps=walk.depth[n.name]) for n in walk.order];
}

impl impact(it: Item) -> list[Step] {
    walk = it spawn Reach(forward=True, skip_done=True);
    return [Step(item=n, steps=walk.depth[n.name]) for n in walk.order];
}

impl ready -> list[Item] {
    found: list[Item] = [];
    for it in items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all([is_done(link.other) for link in waits_for(it)]) {
            found.append(it);
        }
    }
    return found;
}

impl unowned(it: Item) -> Step | None {
    walk = it spawn FirstUnowned();
    if not walk.found {
        return None;
    }
    hit = walk.found[0];
    return Step(item=hit, steps=walk.depth[hit.name]);
}

impl loop_through(it: Item, before: Item) -> list[str] {
    if it.name == before.name {
        return [it.name, it.name];
    }
    walk = before spawn Reach(goal=it.name);
    if not walk.reached {
        return [];
    }
    return [it.name] + path_back(walk, before.name) + [it.name];
}

impl add_wait(it: Item, before: Item, gap: int = 0, reason: str = "") {
    found = loop_through(it, before);
    if found and it.name != before.name {
        raise PlanError(
            f"{it.name} cannot wait for {before.name}: that would make a loop: {loop_text(found)}"
        );
    }
    link_wait(it, before, gap, reason);
}

impl loops -> list[list[str]] {
    found: list[list[str]] = [];
    covered: set[str] = set();
    for it in items() {
        if it.name in covered {
            continue;
        }
        walk = it spawn Reach(goal=it.name);
        if walk.reached {
            names = path_back(walk, it.name) + [it.name];
            found.append(names);
            for n in names {
                covered.add(n);
            }
        }
    }
    return found;
}

impl loop_text(names: list[str]) -> str {
    return " -> ".join(names) + " (each waits for the next)";
}
