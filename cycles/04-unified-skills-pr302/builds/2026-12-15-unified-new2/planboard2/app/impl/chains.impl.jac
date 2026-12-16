impl Spread.at_item with Item entry {
    near = self.steps.get(jid(here), 0);
    nexts = [here ->:WaitsFor:->] if self.forward else [here <-:WaitsFor:<-];
    for n in sorted(nexts, key=name_of_item) {
        if jid(n) in self.steps {
            continue;
        }
        self.steps[jid(n)] = near + 1;
        self.found.append(Reached(item=n, steps=near + 1));
        visit n;
    }
}

impl FindUnowned.at_item with Item entry {
    near = self.steps.get(jid(here), 0);
    if near > 0 and not isinstance(here, Milestone) and is_open(here) and owner_of(here) is None {
        self.found = Reached(item=here, steps=near);
        disengage;
    }
    for n in sorted([here ->:WaitsFor:->], key=name_of_item) {
        if jid(n) in self.steps {
            continue;
        }
        self.steps[jid(n)] = near + 1;
        visit n;
    }
}

impl PathTo.at_item with Item entry {
    if jid(here) == self.goal {
        self.reached = True;
        disengage;
    }
    for n in sorted([here ->:WaitsFor:->], key=name_of_item) {
        if jid(n) in self.came_from {
            continue;
        }
        self.came_from[jid(n)] = here;
        visit n;
    }
}

impl spread(start: Item, forward: bool) -> list[Reached] {
    w = Spread(forward=forward);
    w.steps[jid(start)] = 0;
    start spawn w;
    return sorted(w.found, key=lambda (r: Reached) -> tuple[int, str] { (r.steps, r.item.name) });
}

impl blocked_by(item: Item) -> list[Reached] {
    return spread(item, True);
}

impl impact_of(item: Item) -> list[Reached] {
    return spread(item, False);
}

impl ready_items -> list[Item] {
    found: list[Item] = [];
    for item in all_items() {
        if isinstance(item, Milestone) or is_done(item) {
            continue;
        }
        if all([is_done(before) for before in [item ->:WaitsFor:->]]) {
            found.append(item);
        }
    }
    return found;
}

impl unowned_before(item: Item) -> Reached | None {
    w = FindUnowned();
    w.steps[jid(item)] = 0;
    item spawn w;
    return w.found;
}

impl path_between(source: Item, goal: Item) -> list[Item] {
    w = PathTo(goal=jid(goal));
    w.came_from[jid(source)] = source;
    source spawn w;
    if not w.reached {
        return [];
    }
    path: list[Item] = [goal];
    at = goal;
    while at is not source {
        at = w.came_from[jid(at)];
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

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([i.name for i in loop]) + " (each waits for the next)";
}

impl find_loops -> list[list[Item]] {
    items = all_items();
    reach: dict[str, set[str]] = {};
    for item in items {
        reach[jid(item)] = set([jid(r.item) for r in spread(item, True)]);
    }
    placed: set[str] = set();
    loops: list[list[Item]] = [];
    for item in items {
        key = jid(item);
        if key in placed {
            continue;
        }
        if item in [item ->:WaitsFor:->] {
            placed.add(key);
            loops.append([item, item]);
            continue;
        }
        group = [other for other in items if jid(other) in reach[key] and key in reach[jid(other)]];
        if not group {
            continue;
        }
        for other in group {
            placed.add(jid(other));
        }
        placed.add(key);
        firsts = [n for n in sorted([item ->:WaitsFor:->], key=name_of_item) if n in group];
        loops.append([item] + path_between(firsts[0], item));
    }
    return loops;
}

impl loop_problems -> list[str] {
    return [f"loop: {loop_text(loop)}" for loop in find_loops()];
}
