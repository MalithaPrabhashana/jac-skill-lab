impl Calendar.day(n: int) -> date {
    try {
        while len(self.days) <= n {
            if self.next_day.weekday() < 5 and self.next_day not in self.holidays {
                self.days.append(self.next_day);
            }
            self.next_day += timedelta(days=1);
        }
    } except OverflowError {
        raise PlanError("the schedule runs past the year 9999");
    }
    return self.days[n];
}

impl Schedule.first_day(slot: Slot) -> date {
    return self.calendar.day(slot.start) if slot.finish > slot.start else self.last_day(slot);
}

impl Schedule.last_day(slot: Slot) -> date {
    return self.calendar.day(max(slot.finish - 1, 0));
}

impl Schedule.finish_day -> date {
    return self.calendar.day(max(self.finish - 1, 0));
}

impl place(order: list[Item], late: Item | None, extra: int) -> dict[str, Slot] {
    slots: dict[str, Slot] = {};
    for item in order {
        start = 0;
        for w in [edge item ->:Waits:->] {
            needed = w.needed();
            if needed.done or not item.done {
                start = max(start, slots[jid(needed)].finish + w.gap);
            }
        }
        days = item.days() + (extra if item is late else 0);
        slots[jid(item)] = Slot(item=item, start=start, finish=start + days);
    }
    return slots;
}

impl measure_room(order: list[Item], slots: dict[str, Slot], finish: int) {
    latest: dict[str, int] = {};
    for item in reversed(order) {
        slot = slots[jid(item)];
        end = finish;
        for w in [edge item <-:Waits:<-] {
            waiter = w.waiter();
            if not waiter.done {
                end = min(end, latest[jid(waiter)] - w.gap);
            }
        }
        latest[jid(item)] = end - (slot.finish - slot.start);
        slot.room = latest[jid(item)] - slot.start;
    }
}

impl make_schedule(plan: Plan, late: Item | None = None, extra: int = 0) -> Schedule {
    if late is not None and late.done {
        raise PlanError(f'"{late.name}" is done: it cannot take longer');
    }
    order = in_order(plan);
    placed = place(order, late, extra);
    open_items = [item for item in order if not item.done];
    slots = [placed[jid(item)] for item in open_items];
    finish = max([slot.finish for slot in slots]) if slots else 0;
    measure_room(open_items, placed, finish);
    slots.sort(key=lambda (slot: Slot) -> tuple[int, int] { (slot.start, slot.finish) });
    return Schedule(
        calendar=Calendar(holidays=set(plan.holidays), next_day=plan.start),
        slots=slots,
        finish=finish,
    );
}
