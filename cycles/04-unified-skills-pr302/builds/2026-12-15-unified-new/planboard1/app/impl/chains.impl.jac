impl Reach.start with Item entry {
    here_steps = self.steps.get(jid(here), 0);
    nxt: list[Item] = [];
    near = sorted(
        [<-:WaitsFor:<-] if self.back else [->:WaitsFor:->], key=lambda (i: Item) -> str { i.name }
    );
    for other in near {
        key = jid(other);
        if key in self.steps {
            continue;
        }
        self.steps[key] = here_steps + 1;
        self.parent[key] = here;
        self.order.append(other);
        nxt.append(other);
        if self.target is not None and other is self.target {
            self.found = True;
            disengage;
        }
    }
    visit nxt;
}

impl reach(start: Item, back: bool) -> Reach {
    w = Reach(back=back);
    w.steps[jid(start)] = 0;
    return start spawn w;
}

impl loop_through(item: Item, other: Item) -> list[Item] {
    w = Reach(target=item);
    w.steps[jid(other)] = 0;
    other spawn w;
    if not w.found {
        return [];
    }
    path: list[Item] = [item];
    at = item;
    while at is not other {
        at = w.parent[jid(at)];
        path.append(at);
    }
    path.reverse();
    return [item] + path;
}

impl Unowned.start with Item entry {
    here_steps = self.seen.get(jid(here), 0);
    nxt: list[Item] = [];
    for other in sorted([->:WaitsFor:->], key=lambda (i: Item) -> str { i.name }) {
        key = jid(other);
        if key in self.seen {
            continue;
        }
        self.seen[key] = here_steps + 1;
        if needs_owner(other) {
            self.found = other;
            self.steps = here_steps + 1;
            disengage;
        }
        nxt.append(other);
    }
    visit nxt;
}

impl needs_owner(item: Item) -> bool {
    if is_done(item) {
        return False;
    }
    if isinstance(item, Task) {
        return lead_of(item) is None;
    }
    if isinstance(item, Approval) {
        return approver_of(item) is None;
    }
    return False;
}

impl blocked_by(item: Item) -> list[Step] {
    w = reach(item, False);
    steps = [Step(item=i, steps=w.steps[jid(i)]) for i in w.order if i is not item];
    return sorted(steps, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.item.name) });
}

impl impact(item: Item) -> list[Step] {
    w = reach(item, True);
    steps = [Step(item=i, steps=w.steps[jid(i)]) for i in w.order if i is not item];
    return sorted(steps, key=lambda (s: Step) -> tuple[int, str] { (s.steps, s.item.name) });
}

impl ready -> list[Item] {
    result: list[Item] = [];
    for item in all_items() {
        if isinstance(item, Milestone) or is_done(item) {
            continue;
        }
        if all([is_done(p) for p in [item ->:WaitsFor:->]]) {
            result.append(item);
        }
    }
    return result;
}

impl unowned(item: Item) -> Step | None {
    w = Unowned();
    w.seen[jid(item)] = 0;
    item spawn w;
    if w.found is None {
        return None;
    }
    return Step(item=w.found, steps=w.steps);
}

impl find_loop(items: list[Item]) -> list[Item] {
    inside = {jid(i) for i in items};
    if not items {
        return [];
    }
    at = sorted(items, key=lambda (i: Item) -> str { i.name })[0];
    path: list[Item] = [];
    where: dict[str, int] = {};
    while jid(at) not in where {
        where[jid(at)] = len(path);
        path.append(at);
        nxt = [
            p
            for p in sorted([at ->:WaitsFor:->], key=lambda (i: Item) -> str { i.name })
            if jid(p) in inside
        ];
        if not nxt {
            return [];
        }
        at = nxt[0];
    }
    loop = path[where[jid(at)]:];
    first = min(range(len(loop)), key=lambda (k: int) -> str { loop[k].name });
    loop = loop[first:] + loop[:first];
    return loop + [loop[0]];
}

impl all_loops -> list[list[Item]] {
    items = all_items();
    index: dict[str, int] = {};
    low: dict[str, int] = {};
    on_stack: set[str] = set();
    stack: list[Item] = [];
    groups: list[list[Item]] = [];
    counter = 0;
    for first in items {
        if jid(first) in index {
            continue;
        }
        work: list[tuple[Item, int]] = [(first, 0)];
        index[jid(first)] = counter;
        low[jid(first)] = counter;
        counter += 1;
        stack.append(first);
        on_stack.add(jid(first));
        while work {
            (at, k) = work[-1];
            near = prereqs(at);
            if k < len(near) {
                work[-1] = (at, k + 1);
                other = near[k];
                key = jid(other);
                if key not in index {
                    index[key] = counter;
                    low[key] = counter;
                    counter += 1;
                    stack.append(other);
                    on_stack.add(key);
                    work.append((other, 0));
                } elif key in on_stack {
                    low[jid(at)] = min(low[jid(at)], index[key]);
                }
                continue;
            }
            work.pop();
            if work {
                (up, _) = work[-1];
                low[jid(up)] = min(low[jid(up)], low[jid(at)]);
            }
            if low[jid(at)] == index[jid(at)] {
                group: list[Item] = [];
                forever {
                    top = stack.pop();
                    on_stack.discard(jid(top));
                    group.append(top);
                    if top is at {
                        break;
                    }
                }
                if len(group) > 1 or at in [at ->:WaitsFor:->] {
                    groups.append(group);
                }
            }
        }
    }
    loops = [find_loop(g) for g in groups];
    return sorted([l for l in loops if l], key=lambda (l: list[Item]) -> str { l[0].name });
}
