impl Chain.onward(i: Item) -> list[Item] {
    return prerequisites(i);
}

impl Chain.step with Item entry {
    key = jid(here);
    if key in self.steps {
        self.found.append(here);
    } else {
        self.steps[key] = 0;
    }
    n = self.steps[key] + 1;
    fresh = [x for x in self.onward(here) if jid(x) not in self.steps];
    for x in fresh {
        self.steps[jid(x)] = n;
    }
    visit fresh;
}

impl Slips.onward(i: Item) -> list[Item] {
    return [d for d in dependents(i) if not is_done(d)];
}

impl Unowned.look with Item entry {
    if not self.found or self.found[-1] is not here {
        return;
    }
    if isinstance(here, Milestone) or is_done(here) {
        return;
    }
    if owner_of(here) is None {
        self.hit = here;
        disengage;
    }
}

impl PathBack.step with Item entry {
    if not self.seen {
        self.seen.add(jid(here));
    }
    fresh: list[Item] = [];
    for x in prerequisites(here) {
        if x is self.goal {
            self.parent["goal"] = here;
            self.reached = True;
            disengage;
        }
        if jid(x) not in self.seen {
            self.seen.add(jid(x));
            self.parent[jid(x)] = here;
            fresh.append(x);
        }
    }
    visit fresh;
}

impl with_steps(w: Chain) -> list[tuple[Item, int]] {
    return [(i, w.steps[jid(i)]) for i in w.found];
}

impl blocked_by(i: Item) -> list[tuple[Item, int]] {
    return with_steps(i spawn Chain());
}

impl impact(i: Item) -> list[tuple[Item, int]] {
    return with_steps(i spawn Slips());
}

impl nearest_unowned(i: Item) -> tuple[Item, int] | None {
    w = i spawn Unowned();
    hit = w.hit;
    if hit is None {
        return None;
    }
    return (hit, w.steps[jid(hit)]);
}

impl ready_items(plan: Plan) -> list[Item] {
    out: list[Item] = [];
    for i in items_of(plan) {
        if isinstance(i, Milestone) or is_done(i) {
            continue;
        }
        if all(is_done(p) for p in prerequisites(i)) {
            out.append(i);
        }
    }
    return out;
}

impl loop_from(start: Item, through: Item) -> list[Item] {
    w = through spawn PathBack(goal=start);
    if not w.reached {
        return [];
    }
    path: list[Item] = [start];
    cur: Item = w.parent["goal"];
    chain_back: list[Item] = [cur];
    while cur is not through {
        cur = w.parent[jid(cur)];
        chain_back.append(cur);
    }
    chain_back.reverse();
    path.extend(chain_back);
    path.append(start);
    return path;
}

impl loop_if_waits(a: Item, b: Item) -> list[Item] {
    if a is b {
        return [a, a];
    }
    return loop_from(a, b);
}

impl loops_in(plan: Plan) -> list[list[Item]] {
    loops: list[list[Item]] = [];
    covered: set[str] = set();
    for i in items_of(plan) {
        if jid(i) in covered {
            continue;
        }
        if i in prerequisites(i) {
            loops.append([i, i]);
            covered.add(jid(i));
            continue;
        }
        best: list[Item] = [];
        for p in prerequisites(i) {
            found = loop_from(i, p);
            if found and (not best or len(found) < len(best)) {
                best = found;
            }
        }
        if best {
            loops.append(best);
            for x in best {
                covered.add(jid(x));
            }
        }
    }
    return loops;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([x.name for x in loop]);
}
