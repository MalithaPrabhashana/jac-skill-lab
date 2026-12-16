impl Reach.step with Item entry {
    key = jid(here);
    if not self.steps {
        self.steps[key] = 0;
    }
    d = self.steps[key];
    if d > 0 {
        self.found.append(here);
    }
    nxt: list[Item] = [here <-:Waits:<-] if self.downstream else [here ->:Waits:->];
    fresh: list[Item] = [];
    for n in by_name(nxt) {
        k = jid(n);
        if k not in self.steps {
            self.steps[k] = d + 1;
            self.parent[k] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FirstUnowned.test_item with Item entry {
    if self.steps[jid(here)] == 0 or isinstance(here, Milestone) or is_done(here) {
        return;
    }
    if owner_of(here) is None {
        self.hit = here;
        disengage;
    }
}

impl by_name(xs: list[Item]) -> list[Item] {
    return sorted(xs, key=lambda (i: Item) -> str { i.name });
}

impl reach(start: Item, downstream: bool) -> Reach {
    return start spawn Reach(downstream=downstream);
}

impl links(w: Reach) -> list[Link] {
    found = [Link(item=i, steps=w.steps[jid(i)]) for i in w.found];
    return sorted(found, key=lambda (l: Link) -> tuple[int, str] { (l.steps, l.item.name) });
}

impl blocked_by(i: Item) -> list[Link] {
    return links(reach(i, False));
}

impl impact(i: Item) -> list[Link] {
    return links(reach(i, True));
}

impl ready_items -> list[Item] {
    ready: list[Item] = [];
    for i in items() {
        if is_done(i) {
            continue;
        }
        if all(is_done(wait_target(w)) for w in waits_of(i)) {
            ready.append(i);
        }
    }
    return ready;
}

impl first_unowned(i: Item) -> Item | None {
    w = i spawn FirstUnowned();
    return w.hit;
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = reach(start, False);
    if start is goal or jid(goal) not in w.steps {
        return [];
    }
    path: list[Item] = [goal];
    cur = goal;
    while cur is not start {
        cur = w.parent[jid(cur)];
        path.insert(0, cur);
    }
    return path;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([i.name for i in loop]);
}

impl add_wait(item_name: str, on_name: str, gap: int, reason: str) -> Waits {
    a = find_item(item_name);
    b = find_item(on_name);
    if gap < 0 {
        raise PlanError(f"a gap is a whole number of working days, 0 or more, not {gap}");
    }
    if a is b {
        raise PlanError(
            f"'{item_name}' cannot wait for itself: that is a loop ({item_name} -> {item_name})"
        );
    }
    if b in [a ->:Waits:->] {
        raise PlanError(
            f"'{item_name}' already waits for '{on_name}': `planboard unwait` it first to change "
            f"the gap or reason",
        );
    }
    back = path_between(b, a);
    if back {
        raise PlanError(
            f"'{item_name}' cannot wait for '{on_name}': that would make a loop, where each waits "
            f"for the next: {loop_text([a] + back)}",
        );
    }
    a +>:Waits(gap=gap, reason=reason):+> b;
    return [edge a ->:Waits:-> b][0];
}

impl remove_wait(item_name: str, on_name: str) {
    a = find_item(item_name);
    b = find_item(on_name);
    if b not in [a ->:Waits:->] {
        raise PlanError(f"'{item_name}' does not wait for '{on_name}'");
    }
    a del ->:Waits:-> b;
}

impl find_loops -> list[list[Item]] {
    loops: list[list[Item]] = [];
    everything = items();
    walks: dict[str, Reach] = {};
    for x in everything {
        if x in [x ->:Waits:->] {
            loops.append([x, x]);
        }
        walks[jid(x)] = reach(x, False);
    }
    placed: set[str] = set();
    for x in everything {
        if jid(x) in placed {
            continue;
        }
        w = walks[jid(x)];
        group = [y for y in w.found if jid(x) in walks[jid(y)].steps];
        if not group {
            continue;
        }
        placed.add(jid(x));
        for y in group {
            placed.add(jid(y));
        }
        closers = [t for t in group if x in [t ->:Waits:->]];
        t = sorted(
            closers, key=lambda (c: Item) -> tuple[int, str] { (w.steps[jid(c)], c.name) }
        )[0];
        loops.append(path_between(x, t) + [x]);
    }
    return loops;
}
