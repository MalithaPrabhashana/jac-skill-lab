impl Chain.walk with Item entry {
    here_key = jid(here);
    if not self.distance {
        self.distance[here_key] = 0;
    }
    d = self.distance[here_key];
    nexts = waits_on(here) if self.upstream else waited_by(here);
    fresh: list[Item] = [];
    for n in nexts {
        key = jid(n);
        if key in self.distance {
            if self.distance[key] == 0 {
                self.loops_back = True;
            }
            continue;
        }
        if self.open_only and is_done(n) {
            continue;
        }
        self.distance[key] = d + 1;
        self.parent[key] = here;
        self.reached.append(Step(item=n, steps=d + 1));
        fresh.append(n);
    }
    visit fresh;
}

impl FindUnowned.walk with Item entry {
    here_key = jid(here);
    if not self.distance {
        self.distance[here_key] = 0;
    } elif is_open(here) and needs_owner(here) and owner_of(here) is None {
        self.found = here;
        self.steps = self.distance[here_key];
        disengage;
    }
    d = self.distance[here_key];
    fresh: list[Item] = [];
    for n in waits_on(here) {
        key = jid(n);
        if key not in self.distance {
            self.distance[key] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl needs_owner(it: Item) -> bool {
    return not isinstance(it, Milestone);
}

impl blocked_by(it: Item) -> Chain {
    return it spawn Chain(upstream=True);
}

impl impact_of(it: Item) -> Chain {
    return it spawn Chain(upstream=False, open_only=True);
}

impl nearest_unowned(it: Item) -> Step | None {
    w = it spawn FindUnowned();
    found = w.found;
    if found is None {
        return None;
    }
    return Step(item=found, steps=w.steps);
}

impl ready_items -> list[Item] {
    out: list[Item] = [];
    for it in items() {
        if isinstance(it, Milestone) or is_done(it) {
            continue;
        }
        if all([is_done(d) for d in waits_on(it)]) {
            out.append(it);
        }
    }
    return out;
}

impl wait_path(start: Item, goal: Item) -> list[Item] {
    if start == goal {
        return [start];
    }
    w = blocked_by(start);
    if jid(goal) not in w.distance {
        return [];
    }
    path = [goal];
    at = goal;
    while at != start {
        at = w.parent[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_through(it: Item) -> list[Item] {
    if wait_link(it, it) is not None {
        return [it, it];
    }
    w = blocked_by(it);
    if not w.loops_back {
        return [];
    }
    for st in w.reached {
        if it in waits_on(st.item) {
            return wait_path(it, st.item) + [it];
        }
    }
    return [];
}

impl would_loop(waiter: Item, on: Item) -> list[Item] {
    back = wait_path(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl find_loops -> list[list[Item]] {
    loops: list[list[Item]] = [];
    claimed: set[str] = set();
    for it in items() {
        if jid(it) in claimed {
            continue;
        }
        cycle = loop_through(it);
        if not cycle {
            continue;
        }
        up = blocked_by(it);
        down = it spawn Chain(upstream=False);
        claimed.add(jid(it));
        for key in up.distance {
            if key in down.distance {
                claimed.add(key);
            }
        }
        loops.append(cycle);
    }
    return loops;
}

impl loop_text(cycle: list[Item]) -> str {
    return " -> ".join([it.name for it in cycle]);
}
