impl Chain.step with Item entry {
    near = self.dist[jid(here)];
    nexts = [here ->:Waits:->] if self.forward else [here <-:Waits:<-];
    fresh: list[Item] = [];
    for n in nexts {
        if jid(n) not in self.dist {
            self.dist[jid(n)] = near + 1;
            self.found.append(Step(item=n, steps=near + 1));
            fresh.append(n);
        }
    }
    visit fresh;
}

impl Unowned.look with Item entry {
    near = self.dist[jid(here)];
    if near > 0
        and not isinstance(here, Milestone)
        and not is_done(here)
        and lead_of(here) is None
    {
        self.found = here;
        self.steps = near;
        disengage;
    }
    fresh: list[Item] = [];
    for n in [here ->:Waits:->] {
        if jid(n) not in self.dist {
            self.dist[jid(n)] = near + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl Trace.follow with Item entry {
    fresh: list[Item] = [];
    for n in [here ->:Waits:->] {
        if jid(n) not in self.parent {
            self.parent[jid(n)] = here;
            if jid(n) == self.target {
                self.reached = True;
                disengage;
            }
            fresh.append(n);
        }
    }
    visit fresh;
}

impl blocked_by(i: Item) -> list[Step] {
    w = i spawn Chain(forward=True, dist={jid(i): 0});
    return w.found;
}

impl impact(i: Item) -> list[Step] {
    w = i spawn Chain(forward=False, dist={jid(i): 0});
    return w.found;
}

impl ready(plan: Plan) -> list[Item] {
    out: list[Item] = [];
    for i in items_of(plan) {
        if is_done(i) {
            continue;
        }
        if all(is_done(p) for p in prereqs(i)) {
            out.append(i);
        }
    }
    return out;
}

impl nearest_unowned(i: Item) -> Step | None {
    w = i spawn Unowned(dist={jid(i): 0});
    found = w.found;
    if found is None {
        return None;
    }
    return Step(item=found, steps=w.steps);
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = start spawn Trace(target=jid(goal));
    if not w.reached {
        return [];
    }
    path: list[Item] = [goal];
    cur = w.parent[jid(goal)];
    while jid(cur) != jid(start) {
        path.insert(0, cur);
        cur = w.parent[jid(cur)];
    }
    path.insert(0, start);
    return path;
}

impl loop_if_waits(waiter: Item, on: Item) -> list[Item] {
    if jid(waiter) == jid(on) {
        return [waiter, waiter];
    }
    back = path_between(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([i.name for i in loop]);
}

impl find_loops(plan: Plan) -> list[list[Item]] {
    loops: list[list[Item]] = [];
    placed: set[str] = set();
    for i in items_of(plan) {
        if jid(i) in placed {
            continue;
        }
        loop = path_between(i, i);
        if not loop {
            continue;
        }
        ahead = {jid(s.item) for s in blocked_by(i)};
        placed.add(jid(i));
        for s in impact(i) {
            if jid(s.item) in ahead {
                placed.add(jid(s.item));
            }
        }
        loops.append(loop);
    }
    return loops;
}

impl wait_for(plan: Plan, waiter: str, on: str, gap: int, reason: str) -> Item {
    loop = loop_if_waits(find_item(plan, waiter), find_item(plan, on));
    if loop {
        raise PlanError(
            f"{waiter} cannot wait for {on}: that would make a loop: {loop_text(loop)}"
        );
    }
    return add_wait(plan, waiter, on, gap, reason);
}
