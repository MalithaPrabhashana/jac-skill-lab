impl Reach.spread with Item entry {
    d = self.steps[jid(here)];
    nexts = [->:Waits:->] if self.forward else [<-:Waits:<-];
    for n in nexts {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            self.found.append(n);
            visit n;
        }
    }
}

impl FirstUnowned.look with Item entry {
    d = self.depth[jid(here)];
    for n in [->:Waits:->] {
        if jid(n) in self.seen {
            continue;
        }
        self.seen.add(jid(n));
        self.depth[jid(n)] = d + 1;
        if not isinstance(n, Milestone) and not is_done(n) and owner_of(n) is None {
            self.answer = n;
            self.steps = d + 1;
            disengage;
        }
        visit n;
    }
}

impl Path.spread with Item entry {
    for n in [->:Waits:->] {
        if n is self.goal {
            self.came_from[jid(n)] = here;
            self.reached = True;
            disengage;
        }
        if jid(n) not in self.seen {
            self.seen.add(jid(n));
            self.came_from[jid(n)] = here;
            visit n;
        }
    }
}

impl reach(start: Item, forward: bool) -> list[tuple[Item, int]] {
    w = Reach(forward=forward);
    w.steps[jid(start)] = 0;
    start spawn w;
    return [(n, w.steps[jid(n)]) for n in w.found if n is not start];
}

impl blocked_by(it: Item) -> list[tuple[Item, int]] {
    return reach(it, True);
}

impl impact(it: Item) -> list[tuple[Item, int]] {
    return reach(it, False);
}

impl ready -> list[Item] {
    found: list[Item] = [];
    for it in all_items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all([is_done(target_of(w)) for w in waits_on(it)]) {
            found.append(it);
        }
    }
    return found;
}

impl unowned(it: Item) -> tuple[Item, int] | None {
    w = FirstUnowned();
    w.seen.add(jid(it));
    w.depth[jid(it)] = 0;
    it spawn w;
    answer = w.answer;
    if answer is None {
        return None;
    }
    return (answer, w.steps);
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = Path(goal=goal);
    w.seen.add(jid(start));
    start spawn w;
    if not w.reached {
        return [];
    }
    trail: list[Item] = [goal];
    at = w.came_from[jid(goal)];
    while at is not start {
        trail.append(at);
        at = w.came_from[jid(at)];
    }
    trail.append(start);
    trail.reverse();
    return trail;
}

impl loop_if_waits(waiter: Item, on: Item) -> list[Item] {
    if waiter is on {
        return [waiter, waiter];
    }
    back = path_between(on, waiter);
    if not back {
        return [];
    }
    return [waiter] + back;
}

impl loops -> list[list[Item]] {
    found: list[list[Item]] = [];
    placed: set[str] = set();
    for it in all_items() {
        if jid(it) in placed {
            continue;
        }
        ahead = {jid(n) for (n, _) in reach(it, True)};
        behind = {jid(n) for (n, _) in reach(it, False)};
        placed.add(jid(it));
        placed.update(ahead & behind);
        cycle = path_between(it, it);
        if cycle {
            found.append(cycle);
        }
    }
    return found;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([it.name for it in loop]);
}
