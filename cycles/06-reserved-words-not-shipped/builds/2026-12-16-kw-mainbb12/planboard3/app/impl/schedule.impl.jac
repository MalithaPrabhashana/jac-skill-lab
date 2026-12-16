impl Schedule.slot(name: str) -> Slot | None {
    for sl in self.slots {
        if sl.item.name == name {
            return sl;
        }
    }
    return None;
}

impl open_links(links: list[Link]) -> list[Link] {
    return [l for l in links if not is_done(l.other)];
}

impl plan_schedule(extra: dict[str, int]) -> Schedule {
    slots: dict[str, Slot] = {};
    for it in all_items() {
        if not is_done(it) {
            slots[it.name] = Slot(item=it, length=it.duration() + extra.get(it.name, 0));
        }
    }
    waiting: dict[str, int] = {};
    for sl in slots.values() {
        waiting[sl.item.name] = len(open_links(waits_for(sl.item)));
    }
    order: list[Slot] = [];
    queue = [sl for sl in slots.values() if waiting[sl.item.name] == 0];
    while queue {
        sl = queue.pop(0);
        order.append(sl);
        for l in open_links(waited_on_by(sl.item)) {
            waiting[l.other.name] -= 1;
            if waiting[l.other.name] == 0 {
                queue.append(slots[l.other.name]);
            }
        }
    }
    if len(order) < len(slots) {
        loops = find_loops();
        named = "; ".join([loop_text(c) for c in loops]) if loops else "a loop of waits";
        raise PlanError(f"the plan has a loop, so it has no schedule: {named}");
    }
    sched = Schedule();
    for sl in order {
        for l in open_links(waits_for(sl.item)) {
            sl.early = max(sl.early, slots[l.other.name].finish + l.gap);
        }
        sl.finish = sl.early + sl.length;
        sched.end = max(sched.end, sl.finish);
    }
    for sl in reversed(order) {
        latest_finish = sched.end;
        for l in open_links(waited_on_by(sl.item)) {
            latest_finish = min(latest_finish, slots[l.other.name].late - l.gap);
        }
        sl.late = latest_finish - sl.length;
        sl.slack = sl.late - sl.early;
    }
    sched.slots = sorted(order, key=lambda (s: Slot) -> tuple[int, int] { (s.early, s.item.seq) });
    return sched;
}
