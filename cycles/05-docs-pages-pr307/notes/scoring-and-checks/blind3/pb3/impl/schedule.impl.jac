impl Calendar.postinit {
    self.cursor = self.first;
}

impl Calendar.day(i: int) -> date {
    while len(self.days) <= i {
        if self.cursor.weekday() < 5 and self.cursor.isoformat() not in self.holidays {
            self.days.append(self.cursor);
        }
        self.cursor = self.cursor + timedelta(days=1);
    }
    return self.days[i];
}

impl make_calendar(proj: Project) -> Calendar {
    try {
        first = date.fromisoformat(proj.start);
    } except ValueError {
        raise PlanError(
            f"the plan's start date '{proj.start}' is not a date: write it as YYYY-MM-DD"
        );
    }
    return Calendar(first=first, holidays=set(proj.holidays));
}

impl open_order(slots: dict[str, Slot]) -> list[Slot] {
    waiting: dict[str, int] = {};
    for (key, s) in slots.items() {
        waiting[key] = len([on for on in [s.item ->:WaitsFor:->] if jid(on) in slots]);
    }
    order: list[Slot] = [];
    free = sorted(
        [k for k in slots if waiting[k] == 0], key=lambda (k: str) -> str { slots[k].item.name }
    );
    while free {
        key = free.pop(0);
        order.append(slots[key]);
        for w in [slots[key].item <-:WaitsFor:<-] {
            if jid(w) in slots {
                waiting[jid(w)] -= 1;
                if waiting[jid(w)] == 0 {
                    free.append(jid(w));
                }
            }
        }
    }
    if len(order) < len(slots) {
        cycle = find_loop();
        raise PlanError(
            "the plan has a loop, so it has no schedule: "
                + loop_text(cycle)
                + " (run `planboard check`)",
        );
    }
    return order;
}

impl plan_schedule(extra: dict[str, int]) -> Schedule {
    sched = Schedule(calendar=make_calendar(the_project()));
    slots: dict[str, Slot] = {};
    for it in all_items() {
        if not is_done(it) {
            slots[jid(it)] = Slot(item=it, length=duration_of(it) + extra.get(it.name, 0));
        }
    }
    order = open_order(slots);
    for s in order {
        for (on, e) in waits_of(s.item) {
            ready = slots[jid(on)].finish if jid(on) in slots else 0;
            s.start = max(s.start, ready + e.gap);
        }
        s.finish = s.start + s.length;
        sched.finish = max(sched.finish, s.finish);
    }
    late: dict[str, int] = {};
    for s in reversed(order) {
        latest = sched.finish;
        for (w, e) in waiters_of(s.item) {
            if jid(w) in late {
                latest = min(latest, late[jid(w)] - e.gap);
            }
        }
        late[jid(s.item)] = latest - s.length;
        s.slack = late[jid(s.item)] - s.start;
    }
    sched.slots = sorted(
        order, key=lambda (s: Slot) -> tuple[int, int, str] { (s.start, s.finish, s.item.name) }
    );
    return sched;
}

impl start_date(sched: Schedule, s: Slot) -> date {
    if s.length == 0 {
        return finish_date(sched, s);
    }
    return sched.calendar.day(s.start);
}

impl finish_date(sched: Schedule, s: Slot) -> date {
    return sched.calendar.day(max(s.finish - 1, 0));
}

impl end_date(sched: Schedule) -> date {
    return sched.calendar.day(max(sched.finish - 1, 0));
}

impl slot_of(sched: Schedule, called: str) -> Slot | None {
    for s in sched.slots {
        if s.item.name == called {
            return s;
        }
    }
    return None;
}
