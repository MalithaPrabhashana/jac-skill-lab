impl Reach.step with Item entry {
    if not self.steps {
        self.steps[jid(here)] = 0;
    }
    d = self.steps[jid(here)];
    if d > 0 {
        self.hops.append(Hop(item=here, steps=d));
    }
    nexts = waits_for(here) if self.forward else waited_on_by(here);
    fresh: list[Item] = [];
    for n in nexts {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FirstUnowned.step with Item entry {
    if not self.steps {
        self.steps[jid(here)] = 0;
    }
    d = self.steps[jid(here)];
    if d > 0 and is_unowned(here) {
        self.found = Hop(item=here, steps=d);
        disengage;
    }
    fresh: list[Item] = [];
    for n in waits_for(here) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl Route.step with Item entry {
    self.seen.add(jid(here));
    if here is self.goal {
        self.reached = True;
        disengage;
    }
    fresh: list[Item] = [];
    for n in waits_for(here) {
        if jid(n) not in self.seen {
            self.seen.add(jid(n));
            self.came_from[jid(n)] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl blocked_by(it: Item) -> list[Hop] {
    return nearest_first((it spawn Reach(forward=True)).hops);
}

impl impact(it: Item) -> list[Hop] {
    return nearest_first((it spawn Reach(forward=False)).hops);
}

impl nearest_first(hops: list[Hop]) -> list[Hop] {
    return sorted(hops, key=lambda (h: Hop) -> tuple[int, str] { (h.steps, h.item.name) });
}

impl ready(plan: Plan) -> list[Item] {
    found: list[Item] = [];
    for it in plan.items() {
        if isinstance(it, Milestone) or is_done(it) {
            continue;
        }
        if all([is_done(prior) for prior in waits_for(it)]) {
            found.append(it);
        }
    }
    return found;
}

impl unowned(it: Item) -> Hop | None {
    return (it spawn FirstUnowned()).found;
}

impl is_unowned(it: Item) -> bool {
    if is_done(it) {
        return False;
    }
    if isinstance(it, Task) {
        return lead_of(it) is None;
    }
    if isinstance(it, Approval) {
        return approver_of(it) is None;
    }
    return False;
}

impl route(start: Item, goal: Item) -> list[Item] {
    w = start spawn Route(goal=goal);
    if not w.reached {
        return [];
    }
    path = [goal];
    while path[-1] is not start {
        path.append(w.came_from[jid(path[-1])]);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(waiter: Item, on: Item) -> list[Item] {
    if waiter is on {
        return [waiter, waiter];
    }
    back = route(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl tangles(plan: Plan) -> list[list[Item]] {
    order: dict[str, int] = {};
    low: dict[str, int] = {};
    held: set[str] = set();
    stack: list[Item] = [];
    found: list[list[Item]] = [];
    nexts: dict[str, list[Item]] = {};
    count = 0;
    for first in plan.items() {
        if jid(first) in order {
            continue;
        }
        order[jid(first)] = count;
        low[jid(first)] = count;
        count += 1;
        stack.append(first);
        held.add(jid(first));
        work: list[tuple[Item, int]] = [(first, 0)];
        while work {
            (v, i) = work[-1];
            kv = jid(v);
            if kv not in nexts {
                nexts[kv] = waits_for(v);
            }
            if i < len(nexts[kv]) {
                work[-1] = (v, i + 1);
                w = nexts[kv][i];
                kw = jid(w);
                if kw not in order {
                    order[kw] = count;
                    low[kw] = count;
                    count += 1;
                    stack.append(w);
                    held.add(kw);
                    work.append((w, 0));
                } elif kw in held {
                    low[kv] = min(low[kv], order[kw]);
                }
                continue;
            }
            work.pop();
            if work {
                ku = jid(work[-1][0]);
                low[ku] = min(low[ku], low[kv]);
            }
            if low[kv] == order[kv] {
                group: list[Item] = [];
                while True {
                    top = stack.pop();
                    held.remove(jid(top));
                    group.append(top);
                    if top is v {
                        break;
                    }
                }
                if len(group) > 1 {
                    found.append(by_name(group));
                }
            }
        }
    }
    return sorted(found, key=lambda (g: list[Item]) -> str { g[0].name });
}

impl loops(plan: Plan) -> list[list[Item]] {
    cycles: list[list[Item]] = [];
    for group in tangles(plan) {
        first = group[0];
        members = {jid(it) for it in group};
        best: list[Item] = [];
        for n in waits_for(first) {
            if jid(n) in members {
                back = route(n, first);
                if back and (not best or len(back) + 1 < len(best)) {
                    best = [first] + back;
                }
            }
        }
        cycles.append(best);
    }
    return cycles;
}

impl loop_text(cycle: list[Item]) -> str {
    names = [f"'{it.name}'" for it in cycle];
    return names[0] + " waits for " + ", which waits for ".join(names[1:]);
}
