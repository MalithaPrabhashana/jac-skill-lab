impl Reach.onward(at: Item) -> list[Item] {
    return [at ->:Waits:->];
}

impl Reach.step with Item entry {
    if not self.start {
        self.start = jid(here);
    }
    if jid(here) in self.seen {
        if jid(here) == self.start {
            self.loops_back = True;
        }
        return;
    }
    self.seen.add(jid(here));
    if jid(here) != self.start {
        self.found.append(here);
    }
    d = self.depth.get(jid(here), 0);
    nexts = sorted(self.onward(here), key=lambda (n: Item) -> str { n.name });
    for n in nexts {
        if jid(n) not in self.depth {
            self.depth[jid(n)] = d + 1;
        }
    }
    visit nexts;
}

impl ReachForward.onward(at: Item) -> list[Item] {
    return [at <-:Waits:<-];
}

impl FirstUnowned.step with Item entry {
    if not self.start {
        self.start = jid(here);
    }
    if jid(here) in self.seen {
        return;
    }
    self.seen.add(jid(here));
    if jid(here) != self.start
        and isinstance(here, Task)
        and not here.done
        and self.plan.lead(here) is None
    {
        self.hit = here;
        disengage;
    }
    visit sorted([->:Waits:->], key=lambda (n: Item) -> str { n.name });
}

impl PathBack.step with Item entry {
    if jid(here) in self.seen {
        return;
    }
    self.seen.add(jid(here));
    for n in sorted([->:Waits:->], key=lambda (n: Item) -> str { n.name }) {
        if jid(n) not in self.came_from {
            self.came_from[jid(n)] = here;
        }
        if jid(n) == self.goal {
            self.reached = True;
            disengage;
        }
    }
    visit sorted([->:Waits:->], key=lambda (n: Item) -> str { n.name });
}

impl ranked(w: Reach) -> list[Step] {
    out = [Step(item=i, steps=w.depth[jid(i)]) for i in w.found];
    return sorted(out, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.item.name) });
}

impl blocked_by(it: Item) -> list[Step] {
    return ranked(it spawn Reach());
}

impl impact(it: Item) -> list[Step] {
    return ranked(it spawn ReachForward());
}

impl ready(plan: Plan) -> list[Item] {
    out: list[Item] = [];
    for it in plan.items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all([plan.is_done(p) for p in plan.prereqs(it)]) {
            out.append(it);
        }
    }
    return out;
}

impl unowned(plan: Plan, it: Item) -> Item | None {
    return (it spawn FirstUnowned(plan=plan)).hit;
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = start spawn PathBack(goal=jid(goal));
    if not w.reached {
        return [];
    }
    path: list[Item] = [goal];
    at = goal;
    while jid(at) != jid(start) or len(path) == 1 {
        at = w.came_from[jid(at)];
        path.insert(0, at);
        if jid(at) == jid(start) {
            break;
        }
    }
    return path;
}

impl loop_if_waits(it: Item, before: Item) -> list[Item] {
    if jid(it) == jid(before) {
        return [it, it];
    }
    back = path_between(before, it);
    if not back {
        return [];
    }
    return [it] + back;
}

impl loops(plan: Plan) -> list[list[Item]] {
    out: list[list[Item]] = [];
    placed: set[str] = set();
    for it in plan.items() {
        if jid(it) in placed {
            continue;
        }
        w = it spawn Reach();
        if not w.loops_back {
            continue;
        }
        ahead = {jid(i) for i in w.found};
        behind = {jid(i) for i in (it spawn ReachForward()).found};
        placed.add(jid(it));
        for j in ahead & behind {
            placed.add(j);
        }
        out.append(path_between(it, it));
    }
    return out;
}

impl loop_text(cycle: list[Item]) -> str {
    return " -> ".join([i.name for i in cycle]);
}
