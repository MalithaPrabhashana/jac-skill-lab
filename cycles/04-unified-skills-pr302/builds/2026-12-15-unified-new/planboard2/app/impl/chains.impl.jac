impl Spread.onward(at: Item) -> list[Item] {
    return [];
}

impl Spread.spread with Item entry {
    here_key = jid(here);
    if not self.steps {
        self.steps[here_key] = 0;
    }
    if self.goal != "" and here_key == self.goal {
        disengage;
    }
    d = self.steps[here_key];
    for nxt in self.onward(here) {
        k = jid(nxt);
        if k not in self.steps {
            self.steps[k] = d + 1;
            self.parent[k] = here;
            self.reached.append(nxt);
            visit nxt;
        }
    }
}

impl Upstream.onward(at: Item) -> list[Item] {
    return [at ->:Waits:->];
}

impl Downstream.onward(at: Item) -> list[Item] {
    return [at <-:Waits:<-];
}

impl FirstUnowned.look with Item entry {
    d = self.steps.get(jid(here), 0);
    if self.hit_steps >= 0 and d > self.hit_steps {
        disengage;
    }
    if d > 0
        and not isinstance(here, Milestone)
        and not is_finished(here)
        and owner_of(here) is None
    {
        self.hits.append(here);
        self.hit_steps = d;
    }
}

impl nearest_first(w: Spread) -> list[Link] {
    links = [Link(it=x, steps=w.steps[jid(x)]) for x in w.reached];
    return sorted(links, key=lambda (l: Link) -> tuple[int, str] { (l.steps, l.it.name) });
}

impl blocked_by(it: Item) -> list[Link] {
    return nearest_first(it spawn Upstream());
}

impl impact(it: Item) -> list[Link] {
    return nearest_first(it spawn Downstream());
}

impl loop_through(waiter: Item, before: Item) -> list[str] {
    if waiter is before {
        return [waiter.name, waiter.name];
    }
    target = jid(waiter);
    w = before spawn Upstream(goal=target);
    if target not in w.steps {
        return [];
    }
    path: list[str] = [];
    at: Item = waiter;
    while jid(at) != jid(before) {
        path.append(at.name);
        at = w.parent[jid(at)];
    }
    path.append(before.name);
    path.reverse();
    return [waiter.name] + path;
}

impl add_wait(waiter: Item, before: Item, gap: int, reason: str) {
    if gap < 0 {
        raise PlanError(f"a gap is a number of working days, 0 or more, not {gap}");
    }
    if before in [waiter ->:Waits:->] {
        raise PlanError(f"{waiter.name} already waits for {before.name}");
    }
    cycle = loop_through(waiter, before);
    if cycle {
        raise PlanError(
            f"{waiter.name} cannot wait for {before.name}: that would make a loop, "
            f"{' -> '.join(cycle)} (each waits for the next)",
        );
    }
    waiter +>:Waits(gap=gap, reason=reason):+> before;
    forget_finished();
}

impl remove_wait(waiter: Item, before: Item) {
    if before not in [waiter ->:Waits:->] {
        raise PlanError(f"{waiter.name} does not wait for {before.name}");
    }
    waiter del ->:Waits:-> before;
    forget_finished();
}

impl ready_items -> list[Item] {
    out: list[Item] = [];
    for it in all_items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all([is_finished(b) for b in [it ->:Waits:->]]) {
            out.append(it);
        }
    }
    return out;
}

impl unowned(it: Item) -> Link | None {
    w = it spawn FirstUnowned();
    if not w.hits {
        return None;
    }
    best = sorted(w.hits, key=lambda (x: Item) -> str { x.name })[0];
    return Link(it=best, steps=w.hit_steps);
}
