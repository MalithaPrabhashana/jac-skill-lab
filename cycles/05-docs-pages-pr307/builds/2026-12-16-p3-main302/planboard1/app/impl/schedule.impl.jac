impl Calendar.day(i: int) -> date {
    while len(self.days) <= i {
        d = self.first if not self.days else self.days[-1] + timedelta(days=1);
        while d.weekday() >= 5 or d.isoformat() in self.holidays {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[i];
}

impl Slot.slack -> int {
    return self.late_start - self.early_start;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Schedule.start_date(s: Slot) -> date {
    if s.days == 0 {
        return self.cal.day(max(s.early_start - 1, 0));
    }
    return self.cal.day(s.early_start);
}

impl Schedule.finish_date(s: Slot) -> date {
    return self.cal.day(max(s.early_finish - 1, 0));
}

impl Schedule.end_date -> date | None {
    if self.finish == 0 {
        return None;
    }
    return self.cal.day(self.finish - 1);
}

impl make_calendar -> Calendar {
    p = project();
    return Calendar(first=parse_day(p.start), holidays=set(p.holidays));
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    loops = find_loops();
    if loops {
        raise PlanError(f"the plan has a loop, so it has no schedule: {loop_text(loops[0])}");
    }
    cal = make_calendar();
    open_items = [it for it in items() if not is_done(it)];
    slots: dict[str, Slot] = {};
    for it in open_items {
        slots[jid(it)] = Slot(it=it, days=duration(it) + extra.get(it.name, 0));
    }
    order = topo_order(open_items);
    for it in order {
        s = slots[jid(it)];
        for w in waits_of(it) {
            if jid(w.other) in slots {
                s.early_start = max(s.early_start, slots[jid(w.other)].early_finish + w.gap);
            }
        }
        s.early_finish = s.early_start + s.days;
    }
    finish = max([s.early_finish for s in slots.values()], default=0);
    for it in reversed(order) {
        s = slots[jid(it)];
        s.late_finish = finish;
        for w in waited_on_by(it) {
            if jid(w.other) in slots {
                s.late_finish = min(s.late_finish, slots[jid(w.other)].late_start - w.gap);
            }
        }
        s.late_start = s.late_finish - s.days;
    }
    ordered = [slots[jid(it)] for it in order];
    ordered.sort(key=lambda (s: Slot) -> int { s.early_start });
    return Schedule(cal=cal, slots=ordered, finish=finish);
}

impl topo_order(open_items: list[Item]) -> list[Item] {
    waiting: dict[str, int] = {};
    for it in open_items {
        waiting[jid(it)] = 0;
    }
    for it in open_items {
        for w in waits_of(it) {
            if jid(w.other) in waiting {
                waiting[jid(it)] += 1;
            }
        }
    }
    queue = [it for it in open_items if waiting[jid(it)] == 0];
    order: list[Item] = [];
    i = 0;
    while i < len(queue) {
        it = queue[i];
        i += 1;
        order.append(it);
        for w in waited_on_by(it) {
            k = jid(w.other);
            if k in waiting {
                waiting[k] -= 1;
                if waiting[k] == 0 {
                    queue.append(w.other);
                }
            }
        }
    }
    if len(order) != len(open_items) {
        raise PlanError("the plan has a loop, so it has no schedule; see planboard check");
    }
    return order;
}

impl parse_slip(spec: str) -> tuple[Item, int] {
    (called, plus, more) = spec.rpartition("+");
    if not plus or not called {
        raise PlanError(f"'{spec}' is not ITEM+N, as in foundation+3");
    }
    n = 0;
    try {
        n = int(more);
    } except ValueError {
        raise PlanError(f"'{spec}' is not ITEM+N: '{more}' is not a whole number of working days");
    }
    if n < 1 {
        raise PlanError(f"'{spec}': N is the number of extra working days, 1 or more");
    }
    it = find_item(called);
    if is_done(it) {
        raise PlanError(f"{it.name} is done, so it cannot slip");
    }
    return (it, n);
}
