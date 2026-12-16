impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(n: int) -> date {
    while len(self.days) <= n {
        d = self.start if not self.days else self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[n];
}

impl Slot.slack -> int {
    return self.latest_end - self.end;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Schedule.start_date(s: Slot) -> date {
    if s.length == 0 {
        return self.end_date(s);
    }
    return self.calendar.day(s.first);
}

impl Schedule.end_date(s: Slot) -> date {
    if s.end == 0 {
        return self.calendar.day(0);
    }
    return self.calendar.day(s.end - 1);
}

impl Schedule.finish_date -> date {
    if self.finish == 0 {
        return self.calendar.day(0);
    }
    return self.calendar.day(self.finish - 1);
}

impl Schedule.slot_of(it: Item) -> Slot | None {
    for s in self.slots {
        if s.item is it {
            return s;
        }
    }
    return None;
}

impl make_calendar -> Calendar {
    plan = the_plan();
    return Calendar(
        start=date.fromisoformat(plan.start),
        holidays={date.fromisoformat(h) for h in plan.holidays},
    );
}

impl topo_order -> list[Item] {
    all_items = items();
    pending: dict[str, int] = {};
    order: list[Item] = [];
    for it in all_items {
        pending[jid(it)] = len(waits_for(it));
        if pending[jid(it)] == 0 {
            order.append(it);
        }
    }
    at = 0;
    while at < len(order) {
        cur = order[at];
        at += 1;
        for later in waited_by(cur) {
            pending[jid(later)] -= 1;
            if pending[jid(later)] == 0 {
                order.append(later);
            }
        }
    }
    if len(order) < len(all_items) {
        loops = find_loops();
        named = loop_text(loops[0]) if loops else "among the items that wait on each other";
        raise PlanError(
            f"the plan has a loop, so it has no schedule: {named} (each waits for the next). "
            f"`planboard check` lists every problem",
        );
    }
    return order;
}

impl build_schedule(extra: dict[str, int]) -> Schedule {
    order = topo_order();
    sched = Schedule(calendar=make_calendar());
    ends: dict[str, int] = {};
    slots: dict[str, Slot] = {};
    for it in order {
        if is_done(it) {
            ends[jid(it)] = 0;
            continue;
        }
        first = 0;
        for before in waits_for(it) {
            e = wait_on(it, before);
            gap = e.gap if e is not None else 0;
            first = max(first, ends[jid(before)] + gap);
        }
        length = max(it.length() + extra.get(it.name, 0), 0);
        s = Slot(item=it, first=first, end=first + length, length=length);
        ends[jid(it)] = s.end;
        slots[jid(it)] = s;
        sched.slots.append(s);
        sched.finish = max(sched.finish, s.end);
    }
    for it in reversed(order) {
        if jid(it) not in slots {
            continue;
        }
        s = slots[jid(it)];
        latest = sched.finish;
        for later in waited_by(it) {
            if jid(later) not in slots {
                continue;
            }
            ls = slots[jid(later)];
            e = wait_on(later, it);
            gap = e.gap if e is not None else 0;
            latest = min(latest, ls.latest_end - ls.length - gap);
        }
        s.latest_end = latest;
    }
    place: dict[str, int] = {};
    for (i, it) in enumerate(order) {
        place[jid(it)] = i;
    }
    sched.slots.sort(key=lambda (s: Slot) -> tuple[int, int] { (s.first, place[jid(s.item)]) });
    return sched;
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
