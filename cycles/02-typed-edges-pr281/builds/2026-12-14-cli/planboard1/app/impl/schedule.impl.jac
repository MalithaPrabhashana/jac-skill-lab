impl Calendar.postinit {
    self.first = weekdays_after(self.start, 0);
}

impl Calendar.day(n: int) -> date {
    try {
        d = weekdays_after(self.first, n);
        for h in sorted(self.holidays) {
            if h.weekday() < 5 and h >= self.first and h <= d {
                d = weekdays_after(d + timedelta(days=1), 0);
            }
        }
        return d;
    } except OverflowError {
        raise PlanError("the schedule runs past the last date there is");
    }
}

impl Slot.slack -> int {
    return self.late_start - self.early_start;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Slot.first_day(cal: Calendar) -> date {
    if self.length == 0 {
        return self.last_day(cal);
    }
    return cal.day(self.early_start);
}

impl Slot.last_day(cal: Calendar) -> date {
    return cal.day(max(self.early_end - 1, 0));
}

impl Timeline.finish -> date | None {
    if not self.slots {
        return None;
    }
    return self.calendar.day(max(self.end - 1, 0));
}

impl Timeline.slot_of(it: Item) -> Slot | None {
    for s in self.slots {
        if s.item is it {
            return s;
        }
    }
    return None;
}

impl weekdays_after(day: date, n: int) -> date {
    d = day;
    while d.weekday() >= 5 {
        d = d + timedelta(days=1);
    }
    weeks = n // 5;
    rest = n % 5;
    d = d + timedelta(days=7 * weeks);
    while rest > 0 {
        d = d + timedelta(days=1);
        if d.weekday() < 5 {
            rest -= 1;
        }
    }
    return d;
}

impl open_order(plan: Plan) -> list[Item] {
    cycles = loops(plan);
    if cycles {
        raise PlanError(
            "the plan cannot be scheduled while it has a loop: "
                + "; ".join([loop_text(c) for c in cycles]),
        );
    }
    waiting: dict[str, int] = {};
    pending: list[Item] = [];
    for it in plan.items() {
        if is_done(it) {
            continue;
        }
        waiting[jid(it)] = len([p for p in waits_for(it) if not is_done(p)]);
        if waiting[jid(it)] == 0 {
            pending.append(it);
        }
    }
    order: list[Item] = [];
    while pending {
        pending = by_name(pending);
        it = pending.pop(0);
        order.append(it);
        for later in waited_on_by(it) {
            k = jid(later);
            if k in waiting {
                waiting[k] -= 1;
                if waiting[k] == 0 {
                    pending.append(later);
                }
            }
        }
    }
    return order;
}

impl schedule(plan: Plan, extra: dict[str, int]) -> Timeline {
    line = Timeline(calendar=Calendar(start=plan.start, holidays=plan.holidays));
    order = open_order(plan);
    slots: dict[str, Slot] = {};
    for it in order {
        s = Slot(item=it, length=it.duration() + extra.get(it.name, 0));
        for prior in waits_for(it) {
            if jid(prior) in slots {
                e = wait_edge(it, prior);
                gap = e.gap if e is not None else 0;
                s.early_start = max(s.early_start, slots[jid(prior)].early_end + gap);
            }
        }
        s.early_end = s.early_start + s.length;
        slots[jid(it)] = s;
        line.slots.append(s);
        line.end = max(line.end, s.early_end);
    }
    for it in reversed(order) {
        s = slots[jid(it)];
        s.late_end = line.end;
        for later in waited_on_by(it) {
            if jid(later) in slots {
                e = wait_edge(later, it);
                gap = e.gap if e is not None else 0;
                s.late_end = min(s.late_end, slots[jid(later)].late_start - gap);
            }
        }
        s.late_start = s.late_end - s.length;
    }
    line.slots = sorted(
        line.slots,
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.early_start, s.early_end, s.item.name) },
    );
    return line;
}
