impl Slot.finish -> int {
    return self.early + self.days;
}

impl Slot.slack -> int {
    return self.late - self.early;
}

impl Slot.critical -> bool {
    return not is_done(self.item) and self.late == self.early;
}

impl Schedule.slot(it: Item) -> Slot {
    for s in self.slots {
        if s.item is it {
            return s;
        }
    }
    raise PlanError(f"'{it.name}' is not in the schedule");
}

impl Schedule.open_slots -> list[Slot] {
    found = [s for s in self.slots if not is_done(s.item)];
    return sorted(found, key=lambda (s: Slot) -> tuple[int, int] { (s.early, s.finish()) });
}

impl Schedule.finish_day -> date {
    return self.calendar.finish_of(0, self.finish);
}

impl calendar_of(proj: Project) -> Calendar {
    return Calendar(start=parse_day(proj.start), holidays={parse_day(h) for h in proj.holidays});
}

impl in_order(items: list[Item]) -> list[Item] {
    waiting: dict[str, int] = {jid(it): len(waits_on(it)) for it in items};
    order: list[Item] = [it for it in items if waiting[jid(it)] == 0];
    at = 0;
    while at < len(order) {
        for w in waited_by(order[at]) {
            later = source_of(w);
            waiting[jid(later)] -= 1;
            if waiting[jid(later)] == 0 {
                order.append(later);
            }
        }
        at += 1;
    }
    if len(order) < len(items) {
        found = loops();
        named = "; ".join([loop_text(x) for x in found]);
        raise PlanError(f"the plan has a loop, so it has no schedule: {named}");
    }
    return order;
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    order = in_order(all_items());
    slots: dict[str, Slot] = {};
    for it in order {
        s = Slot(item=it, days=0);
        slots[jid(it)] = s;
        if is_done(it) {
            continue;
        }
        s.days = it.duration() + extra.get(it.name, 0);
        for w in waits_on(it) {
            before = slots[jid(target_of(w))];
            s.early = max(s.early, before.finish() + w.gap);
        }
    }
    finish = max([s.finish() for s in slots.values()] + [0]);
    for it in reversed(order) {
        s = slots[jid(it)];
        if is_done(it) {
            continue;
        }
        latest = finish;
        for w in waited_by(it) {
            after = source_of(w);
            if not is_done(after) {
                latest = min(latest, slots[jid(after)].late - w.gap);
            }
        }
        s.late = latest - s.days;
    }
    return Schedule(
        slots=[slots[jid(it)] for it in order], finish=finish, calendar=calendar_of(project())
    );
}
