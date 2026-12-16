impl Reach.step with Item entry {
    key = jid(here);
    if key not in self.steps {
        self.steps[key] = 0;
    }
    d = self.steps[key];
    nexts = here.prerequisites() if self.upstream else here.dependents();
    fresh: list[Item] = [];
    for n in nexts {
        nk = jid(n);
        if nk not in self.steps {
            self.steps[nk] = d + 1;
            self.found.append(Reached(it=n, steps=d + 1));
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindUnowned.step with Item entry {
    key = jid(here);
    if self.start == "" {
        self.start = key;
        self.steps[key] = 0;
        self.seen.add(key);
    } elif is_unowned(here) {
        self.found = here;
        disengage;
    }
    d = self.steps[key];
    fresh: list[Item] = [];
    for n in here.prerequisites() {
        nk = jid(n);
        if nk not in self.seen {
            self.seen.add(nk);
            self.steps[nk] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindPath.step with Item entry {
    if not self.seen {
        self.seen.add(jid(here));
    }
    fresh: list[Item] = [];
    for n in here.prerequisites() {
        nk = jid(n);
        if nk == self.target {
            self.parent[nk] = here;
            self.reached = True;
            disengage;
        }
        if nk not in self.seen {
            self.seen.add(nk);
            self.parent[nk] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl blocked_by(it: Item) -> list[Reached] {
    return (it spawn Reach(upstream=True)).found;
}

impl impact(it: Item) -> list[Reached] {
    return (it spawn Reach(upstream=False)).found;
}

impl unowned(it: Item) -> Reached | None {
    w = it spawn FindUnowned();
    found = w.found;
    if found is None {
        return None;
    }
    return Reached(it=found, steps=w.steps[jid(found)]);
}

impl is_unowned(it: Item) -> bool {
    if is_done(it) {
        return False;
    }
    if isinstance(it, Task) {
        return it.lead() is None;
    }
    if isinstance(it, Approval) {
        return it.approver() is None;
    }
    return False;
}

impl ready(plan: Plan) -> list[Item] {
    out: list[Item] = [];
    for it in plan.items() {
        if is_done(it) {
            continue;
        }
        if all([is_done(p) for p in it.prerequisites()]) {
            out.append(it);
        }
    }
    return out;
}

impl path_up(src: Item, dst: Item) -> list[Item] {
    w = src spawn FindPath(target=jid(dst));
    if not w.reached {
        return [];
    }
    path: list[Item] = [dst];
    cur = w.parent[jid(dst)];
    while jid(cur) != jid(src) {
        path.append(cur);
        cur = w.parent[jid(cur)];
    }
    path.append(src);
    path.reverse();
    return path;
}

impl loop_if_waits(waiter: Item, on: Item) -> list[Item] {
    if waiter == on {
        return [waiter, waiter];
    }
    back = path_up(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl find_loops(plan: Plan) -> list[list[Item]] {
    state: dict[str, int] = {};
    covered: set[str] = set();
    loops: list[list[Item]] = [];
    for top in plan.items() {
        if jid(top) in state {
            continue;
        }
        path: list[Item] = [top];
        pos: dict[str, int] = {jid(top): 0};
        nexts: list[list[Item]] = [top.prerequisites()];
        idx: list[int] = [0];
        state[jid(top)] = 1;
        while path {
            depth = len(path) - 1;
            if idx[depth] < len(nexts[depth]) {
                n = nexts[depth][idx[depth]];
                idx[depth] += 1;
                k = jid(n);
                seen = state.get(k, 0);
                if seen == 0 {
                    state[k] = 1;
                    pos[k] = len(path);
                    path.append(n);
                    nexts.append(n.prerequisites());
                    idx.append(0);
                } elif seen == 1 {
                    cycle = path[pos[k]:] + [n];
                    if any([jid(c) not in covered for c in cycle]) {
                        for c in cycle {
                            covered.add(jid(c));
                        }
                        loops.append(cycle);
                    }
                }
            } else {
                finished = path.pop();
                state[jid(finished)] = 2;
                pos.pop(jid(finished));
                nexts.pop();
                idx.pop();
            }
        }
    }
    return loops;
}

impl loop_text(cycle: list[Item]) -> str {
    return " -> ".join([c.name for c in cycle]);
}

impl add_wait(waiter: Item, on: Item, gap: int, reason: str) -> bool {
    if gap < 0 {
        raise PlanError(f"a gap is 0 working days or more, not {gap}");
    }
    if waiter == on {
        raise PlanError(f"'{waiter.name}' cannot wait for itself: that is a loop");
    }
    existing = wait_edge(waiter, on);
    if existing is not None {
        existing.gap = gap;
        existing.reason = reason;
        return False;
    }
    cycle = loop_if_waits(waiter, on);
    if cycle {
        raise PlanError(
            f"'{waiter.name}' cannot wait for '{on.name}': that would make a loop, "
            f"{loop_text(cycle)} (each waits for the next)",
        );
    }
    link_wait(waiter, on, gap, reason);
    return True;
}
