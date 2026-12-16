impl Chain.onward(it: Item) -> list[Item] {
    return [l.other for l in waits_for(it)];
}

impl Chain.wanted(it: Item) -> bool {
    return False;
}

impl Chain.step with Item entry {
    d = self.steps.get(here.name, 0);
    if self.hit is not None and d >= self.hit.steps {
        disengage;
    }
    nxt: list[Item] = [];
    for n in self.onward(here) {
        if n.name == self.start {
            if self.closer is None {
                self.closer = here;
            }
            continue;
        }
        if n.name in self.steps {
            continue;
        }
        self.steps[n.name] = d + 1;
        self.parent[n.name] = here;
        st = Step(item=n, steps=d + 1);
        self.found.append(st);
        if self.wanted(n) and (self.hit is None or n.seq < self.hit.item.seq) {
            self.hit = st;
        }
        nxt.append(n);
    }
    visit nxt;
}

impl Downstream.onward(it: Item) -> list[Item] {
    return [l.other for l in waited_on_by(it)];
}

impl FirstUnowned.wanted(it: Item) -> bool {
    return not isinstance(it, Milestone) and not is_done(it) and not has_owner(it);
}

impl nearest_first(found: list[Step]) -> list[Step] {
    return sorted(found, key=lambda (s: Step) -> tuple[int, int] { (s.steps, s.item.seq) });
}

impl blocked_by(it: Item) -> list[Step] {
    w = it spawn Upstream(start=it.name);
    return nearest_first(w.found);
}

impl impact(it: Item) -> list[Step] {
    w = it spawn Downstream(start=it.name);
    return nearest_first(w.found);
}

impl unowned(it: Item) -> Step | None {
    w = it spawn FirstUnowned(start=it.name);
    return w.hit;
}

impl ready -> list[Item] {
    out: list[Item] = [];
    for it in all_items() {
        if is_done(it) {
            continue;
        }
        if all([is_done(l.other) for l in waits_for(it)]) {
            out.append(it);
        }
    }
    return out;
}

impl trace(w: Chain, last: Item) -> list[Item] {
    path: list[Item] = [last];
    cur = last;
    while cur.name in w.parent {
        cur = w.parent[cur.name];
        path.append(cur);
    }
    path.reverse();
    return path;
}

impl loop_through(it: Item) -> list[Item] {
    w = it spawn Upstream(start=it.name);
    closer = w.closer;
    if closer is None {
        return [];
    }
    if closer is it {
        return [it, it];
    }
    return trace(w, closer) + [it];
}

impl wait_would_loop(it: Item, on: Item) -> list[Item] {
    if it is on {
        return [it, it];
    }
    w = on spawn Upstream(start=on.name);
    if it.name not in w.parent {
        return [];
    }
    return [it] + trace(w, it);
}

impl find_loops -> list[list[Item]] {
    loops: list[list[Item]] = [];
    covered: set[str] = set();
    for it in all_items() {
        if it.name in covered {
            continue;
        }
        cyc = loop_through(it);
        if cyc {
            loops.append(cyc);
            for c in cyc {
                covered.add(c.name);
            }
        }
    }
    return loops;
}

impl loop_text(cyc: list[Item]) -> str {
    return " -> ".join([c.name for c in cyc]);
}
