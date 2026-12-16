impl Slot.finish -> int {
    return self.early + self.length;
}

impl Slot.slack -> int {
    return self.late - self.early;
}

impl Slot.critical -> bool {
    return self.late == self.early;
}

impl Schedule.slot_of(name: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == name {
            return s;
        }
    }
    return None;
}

impl open_order(items: list[Item]) -> list[Item] {
    open_keys = {jid(i) for i in items};
    waiting: dict[str, int] = {};
    for item in items {
        waiting[jid(item)] = len([p for p in prereqs(item) if jid(p) in open_keys]);
    }
    order: list[Item] = [];
    free = sorted(
        [i for i in items if waiting[jid(i)] == 0], key=lambda (i: Item) -> str { i.name }
    );
    while free {
        item = free.pop(0);
        order.append(item);
        for d in dependents(item) {
            key = jid(d);
            if key in open_keys {
                waiting[key] -= 1;
                if waiting[key] == 0 {
                    free.append(d);
                }
            }
        }
    }
    if len(order) < len(items) {
        placed = {jid(i) for i in order};
        stuck = [i for i in items if jid(i) not in placed];
        loop = find_loop(stuck);
        raise PlanError(
            "the plan has a loop, so it has no schedule: "
                + " -> ".join([i.name for i in loop])
                + "; `planboard check` lists every problem",
        );
    }
    return order;
}

impl plan_schedule(extra: dict[str, int]) -> Schedule {
    items = [i for i in all_items() if not is_done(i)];
    order = open_order(items);
    slots: dict[str, Slot] = {};
    for item in order {
        s = Slot(item=item, length=item.duration() + extra.get(item.name, 0));
        for w in waits_of(item) {
            key = jid(w.other);
            if key in slots {
                s.early = max(s.early, slots[key].finish() + w.gap);
            }
        }
        slots[jid(item)] = s;
    }
    sched = Schedule();
    for s in slots.values() {
        sched.end = max(sched.end, s.finish());
    }
    for item in reversed(order) {
        s = slots[jid(item)];
        latest_finish = sched.end;
        for w in waited_by(item) {
            key = jid(w.other);
            if key in slots {
                latest_finish = min(latest_finish, slots[key].late - w.gap);
            }
        }
        s.late = latest_finish - s.length;
    }
    sched.slots = sorted(
        list(slots.values()),
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.early, s.finish(), s.item.name) },
    );
    return sched;
}
