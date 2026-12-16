impl Spread.at_item with Item entry {
    if not self.steps {
        self.steps[jid(here)] = 0;
    }
    d = self.steps[jid(here)];
    fresh: list[Item] = [];
    for n in next_of(here, self.upstream) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            self.found.append(Reach(item=n, steps=d + 1));
            fresh.append(n);
        }
    }
    visit fresh;
}

impl FindUnowned.at_item with Item entry {
    if not self.steps {
        self.steps[jid(here)] = 0;
    } elif not isinstance(here, Milestone) and is_open(here) and owner_of(here) is None {
        self.found = Reach(item=here, steps=self.steps[jid(here)]);
        disengage;
    }
    d = self.steps[jid(here)];
    fresh: list[Item] = [];
    for n in waits_for(here) {
        if jid(n) not in self.steps {
            self.steps[jid(n)] = d + 1;
            fresh.append(n);
        }
    }
    visit fresh;
}

impl next_of(it: Item, upstream: bool) -> list[Item] {
    if upstream {
        return waits_for(it);
    }
    return waited_by(it);
}

impl blocked_by(it: Item) -> list[Reach] {
    return (it spawn Spread(upstream=True)).found;
}

impl impact_of(it: Item) -> list[Reach] {
    return (it spawn Spread(upstream=False)).found;
}

impl nearest_unowned(it: Item) -> Reach | None {
    return (it spawn FindUnowned()).found;
}

impl ready_items -> list[Item] {
    ready: list[Item] = [];
    for it in items() {
        if isinstance(it, Milestone) or it.done {
            continue;
        }
        if all([is_done(before) for before in waits_for(it)]) {
            ready.append(it);
        }
    }
    return ready;
}

impl path_between(start: Item, goal: Item) -> list[Item] {
    if start is goal {
        return [start];
    }
    came_from: dict[str, Item] = {};
    seen: set[str] = {jid(start)};
    queue: list[Item] = [start];
    at = 0;
    while at < len(queue) {
        cur = queue[at];
        at += 1;
        for n in waits_for(cur) {
            if jid(n) in seen {
                continue;
            }
            seen.add(jid(n));
            came_from[jid(n)] = cur;
            if n is goal {
                path: list[Item] = [n];
                while path[-1] is not start {
                    path.append(came_from[jid(path[-1])]);
                }
                path.reverse();
                return path;
            }
            queue.append(n);
        }
    }
    return [];
}

impl loop_through(start: Item, goal: Item) -> list[Item] {
    back = path_between(goal, start);
    if not back {
        return [];
    }
    return [start] + back;
}

impl find_loops -> list[list[Item]] {
    order: dict[str, int] = {};
    for (i, it) in enumerate(items()) {
        order[jid(it)] = i;
    }
    index: dict[str, int] = {};
    low: dict[str, int] = {};
    on_stack: set[str] = set();
    stack: list[Item] = [];
    groups: list[list[Item]] = [];
    counter = 0;

    def strong(v: Item) {
        index[jid(v)] = counter;
        low[jid(v)] = counter;
        counter += 1;
        stack.append(v);
        on_stack.add(jid(v));
        for w in waits_for(v) {
            if jid(w) not in index {
                strong(w);
                low[jid(v)] = min(low[jid(v)], low[jid(w)]);
            } elif jid(w) in on_stack {
                low[jid(v)] = min(low[jid(v)], index[jid(w)]);
            }
        }
        if low[jid(v)] == index[jid(v)] {
            group: list[Item] = [];
            while stack {
                w = stack.pop();
                on_stack.remove(jid(w));
                group.append(w);
                if w is v {
                    break;
                }
            }
            groups.append(group);
        }
    }

    for it in items() {
        if jid(it) not in index {
            strong(it);
        }
    }
    loops: list[list[Item]] = [];
    for group in groups {
        first = min(group, key=lambda (g: Item) -> int { order.get(jid(g), 0) });
        if len(group) == 1 {
            if first in waits_for(first) {
                loops.append([first, first]);
            }
            continue;
        }
        members = {jid(g) for g in group};
        best: list[Item] = [];
        for n in waits_for(first) {
            if jid(n) in members {
                back = path_between(n, first);
                if back and (not best or len(back) + 1 < len(best)) {
                    best = [first] + back;
                }
            }
        }
        if best {
            loops.append(best);
        }
    }
    loops.sort(key=lambda (lp: list[Item]) -> int { order.get(jid(lp[0]), 0) });
    return loops;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([it.name for it in loop]);
}
