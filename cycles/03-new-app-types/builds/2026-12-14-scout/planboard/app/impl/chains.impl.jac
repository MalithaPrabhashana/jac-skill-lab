impl Chain.onward(it: Item) -> list[Item] {
    return [];
}

impl Chain.step with Item entry {
    if not self.depth {
        self.depth[here.name] = 0;
    }
    steps = self.depth[here.name] + 1;
    for next in self.onward(here) {
        if self.depth.get(next.name, -1) == 0 {
            self.loops_back = True;
        }
        if next.name not in self.depth {
            self.depth[next.name] = steps;
            self.parent[next.name] = here.name;
            self.found.append(next);
            visit next;
        }
    }
}

impl Upstream.onward(it: Item) -> list[Item] {
    return [it ->:WaitsFor:->];
}

impl Downstream.onward(it: Item) -> list[Item] {
    return [it <-:WaitsFor:<-];
}

impl Unowned.stop_if_unowned(it: Item, owner: Person | None) -> bool {
    if self.depth[it.name] == 0 or self.done.get(it.name, False) or owner is not None {
        return False;
    }
    self.hit = it;
    return True;
}

impl Unowned.at_task with Task entry {
    if self.stop_if_unowned(here, self.plan.lead_of(here)) {
        disengage;
    }
}

impl Unowned.at_approval with Approval entry {
    if self.stop_if_unowned(here, self.plan.approver_of(here)) {
        disengage;
    }
}

impl reaches(walk: Chain) -> list[Reach] {
    return [Reach(item=it, steps=walk.depth[it.name]) for it in walk.found];
}

impl blocked_by(it: Item) -> Chain {
    return it spawn Upstream();
}

impl impact(it: Item) -> Chain {
    return it spawn Downstream();
}

impl ready(plan: Plan) -> list[Item] {
    done = plan.done_states();
    found: list[Item] = [];
    for it in plan.items.values() {
        if done.get(it.name, False) {
            continue;
        }
        if all([done.get(before.name, False) for before in [it ->:WaitsFor:->]]) {
            found.append(it);
        }
    }
    return found;
}

impl nearest_unowned(plan: Plan, it: Item) -> Reach | None {
    walk = it spawn Unowned(plan=plan, done=plan.done_states());
    if walk.hit is None {
        return None;
    }
    return Reach(item=walk.hit, steps=walk.depth[walk.hit.name]);
}

impl loop_if_waits(it: Item, before: Item) -> list[str] {
    if it is before {
        return [it.name, it.name];
    }
    walk = before spawn Upstream();
    if it.name not in walk.depth {
        return [];
    }
    path = [it.name];
    at = it.name;
    while at != before.name {
        at = walk.parent[at];
        path.append(at);
    }
    path.reverse();
    return [it.name] + path;
}

impl find_loops(plan: Plan) -> list[list[str]] {
    state: dict[str, int] = {};
    loops: list[list[str]] = [];
    seen: set[str] = set();
    for first in plan.items.values() {
        if first.name in state {
            continue;
        }
        path: list[Item] = [first];
        nexts: list[list[Item]] = [[first ->:WaitsFor:->]];
        state[first.name] = 1;
        while path {
            if not nexts[-1] {
                state[path[-1].name] = 2;
                path.pop();
                nexts.pop();
                continue;
            }
            next = nexts[-1].pop(0);
            mark = state.get(next.name, 0);
            if mark == 0 {
                state[next.name] = 1;
                path.append(next);
                nexts.append([next ->:WaitsFor:->]);
            } elif mark == 1 {
                names = [p.name for p in path];
                ring = names[names.index(next.name):];
                low = ring.index(min(ring));
                ring = ring[low:] + ring[:low];
                key = " ".join(ring);
                if key not in seen {
                    seen.add(key);
                    loops.append(ring + [ring[0]]);
                }
            }
        }
    }
    return loops;
}

impl loop_text(names: list[str]) -> str {
    return " -> ".join(names);
}
