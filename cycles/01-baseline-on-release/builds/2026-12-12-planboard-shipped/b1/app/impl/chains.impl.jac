impl Chain.follow with Item entry {
    if here.done {
        return;
    }
    away = self.steps.setdefault(jid(here), 0);
    if away > 0 {
        report Link(item=here, steps=away);
    }
    for item in self.onward(here) {
        if jid(item) not in self.steps {
            self.steps[jid(item)] = away + 1;
            visit item;
        }
    }
}

impl Blockers.onward(item: Item) -> list[Item] {
    return item.holdups();
}

impl Impact.onward(item: Item) -> list[Item] {
    return [item <-:Waits:<-][?:Item, done == False];
}

impl Unowned.judge with Task entry {
    away = self.steps.get(jid(here), 0);
    if away > 0 and here.lead() is None {
        self.found = Link(item=here, steps=away);
        disengage;
    }
}

impl blockers(item: Item) -> list[Link] {
    return (item spawn Blockers()).reports;
}

impl impact(item: Item) -> list[Link] {
    return (item spawn Impact()).reports;
}

impl unowned(item: Item) -> Link | None {
    return (item spawn Unowned()).found;
}

impl ready(plan: Plan) -> list[Item] {
    return [i for i in plan.items() if not i.done and not i.holdups()];
}
