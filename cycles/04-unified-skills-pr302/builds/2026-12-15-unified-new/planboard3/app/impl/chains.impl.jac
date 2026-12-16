impl Reach.step with Item entry {
    d = self.steps[here.name];
    nexts = prereqs(here) if self.upstream else dependents(here);
    for n in nexts {
        if n.name not in self.steps {
            self.steps[n.name] = d + 1;
            self.found.append(n);
            visit n;
        }
    }
}

impl FindUnowned.step with Item entry {
    if here.name != self.origin and needs_owner(here) {
        self.hit = here;
        disengage;
    }
    d = self.steps[here.name];
    for n in prereqs(here) {
        if n.name not in self.steps {
            self.steps[n.name] = d + 1;
            visit n;
        }
    }
}

impl needs_owner(it: Item) -> bool {
    if isinstance(it, Milestone) or is_done(it) {
        return False;
    }
    if isinstance(it, Approval) {
        return approver_of(it) is None;
    }
    return lead_of(it) is None;
}

impl reach(start: Item, upstream: bool) -> list[Reached] {
    w = start spawn Reach(upstream=upstream, steps={start.name: 0});
    found = [Reached(item=it, steps=w.steps[it.name]) for it in w.found if it != start];
    return sorted(found, key=lambda (r: Reached) -> int { r.steps });
}

impl blocked_by(it: Item) -> list[Reached] {
    return reach(it, True);
}

impl impact(it: Item) -> list[Reached] {
    return reach(it, False);
}

impl unowned(it: Item) -> Reached | None {
    w = it spawn FindUnowned(origin=it.name, steps={it.name: 0});
    hit = w.hit;
    if hit is None {
        return None;
    }
    return Reached(item=hit, steps=w.steps[hit.name]);
}

impl ready -> list[Item] {
    return [it for it in items() if not is_done(it) and all(is_done(p) for p in prereqs(it))];
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    parent: dict[str, Item] = {};
    seen: set[str] = {start.name};
    queue: list[Item] = [start];
    i = 0;
    while i < len(queue) {
        cur = queue[i];
        i += 1;
        if cur.name == goal.name {
            path: list[Item] = [cur];
            while path[-1].name != start.name {
                path.append(parent[path[-1].name]);
            }
            path.reverse();
            return path;
        }
        for n in prereqs(cur) {
            if n.name not in seen {
                seen.add(n.name);
                parent[n.name] = cur;
                queue.append(n);
            }
        }
    }
    return [];
}

impl loop_if_waits(it: Item, on: Item) -> list[Item] {
    if it.name == on.name {
        return [it, it];
    }
    back = path_between(on, it);
    if not back {
        return [];
    }
    return [it] + back;
}

impl all_loops -> list[list[Item]] {
    state: dict[str, int] = {};
    loops: list[list[Item]] = [];
    keys: set[str] = set[str]();
    for start in items() {
        if state.get(start.name, 0) != 0 {
            continue;
        }
        path: list[Item] = [start];
        nexts: list[list[Item]] = [prereqs(start)];
        state[start.name] = 1;
        while path {
            if not nexts[-1] {
                state[path[-1].name] = 2;
                path.pop();
                nexts.pop();
                continue;
            }
            n = nexts[-1].pop(0);
            s = state.get(n.name, 0);
            if s == 0 {
                state[n.name] = 1;
                path.append(n);
                nexts.append(prereqs(n));
            } elif s == 1 {
                at = [p.name for p in path].index(n.name);
                cycle = path[at:] + [n];
                key = ",".join(sorted(set(c.name for c in cycle)));
                if key not in keys {
                    keys.add(key);
                    loops.append(cycle);
                }
            }
        }
    }
    return loops;
}

impl loop_text(cycle: list[Item]) -> str {
    return " -> ".join([c.name for c in cycle]);
}
