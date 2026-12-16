impl Reach.spread with Item entry {
    at = self.steps.get(jid(here), 0);
    onward = [here <-:WaitsFor:<-] if self.back else [here ->:WaitsFor:->];
    fresh: list[Item] = [];
    for nxt in onward {
        key = jid(nxt);
        if key not in self.steps {
            self.steps[key] = at + 1;
            self.found.append(Reached(item=nxt, steps=at + 1));
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl FindUnowned.spread with Item entry {
    at = self.steps.get(jid(here), 0);
    if jid(here) != self.origin
        and isinstance(here, Task)
        and not here.done
        and not [here <-:Leads:<-]
    {
        self.found = here;
        self.found_steps = at;
        disengage;
    }
    fresh: list[Item] = [];
    for nxt in [here ->:WaitsFor:->] {
        key = jid(nxt);
        if key not in self.seen {
            self.seen.add(key);
            self.steps[key] = at + 1;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl FindPath.spread with Item entry {
    if jid(here) == self.goal {
        self.reached = True;
        disengage;
    }
    fresh: list[Item] = [];
    for nxt in [here ->:WaitsFor:->] {
        key = jid(nxt);
        if key not in self.seen {
            self.seen.add(key);
            self.parent[key] = here;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl reach(item: Item, back: bool) -> list[Reached] {
    walk = Reach(back=back);
    walk.steps[jid(item)] = 0;
    item spawn walk;
    return walk.found;
}

impl blocked_by(item: Item) -> list[Reached] {
    return reach(item, False);
}

impl impact_of(item: Item) -> list[Reached] {
    return reach(item, True);
}

impl ready_items -> list[Item] {
    found: list[Item] = [];
    for item in items() {
        if is_open(item) and all([is_done(before) for before in [item ->:WaitsFor:->]]) {
            found.append(item);
        }
    }
    return found;
}

impl unowned_behind(item: Item) -> Reached | None {
    walk = FindUnowned(origin=jid(item));
    walk.seen.add(jid(item));
    item spawn walk;
    found = walk.found;
    if found is None {
        return None;
    }
    return Reached(item=found, steps=walk.found_steps);
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    walk = FindPath(goal=jid(goal));
    walk.seen.add(jid(start));
    start spawn walk;
    if not walk.reached {
        return [];
    }
    path: list[Item] = [goal];
    at = goal;
    while jid(at) != jid(start) {
        at = walk.parent[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(item: Item, on: Item) -> list[Item] {
    if item is on {
        return [item, item];
    }
    back = path_between(on, item);
    if not back {
        return [];
    }
    return [item] + back;
}

impl cycle_through(item: Item) -> list[Item] {
    for before in [item ->:WaitsFor:->] {
        back = path_between(before, item);
        if back {
            return [item] + back;
        }
    }
    return [];
}

impl loops -> list[list[Item]] {
    reached: dict[str, set[str]] = {};
    for item in items() {
        reached[jid(item)] = {jid(r.item) for r in blocked_by(item)};
    }
    placed: set[str] = set();
    found: list[list[Item]] = [];
    for item in items() {
        key = jid(item);
        if key in placed {
            continue;
        }
        cycle = cycle_through(item);
        if not cycle {
            continue;
        }
        group = {other for other in reached[key] if key in reached[other]};
        group.add(key);
        placed.update(group);
        found.append(cycle);
    }
    return found;
}

impl loop_text(cycle: list[Item]) -> str {
    return " -> ".join([i.name for i in cycle]);
}
