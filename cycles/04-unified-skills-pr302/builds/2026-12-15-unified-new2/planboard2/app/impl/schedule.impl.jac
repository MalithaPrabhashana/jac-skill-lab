impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Timeline.slot_of(called: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == called {
            return s;
        }
    }
    return None;
}

impl open_order(items: list[Item]) -> list[Item] {
    keys = set([jid(i) for i in items]);
    waiting: dict[str, int] = {};
    for i in items {
        waiting[jid(i)] = len([b for b in [i ->:WaitsFor:->] if jid(b) in keys]);
    }
    free = sorted([i for i in items if waiting[jid(i)] == 0], key=name_of_item);
    order: list[Item] = [];
    while free {
        at = free.pop(0);
        order.append(at);
        later: list[Item] = [];
        for after in [at <-:WaitsFor:<-] {
            if jid(after) not in keys {
                continue;
            }
            waiting[jid(after)] -= 1;
            if waiting[jid(after)] == 0 {
                later.append(after);
            }
        }
        free = sorted(free + later, key=name_of_item);
    }
    if len(order) < len(items) {
        loops = find_loops();
        if loops {
            raise PlanError(
                f"the plan has a loop, so it cannot be scheduled: {loop_text(loops[0])}"
            );
        }
        raise PlanError("the plan has a loop, so it cannot be scheduled");
    }
    return order;
}

impl build_timeline(longer: str = "", extra: int = 0) -> Timeline {
    items = [i for i in all_items() if not is_done(i)];
    order = open_order(items);
    keys = set([jid(i) for i in items]);
    slots: dict[str, Slot] = {};
    for item in order {
        days = duration_of(item) + (extra if item.name == longer else 0);
        start = 0;
        for link in [edge item ->:WaitsFor:->] {
            before = wait_target(link);
            if jid(before) in keys {
                start = max(start, slots[jid(before)].end + link.gap);
            }
        }
        slots[jid(item)] = Slot(item=item, days=days, start=start, end=start + days);
    }
    finish = max([s.end for s in slots.values()], default=0);
    for item in reversed(order) {
        here_slot = slots[jid(item)];
        latest_end = finish;
        for link in [edge item <-:WaitsFor:<-] {
            after = wait_source(link);
            if jid(after) in keys {
                after_slot = slots[jid(after)];
                latest_end = min(latest_end, after_slot.start + after_slot.slack - link.gap);
            }
        }
        here_slot.slack = latest_end - here_slot.end;
    }
    ordered = sorted(
        [slots[jid(i)] for i in order],
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.start, s.end, s.item.name) },
    );
    return Timeline(slots=ordered, end=finish);
}
