impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.off;
}

impl Calendar.day(i: int) -> date {
    if not self.days {
        d = self.first;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= i {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[i];
}

impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Schedule.first_date(slot: Slot) -> date {
    if slot.finish == slot.start {
        return self.last_date(slot);
    }
    return self.cal.day(slot.start);
}

impl Schedule.last_date(slot: Slot) -> date {
    return self.cal.day(max(slot.finish - 1, 0));
}

impl Schedule.finish_date -> date {
    return self.cal.day(max(self.end - 1, 0));
}

impl make_calendar(plan: Plan) -> Calendar {
    return Calendar(first=parse_date(plan.start), off=set(plan.holidays));
}

impl wait_order -> list[Item] {
    items = all_items();
    left: dict[str, int] = {jid(it): len(waits_of(it)) for it in items};
    order = [it for it in items if left[jid(it)] == 0];
    i = 0;
    while i < len(order) {
        for (w, _) in waiters_of(order[i]) {
            key = jid(w);
            left[key] -= 1;
            if left[key] == 0 {
                order.append(w);
            }
        }
        i += 1;
    }
    if len(order) < len(items) {
        loops = find_loops();
        named = loop_text(loops[0]) if loops else "some items wait for each other";
        raise PlanError(f"cannot schedule: the plan has a loop: {named}");
    }
    return order;
}

impl schedule_plan(plan: Plan, extra: dict[str, int]) -> Schedule {
    order = wait_order();
    start: dict[str, int] = {};
    finish: dict[str, int] = {};
    length: dict[str, int] = {};
    open_items: list[Item] = [];
    for it in order {
        key = jid(it);
        if is_done(it) {
            (start[key], finish[key], length[key]) = (0, 0, 0);
            continue;
        }
        open_items.append(it);
        s = max([finish[jid(on)] + e.gap for (on, e) in waits_of(it)] + [0]);
        length[key] = it.duration() + extra.get(it.name, 0);
        start[key] = s;
        finish[key] = s + length[key];
    }
    end = max([finish[jid(it)] for it in open_items] + [0]);
    latest: dict[str, int] = {};
    for it in reversed(open_items) {
        key = jid(it);
        ends = [
            latest[jid(w)] - length[jid(w)] - e.gap
            for (w, e) in waiters_of(it)
            if jid(w) in latest
        ];
        latest[key] = min(ends + [end]);
    }
    slots = [
        Slot(
            item=it,
            start=start[jid(it)],
            finish=finish[jid(it)],
            slack=latest[jid(it)] - finish[jid(it)],
        )
        for it in open_items
    ];
    slots.sort(key=lambda (sl: Slot) -> tuple[int, int] { (sl.start, sl.finish) });
    return Schedule(slots=slots, end=end, cal=make_calendar(plan));
}
