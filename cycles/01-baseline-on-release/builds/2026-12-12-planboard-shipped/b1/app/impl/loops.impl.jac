impl Loop.tell -> str {
    return " waits for ".join([i.name for i in self.items]);
}

impl Route.step with Item entry {
    if here is self.goal {
        self.path = [here];
        while jid(self.path[0]) in self.came {
            self.path.insert(0, self.came[jid(self.path[0])]);
        }
        disengage;
    }
    for other in [->:Waits:->] {
        if jid(other) not in self.came and other is not self.origin {
            self.came[jid(other)] = here;
            visit other;
        }
    }
}

impl Peel.before(item: Item) -> list[Item] {
    return [item <-:Waits:<-] if self.backward else [item ->:Waits:->];
}

impl Peel.after(item: Item) -> list[Item] {
    return [item ->:Waits:->] if self.backward else [item <-:Waits:<-];
}

impl Peel.begin with Plan entry {
    for item in here.items() {
        self.left[jid(item)] = len(self.before(item));
        if self.left[jid(item)] == 0 {
            visit item;
        }
    }
}

impl Peel.peel with Item entry {
    del self.left[jid(here)];
    for item in self.after(here) {
        self.left[jid(item)] -= 1;
        if self.left[jid(item)] == 0 {
            visit item;
        }
    }
}

impl loop_through(item: Item, other: Item) -> Loop | None {
    route = other spawn Route(origin=other, goal=item);
    return Loop(items=[item] + route.path) if route.path else None;
}

impl loops_in(plan: Plan) -> list[Loop] {
    ahead = (plan spawn Peel(backward=False)).left;
    behind = (plan spawn Peel(backward=True)).left;
    loops: list[Loop] = [];
    told: set[tuple[str, str]] = set();
    for item in plan.items() {
        if jid(item) not in ahead or jid(item) not in behind {
            continue;
        }
        for other in [item ->:Waits:->] {
            if (jid(item), jid(other)) in told {
                continue;
            }
            loop = loop_through(item, other);
            if loop is not None {
                loops.append(loop);
                for (a, b) in zip(loop.items, loop.items[1:]) {
                    told.add((jid(a), jid(b)));
                }
            }
        }
    }
    return loops;
}

impl add_wait(item: Item, other: Item, gap: int = 0, reason: str = "") {
    if [item ->:Waits:-> other] {
        raise PlanError(f"'{item.name}' already waits for '{other.name}'");
    }
    loop = loop_through(item, other);
    if loop is not None {
        raise PlanError(f"that would make a loop: {loop.tell()}");
    }
    item +>:Waits(gap=gap, reason=reason):+> other;
}
