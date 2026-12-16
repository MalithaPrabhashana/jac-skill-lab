impl Reach.step with Item entry {
    d = self.steps[jid(here)];
    nexts = [here <-:Waits:<-] if self.backward else [here ->:Waits:->];
    fresh: list[Item] = [];
    for x in nexts {
        if jid(x) not in self.steps {
            self.steps[jid(x)] = d + 1;
            self.found.append(x);
            fresh.append(x);
        }
    }
    visit fresh;
}

impl FirstUnowned.step with Item entry {
    d = self.steps[jid(here)];
    if d > 0 and not is_done(here) and not has_owner(here) {
        self.hit = here;
        self.distance = d;
        disengage;
    }
    fresh: list[Item] = [];
    for x in [here ->:Waits:->] {
        if jid(x) not in self.steps {
            self.steps[jid(x)] = d + 1;
            fresh.append(x);
        }
    }
    visit fresh;
}

impl Trace.step with Item entry {
    fresh: list[Item] = [];
    for x in [here ->:Waits:->] {
        if jid(x) == self.goal {
            self.parent[self.goal] = here;
            self.hit = True;
            disengage;
        }
        if jid(x) not in self.parent {
            self.parent[jid(x)] = here;
            fresh.append(x);
        }
    }
    visit fresh;
}

impl reach(start: Item, backward: bool) -> list[Step] {
    w = Reach(backward=backward);
    w.steps[jid(start)] = 0;
    start spawn w;
    return [Step(item=x, steps=w.steps[jid(x)]) for x in w.found];
}

impl upstream(it: Item) -> list[Step] {
    return reach(it, False);
}

impl downstream(it: Item) -> list[Step] {
    return reach(it, True);
}

impl nearest_unowned(it: Item) -> Step | None {
    w = FirstUnowned();
    w.steps[jid(it)] = 0;
    it spawn w;
    found = w.hit;
    if found is None {
        return None;
    }
    return Step(item=found, steps=w.distance);
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = Trace(goal=jid(goal));
    start spawn w;
    if not w.hit {
        return [];
    }
    path: list[Item] = [goal];
    at = w.parent[jid(goal)];
    while at is not start {
        path.append(at);
        at = w.parent[jid(at)];
    }
    path.append(start);
    path.reverse();
    return path;
}

impl loop_if_waits(it: Item, other: Item) -> list[str] {
    if it is other {
        return [it.name, it.name];
    }
    back = path_between(other, it);
    if not back {
        return [];
    }
    return [it.name] + [x.name for x in back];
}

impl loop_through(it: Item) -> list[str] {
    return [x.name for x in path_between(it, it)];
}

impl find_loops -> list[list[str]] {
    loops: list[list[str]] = [];
    placed: set[str] = set();
    for x in all_items() {
        if jid(x) in placed {
            continue;
        }
        ahead = {jid(s.item) for s in upstream(x)};
        group = [s.item for s in downstream(x) if jid(s.item) in ahead];
        placed.add(jid(x));
        for g in group {
            placed.add(jid(g));
        }
        if group or x in [x ->:Waits:->] {
            loops.append(loop_through(x));
        }
    }
    return loops;
}

impl ready_items -> list[Item] {
    found: list[Item] = [];
    for it in all_items() {
        if is_done(it) {
            continue;
        }
        clear = True;
        for p in [it ->:Waits:->] {
            if not is_done(p) {
                clear = False;
                break;
            }
        }
        if clear {
            found.append(it);
        }
    }
    return found;
}
