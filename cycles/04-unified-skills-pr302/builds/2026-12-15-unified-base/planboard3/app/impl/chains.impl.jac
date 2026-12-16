impl Reach.step with Item entry {
    if here.name not in self.depth {
        self.depth[here.name] = 0;
    }
    d = self.depth[here.name];
    nxt = [->:WaitsFor:->] if self.upstream else [<-:WaitsFor:<-];
    fresh: list[Item] = [];
    for n in by_name(nxt) {
        if n.name not in self.depth {
            self.depth[n.name] = d + 1;
            self.found.append(n);
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindUnowned.step with Item entry {
    if here.name not in self.depth {
        self.depth[here.name] = 0;
    }
    d = self.depth[here.name];
    if d > 0
        and not self.state[here.name]
        and not isinstance(here, Milestone)
        and owner_of(here) is None
    {
        self.hit = here;
        self.steps = d;
        disengage;
    }
    fresh: list[Item] = [];
    for n in by_name([->:WaitsFor:->]) {
        if n.name not in self.depth {
            self.depth[n.name] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl by_name(its: list[Item]) -> list[Item] {
    return sorted(its, key=lambda (x: Item) -> str { x.name });
}

impl walk(called: str, upstream: bool) -> list[Step] {
    start = item(called);
    w = start spawn Reach(upstream=upstream);
    found = [Step(it, w.depth[it.name]) for it in w.found];
    return sorted(found, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.it.name) });
}

impl blocked_by(called: str) -> list[Step] {
    return walk(called, True);
}

impl impact(called: str) -> list[Step] {
    state = done_map();
    return [s for s in walk(called, False) if not state[s.it.name]];
}

impl ready -> list[Item] {
    state = done_map();
    return [
        it
        for it in items()
        if not state[it.name] and all(state[wait_target(e).name] for e in waits_of(it))
    ];
}

impl unowned(called: str) -> Step | None {
    start = item(called);
    w = start spawn FindUnowned(state=done_map());
    if w.hit is None {
        return None;
    }
    return Step(w.hit, w.steps);
}
