impl by_name(items: list[Item]) -> list[Item] {
    return sorted(items, key=lambda (i: Item) -> str { i.name });
}

impl Reach.at_item with Item entry {
    here_steps = self.steps.get(jid(here), 0);
    nexts: list[Item] = [here ->:Waits:->] if self.forward else [here <-:Waits:<-];
    fresh: list[Item] = [];
    for n in by_name(nexts) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = here_steps + 1;
            self.found.append(n);
            fresh.append(n);
        }
    }
    visit fresh;
}

impl blocked_by(i: Item) -> list[tuple[Item, int]] {
    w = i spawn Reach(forward=True, steps={jid(i): 0});
    return nearest_first([(n, w.steps[jid(n)]) for n in w.found]);
}

impl impact(i: Item) -> list[tuple[Item, int]] {
    w = i spawn Reach(forward=False, steps={jid(i): 0});
    return nearest_first([(n, w.steps[jid(n)]) for n in w.found]);
}

impl needs_owner(i: Item) -> bool {
    if is_done(i) {
        return False;
    }
    if isinstance(i, Task) {
        return lead_of(i) is None;
    }
    if isinstance(i, Approval) {
        return approver_of(i) is None;
    }
    return False;
}

impl FindUnowned.at_item with Item entry {
    here_steps = self.steps.get(jid(here), 0);
    if here_steps > 0 and needs_owner(here) {
        self.found = here;
        self.distance = here_steps;
        disengage;
    }
    fresh: list[Item] = [];
    for n in by_name([here ->:Waits:->]) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = here_steps + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl unowned(i: Item) -> tuple[Item, int] | None {
    w = i spawn FindUnowned(steps={jid(i): 0});
    found = w.found;
    if found is None {
        return None;
    }
    return (found, w.distance);
}

impl ready_items(items: list[Item]) -> list[Item] {
    out: list[Item] = [];
    for i in items {
        if isinstance(i, Milestone) or is_done(i) {
            continue;
        }
        if all(is_done(w) for w in [i ->:Waits:->]) {
            out.append(i);
        }
    }
    return out;
}

impl PathTo.at_item with Item entry {
    if jid(here) == self.target {
        self.reached = True;
        disengage;
    }
    fresh: list[Item] = [];
    for n in by_name([here ->:Waits:->]) {
        if jid(n) not in self.came_from {
            self.came_from[jid(n)] = here;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    w = start spawn PathTo(target=jid(goal), came_from={jid(start): start});
    if not w.reached {
        return [];
    }
    path: list[Item] = [goal];
    at = goal;
    while jid(at) != jid(start) {
        at = w.came_from[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_if_waits(i: Item, other: Item) -> list[Item] {
    if jid(i) == jid(other) {
        return [i, i];
    }
    back = path_between(other, i);
    if not back {
        return [];
    }
    return [i] + back;
}

impl find_loops(items: list[Item]) -> list[list[Item]] {
    state: dict[str, int] = {};
    loops: list[list[Item]] = [];
    seen_loops: set[str] = set();
    for first in items {
        if state.get(jid(first), 0) != 0 {
            continue;
        }
        stack: list[Item] = [first];
        pending: list[list[Item]] = [by_name([first ->:Waits:->])];
        state[jid(first)] = 1;
        while stack {
            if not pending[-1] {
                state[jid(stack[-1])] = 2;
                stack.pop();
                pending.pop();
                continue;
            }
            n = pending[-1].pop(0);
            mark = state.get(jid(n), 0);
            if mark == 0 {
                state[jid(n)] = 1;
                stack.append(n);
                pending.append(by_name([n ->:Waits:->]));
            } elif mark == 1 {
                at = 0;
                for (k, s) in enumerate(stack) {
                    if jid(s) == jid(n) {
                        at = k;
                    }
                }
                cycle = stack[at:];
                low = 0;
                for (k, c) in enumerate(cycle) {
                    if c.name < cycle[low].name {
                        low = k;
                    }
                }
                turned = cycle[low:] + cycle[:low];
                key = " ".join(jid(c) for c in turned);
                if key not in seen_loops {
                    seen_loops.add(key);
                    loops.append(turned + [turned[0]]);
                }
            }
        }
    }
    return loops;
}

impl loop_text(loop: list[Item]) -> str {
    return " waits for ".join(i.name for i in loop);
}

impl nearest_first(found: list[tuple[Item, int]]) -> list[tuple[Item, int]] {
    return sorted(found, key=lambda (p: tuple[Item, int]) -> tuple[int, str] { (p[1], p[0].name) });
}
