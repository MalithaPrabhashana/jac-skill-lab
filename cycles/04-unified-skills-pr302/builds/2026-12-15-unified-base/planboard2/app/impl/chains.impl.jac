impl Reach.next_of(at: Item) -> list[Item] {
    return [];
}

impl Reach.spread with Item entry {
    away = self.steps.get(jid(here), 0) + 1;
    fresh: list[Item] = [];
    for other in by_name(self.next_of(here)) {
        if jid(other) not in self.steps {
            self.steps[jid(other)] = away;
            self.found.append(Step(item=other, away=away));
            fresh.append(other);
        }
    }
    visit fresh;
}

impl Upstream.next_of(at: Item) -> list[Item] {
    return at.waits_on();
}

impl Downstream.next_of(at: Item) -> list[Item] {
    return at.waited_by();
}

impl FirstUnowned.judge with Item entry {
    if jid(here) == self.origin or here.finished() or isinstance(here, Milestone) {
        return;
    }
    if here.lead() is None {
        self.answer = Step(item=here, away=self.steps[jid(here)]);
        disengage;
    }
}

impl ordered(found: list[Step]) -> list[Step] {
    return sorted(found, key=lambda (s: Step) -> tuple[int, str] { (s.away, s.item.name) });
}

impl blockers(item: Item) -> list[Step] {
    walk = Upstream(steps={jid(item): 0});
    item spawn walk;
    return ordered(walk.found);
}

impl dependents(item: Item) -> list[Step] {
    walk = Downstream(steps={jid(item): 0});
    item spawn walk;
    return ordered(walk.found);
}

impl nearest_unowned(item: Item) -> Step | None {
    walk = FirstUnowned(steps={jid(item): 0}, origin=jid(item));
    item spawn walk;
    return walk.answer;
}

impl ready_items(plan: Plan) -> list[Item] {
    return [
        i
        for i in plan.items()
        if not i.finished() and all([b.finished() for b in i.waits_on()])
    ];
}

impl Trail.step with Item entry {
    for other in by_name(here.waits_on()) {
        if jid(other) == self.goal {
            self.last = here;
            disengage;
        }
        if jid(other) not in self.seen {
            self.seen.add(jid(other));
            self.parent[jid(other)] = here;
            visit other;
        }
    }
}

impl trail(start: Item, goal: Item) -> list[Item] {
    walk = Trail(goal=jid(goal), seen={jid(start)});
    start spawn walk;
    at = walk.last;
    if at is None {
        return [];
    }
    path: list[Item] = [goal];
    while at is not None {
        path.insert(0, at);
        at = walk.parent.get(jid(at));
    }
    return path;
}

impl loop_through(after: Item, before: Item) -> list[Item] {
    if after is before {
        return [after, after];
    }
    path = trail(before, after);
    if not path {
        return [];
    }
    return [after] + path;
}

impl tangled(plan: Plan) -> list[Item] {
    left: dict[str, Item] = {jid(i): i for i in plan.items()};
    trimmed = True;
    while trimmed {
        trimmed = False;
        for (key, item) in list(left.items()) {
            ins = [b for b in item.waits_on() if jid(b) in left];
            outs = [a for a in item.waited_by() if jid(a) in left];
            if not ins or not outs {
                del left[key];
                trimmed = True;
            }
        }
    }
    return [i for i in plan.items() if jid(i) in left];
}

impl loops(plan: Plan) -> list[list[Item]] {
    found: list[list[Item]] = [];
    placed: set[str] = set();
    for item in tangled(plan) {
        if jid(item) in placed {
            continue;
        }
        cycle = trail(item, item);
        if not cycle {
            continue;
        }
        found.append(cycle);
        ahead = set([jid(s.item) for s in dependents(item)]);
        placed.add(jid(item));
        for s in blockers(item) {
            if jid(s.item) in ahead {
                placed.add(jid(s.item));
            }
        }
    }
    return found;
}

impl loop_text(cycle: list[Item]) -> str {
    if len(cycle) == 2 and cycle[0] is cycle[1] {
        return f"{cycle[0].name} waits for itself";
    }
    words = [f"{cycle[0].name} waits for {cycle[1].name}"];
    for item in cycle[2:] {
        words.append(f"which waits for {item.name}");
    }
    return ", ".join(words);
}
