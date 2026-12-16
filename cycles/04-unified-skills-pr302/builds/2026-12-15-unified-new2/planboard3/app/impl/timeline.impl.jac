impl Timeline.start_day(slot: Slot) -> date {
    if slot.length == 0 {
        return self.finish_day(slot);
    }
    return self.calendar.day(slot.start);
}

impl Timeline.finish_day(slot: Slot) -> date {
    return self.calendar.day(max(slot.finish - 1, 0));
}

impl Timeline.end_day -> date {
    return self.calendar.day(max(self.end - 1, 0));
}

impl Timeline.critical -> list[Slot] {
    return [s for s in self.slots if s.slack == 0];
}

impl schedule(extra: dict[str, int]) -> Timeline {
    proj = project();
    if not proj.start {
        raise PlanError("the plan has no start date");
    }
    cycles = loops();
    if cycles {
        raise PlanError(
            f"the plan has a loop, {loop_text(cycles[0])} (each waits for the next), so it has no "
            f"schedule: run `planboard check`",
        );
    }
    calendar = Calendar(start=parse_date(proj.start), holidays=set(proj.holidays));
    slots: dict[str, Slot] = {};
    for item in items() {
        if is_open(item) {
            slots[jid(item)] = Slot(
                item=item, length=max(duration_of(item) + extra.get(item.name, 0), 0)
            );
        }
    }
    waiting: dict[str, int] = {};
    for (key, slot) in slots.items() {
        waiting[key] = len([p for p in [slot.item ->:WaitsFor:->] if jid(p) in slots]);
    }
    order: list[Slot] = [slot for (key, slot) in slots.items() if waiting[key] == 0];
    i = 0;
    while i < len(order) {
        slot = order[i];
        i += 1;
        slot.finish = slot.start + slot.length;
        for link in waited_by(slot.item) {
            after = jid(wait_source(link));
            if after not in slots {
                continue;
            }
            later = slots[after];
            later.start = max(later.start, slot.finish + link.gap);
            waiting[after] -= 1;
            if waiting[after] == 0 {
                order.append(later);
            }
        }
    }
    end = max([s.finish for s in order], default=0);
    latest: dict[str, int] = {};
    for slot in reversed(order) {
        late_finish = end;
        for link in waited_by(slot.item) {
            after = jid(wait_source(link));
            if after in latest {
                late_finish = min(late_finish, latest[after] - link.gap);
            }
        }
        latest[jid(slot.item)] = late_finish - slot.length;
        slot.slack = latest[jid(slot.item)] - slot.start;
    }
    ordered = sorted(order, key=lambda (s: Slot) -> tuple[int, int] { (s.start, s.finish) });
    return Timeline(calendar=calendar, slots=ordered, end=end);
}
