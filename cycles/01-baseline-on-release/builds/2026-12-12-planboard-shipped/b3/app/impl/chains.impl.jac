impl Forward.start with Plan entry {
    for item in here.items() {
        self.unmet[jid(item)] = len([item ->:Waits:->]);
    }
    visit [i for i in here.items() if self.unmet[jid(i)] == 0];
}

impl Forward.arrive with Item entry {
    self.order.append(here);
    for later in [<-:Waits:<-] {
        self.unmet[jid(later)] -= 1;
        if self.unmet[jid(later)] == 0 {
            visit later;
        }
    }
}

impl Settle.settle with Milestone entry {
    here.done = all(earlier.done for earlier in [->:Waits:->]);
}

impl Reach.start with entry {
    self.steps[jid(here)] = 0;
}

impl Reach.arrive with Item entry {
    away = self.steps[jid(here)];
    if away > 0 {
        report Reached(item=here, steps=away);
    }
    for item in self.ahead(here) {
        if not item.done and jid(item) not in self.steps {
            self.steps[jid(item)] = away + 1;
            visit item;
        }
    }
}

impl BlockedBy.ahead(at: Item) -> list[Item] {
    return [at ->:Waits:->];
}

impl Impact.ahead(at: Item) -> list[Item] {
    return [at <-:Waits:<-];
}

impl Unowned.look with Item entry {
    if self.steps[jid(here)] > 0 and here.unowned() {
        self.found = Reached(item=here, steps=self.steps[jid(here)]);
        disengage;
    }
}

impl ready(plan: Plan) -> list[Item] {
    return [
        i
        for i in plan.items()
        if not i.done and all(earlier.done for earlier in [i ->:Waits:->])
    ];
}

impl Route.start with entry {
    self.came[jid(here)] = here;
}

impl Route.look with Item entry {
    for item in [->:Waits:->] {
        if jid(item) in self.came {
            continue;
        }
        self.came[jid(item)] = here;
        if item is self.goal {
            self.trace();
            disengage;
        }
        visit item;
    }
}

impl Route.trace {
    step = self.goal;
    self.path = [step];
    while self.came[jid(step)] is not step {
        step = self.came[jid(step)];
        self.path.append(step);
    }
    self.path.reverse();
}

impl loop_text(items: list[Item]) -> str {
    return " waits for ".join([f"'{i.name}'" for i in items]);
}

impl closed_by(item: Item, other: Item) -> list[Item] {
    if item is other {
        return [item, item];
    }
    path = (other spawn Route(goal=item)).path;
    return [item] + path if path else [];
}

impl loops(plan: Plan) -> list[list[Item]] {
    walk = plan spawn Forward();
    stuck = [i for i in plan.items() if walk.unmet[jid(i)] > 0];
    named: set[tuple[str, str]] = set();
    found: list[list[Item]] = [];
    for item in stuck {
        for other in [item ->:Waits:->] {
            if walk.unmet[jid(other)] == 0 or (jid(item), jid(other)) in named {
                continue;
            }
            around = closed_by(item, other);
            if around {
                found.append(around);
                for at in range(len(around) - 1) {
                    named.add((jid(around[at]), jid(around[at + 1])));
                }
            }
        }
    }
    return found;
}
