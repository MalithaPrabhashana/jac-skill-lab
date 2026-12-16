impl Reach.spread with Item entry {
    if not self.seen {
        self.seen.add(jid(here));
    }
    near = self.steps.get(jid(here), 0);
    nexts = [->:WaitsFor:->] if self.forward else [<-:WaitsFor:<-];
    fresh: list[Item] = [];
    for n in by_name(nexts) {
        key = jid(n);
        if key not in self.seen {
            self.seen.add(key);
            self.steps[key] = near + 1;
            self.found.append(n);
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindUnowned.search with Item entry {
    if not self.seen {
        self.seen.add(jid(here));
    }
    near = self.steps.get(jid(here), 0);
    fresh: list[Item] = [];
    for n in by_name([->:WaitsFor:->]) {
        key = jid(n);
        if key in self.seen {
            continue;
        }
        self.seen.add(key);
        self.steps[key] = near + 1;
        if not isinstance(n, Milestone) and not is_done(n) and owner_of(n) is None {
            self.result = Step(item=n, steps=near + 1);
            disengage;
        }
        fresh.append(n);
    }
    visit fresh;
}

impl FindPath.search with Item entry {
    if not self.seen {
        self.seen.add(jid(here));
    }
    fresh: list[Item] = [];
    for n in by_name([->:WaitsFor:->]) {
        if n is self.goal {
            self.came_from[jid(n)] = here;
            self.reached = True;
            disengage;
        }
        key = jid(n);
        if key not in self.seen {
            self.seen.add(key);
            self.came_from[key] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl reach(i: Item, forward: bool) -> list[Step] {
    w = i spawn Reach(forward=forward);
    found = [Step(item=n, steps=w.steps[jid(n)]) for n in w.found];
    return sorted(found, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.item.name) });
}

impl blockers(i: Item) -> list[Step] {
    return reach(i, True);
}

impl impacted(i: Item) -> list[Step] {
    return [s for s in reach(i, False) if not is_done(s.item)];
}

impl ready_items(plan: Plan) -> list[Item] {
    out: list[Item] = [];
    for i in items_of(plan) {
        if is_done(i) {
            continue;
        }
        if all([is_done(b) for b in waits_on(i)]) {
            out.append(i);
        }
    }
    return by_name(out);
}

impl unowned_before(i: Item) -> Step | None {
    w = i spawn FindUnowned();
    return w.result;
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = start spawn FindPath(goal=goal);
    if not w.reached {
        return [];
    }
    path: list[Item] = [goal];
    cur = w.came_from[jid(goal)];
    while cur is not start {
        path.append(cur);
        cur = w.came_from[jid(cur)];
    }
    path.append(start);
    path.reverse();
    return path;
}

impl loops(plan: Plan) -> list[list[Item]] {
    items = by_name(items_of(plan));
    ahead: dict[str, set[str]] = {};
    for i in items {
        ahead[jid(i)] = {jid(s.item) for s in reach(i, True)};
    }
    placed: set[str] = set();
    found: list[list[Item]] = [];
    for i in items {
        key = jid(i);
        if key in placed {
            continue;
        }
        cycle = path_between(i, i);
        if not cycle {
            continue;
        }
        placed.add(key);
        for j in items {
            if jid(j) in ahead[key] and key in ahead[jid(j)] {
                placed.add(jid(j));
            }
        }
        found.append(cycle);
    }
    return found;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([i.name for i in loop]);
}
