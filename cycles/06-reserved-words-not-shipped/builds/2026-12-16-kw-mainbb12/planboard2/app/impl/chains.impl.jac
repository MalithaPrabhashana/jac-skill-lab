impl Reach.step with Item entry {
    key = jid(here);
    if key not in self.depth {
        self.depth[key] = 0;
    }
    steps = self.depth[key];
    nexts = [here ->:WaitsFor:->] if self.upstream else [here <-:WaitsFor:<-];
    for nxt in nexts {
        nxt_key = jid(nxt);
        if nxt_key not in self.depth {
            self.depth[nxt_key] = steps + 1;
            report nxt;
            visit nxt;
        }
    }
}

impl SeekUnowned.step with Item entry {
    key = jid(here);
    if not self.seen {
        self.seen.add(key);
        self.steps[key] = 0;
    } elif lacks_owner(here) {
        self.hit = here;
        disengage;
    }
    for nxt in [here ->:WaitsFor:->] {
        nxt_key = jid(nxt);
        if nxt_key not in self.seen {
            self.seen.add(nxt_key);
            self.steps[nxt_key] = self.steps[key] + 1;
            visit nxt;
        }
    }
}

impl Trace.step with Item entry {
    if jid(here) == self.goal {
        self.reached = True;
        disengage;
    }
    for nxt in [here ->:WaitsFor:->] {
        nxt_key = jid(nxt);
        if nxt_key not in self.parent {
            self.parent[nxt_key] = here;
            visit nxt;
        }
    }
}

impl reach(start: Item, upstream: bool) -> list[Reached] {
    walk = start spawn Reach(upstream=upstream);
    found = [Reached(item=i, steps=walk.depth[jid(i)]) for i in walk.reports];
    return sorted(found, key=lambda (r: Reached) -> int { r.steps });
}

impl lacks_owner(item: Item) -> bool {
    if is_done(item) {
        return False;
    }
    if isinstance(item, Task) {
        return lead_of(item) is None;
    }
    if isinstance(item, Approval) {
        return not staff_of(item, Role.APPROVER);
    }
    return False;
}

impl nearest_unowned(start: Item) -> Reached | None {
    walk = start spawn SeekUnowned();
    found = walk.hit;
    if found is None {
        return None;
    }
    return Reached(item=found, steps=walk.steps[jid(found)]);
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    walk = start spawn Trace(goal=jid(goal), parent={jid(start): start});
    if not walk.reached {
        return [];
    }
    path = [goal];
    at = goal;
    while jid(at) != jid(start) {
        at = walk.parent[jid(at)];
        path.append(at);
    }
    path.reverse();
    return path;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([i.name for i in loop]);
}

impl ready_items -> list[Item] {
    found: list[Item] = [];
    for item in items() {
        if isinstance(item, Milestone) or item.done {
            continue;
        }
        if all([is_done(before) for before in [item ->:WaitsFor:->]]) {
            found.append(item);
        }
    }
    return found;
}

impl find_loops -> list[list[Item]] {
    loops: list[list[Item]] = [];
    placed: set[str] = set();
    for item in items() {
        key = jid(item);
        if key in placed {
            continue;
        }
        if item in [item ->:WaitsFor:->] {
            placed.add(key);
            loops.append([item, item]);
            continue;
        }
        ahead = {jid(r.item) for r in reach(item, True)};
        behind = {jid(r.item) for r in reach(item, False)};
        tangle = ahead & behind;
        if not tangle {
            continue;
        }
        placed.add(key);
        placed.update(tangle);
        for nxt in [item ->:WaitsFor:->] {
            if jid(nxt) in tangle {
                loops.append([item] + path_between(nxt, item));
                break;
            }
        }
    }
    return loops;
}

impl wait_for(waiter_name: str, target_name: str, gap: int, reason: str) -> bool {
    waiter = find_item(waiter_name);
    target = find_item(target_name);
    if waiter != target {
        back = path_between(target, waiter);
        if back {
            loop = loop_text([waiter] + back);
            raise PlanError(
                f"'{waiter_name}' cannot wait for '{target_name}': that would make a loop {loop} "
                f"(each waits for the next)",
            );
        }
    }
    return add_wait(waiter_name, target_name, gap, reason);
}

impl loop_problems -> list[str] {
    return [f"loop: {loop_text(loop)} (each waits for the next)" for loop in find_loops()];
}

impl in_loop(item: Item) -> bool {
    for nxt in [item ->:WaitsFor:->] {
        if nxt == item or path_between(nxt, item) {
            return True;
        }
    }
    return False;
}
