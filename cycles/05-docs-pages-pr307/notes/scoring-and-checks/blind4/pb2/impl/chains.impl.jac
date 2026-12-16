impl PathFinder.step with Item entry {
    self.seen.add(jid(here));
    if here is self.goal {
        self.found = True;
        disengage;
    }
    for nxt in [here ->:WaitsFor:->] {
        if jid(nxt) not in self.seen {
            self.seen.add(jid(nxt));
            self.parent[jid(nxt)] = here;
            visit nxt;
        }
    }
}

impl wait_path(start: Item, goal: Item) -> list[Item] {
    w = start spawn PathFinder(goal=goal);
    if not w.found {
        return [];
    }
    path: list[Item] = [goal];
    at = goal;
    while at is not start {
        at = w.parent[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_text(names: list[str]) -> str {
    return " -> ".join(names) + " (each waits for the next)";
}

impl safe_wait(it: Item, prereq: Item, gap: int, reason: str) {
    back = wait_path(prereq, it);
    if back {
        names = [it.name] + [x.name for x in back];
        raise PlanError(
            f"refused: {it.name} waiting for {prereq.name} would make a loop: {loop_text(names)}"
        );
    }
    add_wait(it, prereq, gap, reason);
}

impl Spread.step with Item entry {
    self.seen.add(jid(here));
    d = self.steps.get(jid(here), 0);
    nexts = [here <-:WaitsFor:<-] if self.forward else [here ->:WaitsFor:->];
    for n in nexts {
        if jid(n) not in self.seen {
            self.seen.add(jid(n));
            self.steps[jid(n)] = d + 1;
            self.found.append(Reach(it=n, steps=d + 1));
            visit n;
        }
    }
}

impl FirstUnowned.step with Item entry {
    self.seen.add(jid(here));
    d = self.steps.get(jid(here), 0);
    if d > 0 and not is_done(here) and not has_owner(here) {
        self.found = Reach(it=here, steps=d);
        disengage;
    }
    for n in [here ->:WaitsFor:->] {
        if jid(n) not in self.seen {
            self.seen.add(jid(n));
            self.steps[jid(n)] = d + 1;
            visit n;
        }
    }
}

impl blocked_by(it: Item) -> list[Reach] {
    return (it spawn Spread(forward=False)).found;
}

impl impact(it: Item) -> list[Reach] {
    return (it spawn Spread(forward=True)).found;
}

impl has_owner(it: Item) -> bool {
    if isinstance(it, Task) {
        return lead_of(it) is not None;
    }
    if isinstance(it, Approval) {
        return approver_of(it) is not None;
    }
    return True;
}

impl unowned(it: Item) -> Reach | None {
    return (it spawn FirstUnowned()).found;
}

impl ready -> list[Item] {
    out: list[Item] = [];
    for it in items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all(is_done(w.other) for w in waits_of(it)) {
            out.append(it);
        }
    }
    return out;
}

impl find_loops -> list[list[str]] {
    loops: list[list[str]] = [];
    covered: set[str] = set();
    for it in items() {
        if jid(it) in covered {
            continue;
        }
        for w in waits_of(it) {
            back = wait_path(w.other, it);
            if back {
                loops.append([it.name] + [x.name for x in back]);
                for x in back {
                    covered.add(jid(x));
                }
                break;
            }
        }
    }
    return loops;
}

impl loop_through(it: Item) -> list[str] {
    for w in waits_of(it) {
        back = wait_path(w.other, it);
        if back {
            return [it.name] + [x.name for x in back];
        }
    }
    return [];
}
