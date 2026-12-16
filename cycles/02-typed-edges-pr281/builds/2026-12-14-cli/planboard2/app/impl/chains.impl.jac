impl Reach.step with Item entry {
    key = jid(here);
    if key not in self.steps {
        self.steps[key] = 0;
    }
    d = self.steps[key];
    nexts: list[Item] = [here <-:WaitsFor:<-] if self.forward else [here ->:WaitsFor:->];
    fresh: list[Item] = [];
    for n in nexts {
        k = jid(n);
        if k in self.steps {
            continue;
        }
        if self.open_only and is_done(n) {
            continue;
        }
        self.steps[k] = d + 1;
        self.found.append(Reached(item=n, steps=d + 1));
        fresh.append(n);
    }
    visit fresh;
}

impl FindUnowned.step with Item entry {
    key = jid(here);
    if key not in self.steps {
        self.steps[key] = 0;
    }
    d = self.steps[key];
    fresh: list[Item] = [];
    for n in [here ->:WaitsFor:->] {
        k = jid(n);
        if k in self.steps {
            continue;
        }
        self.steps[k] = d + 1;
        if not isinstance(n, Milestone) and not is_done(n) and owner_of(n) is None {
            self.hit = Reached(item=n, steps=d + 1);
            disengage;
        }
        fresh.append(n);
    }
    visit fresh;
}

impl sorted_reached(found: list[Reached]) -> list[Reached] {
    return sorted(found, key=lambda (r: Reached) -> tuple[int, str] { (r.steps, r.item.name) });
}

impl blocked_by(it: Item) -> list[Reached] {
    w = it spawn Reach(forward=False);
    return sorted_reached(w.found);
}

impl impact(it: Item) -> list[Reached] {
    w = it spawn Reach(forward=True, open_only=True);
    return sorted_reached(w.found);
}

impl ready -> list[Item] {
    out: list[Item] = [];
    for it in all_items() {
        if is_done(it) {
            continue;
        }
        if all([is_done(before) for before in [it ->:WaitsFor:->]]) {
            out.append(it);
        }
    }
    return out;
}

impl unowned(it: Item) -> Reached | None {
    w = it spawn FindUnowned();
    return w.hit;
}

impl path_to(start: Item, goal: Item) -> list[Item] {
    came: dict[str, Item] = {};
    seen: set[str] = {jid(start)};
    queue: list[Item] = [start];
    at = 0;
    while at < len(queue) {
        cur = queue[at];
        at += 1;
        for n in [cur ->:WaitsFor:->] {
            if n == goal {
                path: list[Item] = [goal, cur];
                back = cur;
                while back != start {
                    back = came[jid(back)];
                    path.append(back);
                }
                path.reverse();
                return path;
            }
            k = jid(n);
            if k in seen {
                continue;
            }
            seen.add(k);
            came[k] = cur;
            queue.append(n);
        }
    }
    return [];
}

impl loop_through(it: Item) -> list[Item] {
    return path_to(it, it);
}

impl would_loop(called: str, on: str) -> list[Item] {
    it = item_named(called);
    other = item_named(on);
    if it == other {
        return [it, it];
    }
    back = path_to(other, it);
    if not back {
        return [];
    }
    return [it] + back;
}

impl find_loops -> list[list[Item]] {
    state: dict[str, int] = {};
    loops: list[list[Item]] = [];
    known: set[str] = set();
    for first in all_items() {
        if jid(first) in state {
            continue;
        }
        trail: list[Item] = [first];
        nexts: list[list[Item]] = [[first ->:WaitsFor:->]];
        state[jid(first)] = 1;
        while trail {
            if not nexts[-1] {
                state[jid(trail[-1])] = 2;
                trail.pop();
                nexts.pop();
                continue;
            }
            n = nexts[-1].pop(0);
            k = jid(n);
            mark = state.get(k, 0);
            if mark == 0 {
                state[k] = 1;
                trail.append(n);
                nexts.append([n ->:WaitsFor:->]);
            } elif mark == 1 {
                at = [jid(t) for t in trail].index(k);
                ring = trail[at:];
                low = min(range(len(ring)), key=lambda (i: int) -> str { ring[i].name });
                ring = ring[low:] + ring[:low];
                sig = "\n".join([r.name for r in ring]);
                if sig not in known {
                    known.add(sig);
                    loops.append(ring + [ring[0]]);
                }
            }
        }
    }
    return loops;
}

impl loop_text(loop: list[Item]) -> str {
    return " -> ".join([it.name for it in loop]);
}
