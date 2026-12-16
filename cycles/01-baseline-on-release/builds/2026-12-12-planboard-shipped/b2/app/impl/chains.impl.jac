impl Release.open_plan with Plan entry {
    for item in here.items() {
        self.left[jid(item)] = len([item ->:Waits:->]);
        if self.left[jid(item)] == 0 {
            visit item;
        }
    }
}

impl Release.release with Item entry {
    self.order.append(here);
    for waiter in [<-:Waits:<-] {
        self.left[jid(waiter)] -= 1;
        if self.left[jid(waiter)] == 0 {
            visit waiter;
        }
    }
}

impl in_order(plan: Plan) -> list[Item] {
    return (plan spawn Release()).order;
}

impl settle(plan: Plan) -> list[Milestone] {
    reached: list[Milestone] = [];
    for milestone in plan.items()[?:Milestone, done == True] {
        milestone.done = False;
    }
    for milestone in in_order(plan)[?:Milestone] {
        milestone.done = all([needed.done for needed in [milestone ->:Waits:->]]);
        if milestone.done {
            reached.append(milestone);
        }
    }
    return reached;
}

impl Chain.onward(at: Item, near: list[Item]) -> list[Item] {
    away = self.away.setdefault(jid(at), 0) + 1;
    fresh = [item for item in near if not item.done and jid(item) not in self.away];
    for item in fresh {
        self.away[jid(item)] = away;
        self.found.append(Step(item=item, away=away));
    }
    return fresh;
}

impl BlockedBy.back with Item entry {
    visit self.onward(here, [->:Waits:->]);
}

impl Impact.ahead with Item entry {
    visit self.onward(here, [<-:Waits:<-]);
}

impl Unowned.look with Task entry {
    away = self.away.get(jid(here), 0);
    if away > 0 and not [<-:Leads:<-] {
        self.nearest = Step(item=here, away=away);
        disengage;
    }
}

impl Unowned.back with Item entry {
    visit self.onward(here, [->:Waits:->]);
}

impl blocked_by(item: Item) -> list[Step] {
    return [] if item.done else (item spawn BlockedBy()).found;
}

impl impact(item: Item) -> list[Step] {
    return [] if item.done else (item spawn Impact()).found;
}

impl unowned(item: Item) -> Step | None {
    return None if item.done else (item spawn Unowned()).nearest;
}

impl ready(plan: Plan) -> list[Item] {
    return [
        item
        for item in plan.items()
        if not item.done and all([needed.done for needed in [item ->:Waits:->]])
    ];
}

impl Route.look with Item entry {
    for needed in [->:Waits:->] {
        if needed is self.goal {
            self.trace(here);
            disengage;
        }
        if jid(needed) not in self.came {
            self.came[jid(needed)] = here;
            visit needed;
        }
    }
}

impl Route.trace(last: Item) {
    self.path = [last];
    self.came.pop(self.start, None);
    while jid(self.path[-1]) in self.came {
        self.path.append(self.came[jid(self.path[-1])]);
    }
    self.path.reverse();
}

impl loop_through(item: Item, needed: Item) -> list[Item] {
    if item is needed {
        return [item];
    }
    path = (needed spawn Route(goal=item, start=jid(needed))).path;
    return [item] + path if path else [];
}

impl loop_text(loop: list[Item]) -> str {
    return f'"{loop[0].name}" waits for '
        + ", which waits for ".join([f'"{item.name}"' for item in loop[1:] + loop[:1]]);
}

impl knots(items: list[Item]) -> dict[str, int] {
    inside = {jid(item) for item in items};
    seen: set[str] = set();
    finished: list[Item] = [];
    for first in items {
        stack: list[tuple[Item, bool]] = [(first, False)];
        while stack {
            (item, leaving) = stack.pop();
            if leaving {
                finished.append(item);
            } elif jid(item) not in seen {
                seen.add(jid(item));
                stack.append((item, True));
                stack.extend([(n, False) for n in [item ->:Waits:->] if jid(n) in inside]);
            }
        }
    }
    knot: dict[str, int] = {};
    for (number, first) in enumerate(reversed(finished)) {
        reach = [first];
        while reach {
            item = reach.pop();
            if jid(item) not in knot {
                knot[jid(item)] = number;
                reach.extend([w for w in [item <-:Waits:<-] if jid(w) in inside]);
            }
        }
    }
    return knot;
}

impl find_loops(plan: Plan, most: int) -> list[list[Item]] {
    free = {jid(item) for item in in_order(plan)};
    stuck = [item for item in plan.items() if jid(item) not in free];
    knot = knots(stuck);
    told: set[tuple[str, str]] = set();
    loops: list[list[Item]] = [];
    for item in stuck {
        for needed in [item ->:Waits:->] {
            if jid(needed) in free
                or knot[jid(item)] != knot[jid(needed)]
                or (jid(item), jid(needed)) in told
            {
                continue;
            }
            if len(loops) == most {
                return loops;
            }
            loop = loop_through(item, needed);
            loops.append(loop);
            for (at, each) in enumerate(loop) {
                told.add((jid(each), jid(loop[(at + 1) % len(loop)])));
            }
        }
    }
    return loops;
}
