impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(i: int) -> date {
    while len(self.days) <= i {
        nxt = self.days[-1] + timedelta(days=1) if self.days else self.first;
        while not self.is_working(nxt) {
            nxt = nxt + timedelta(days=1);
        }
        self.days.append(nxt);
    }
    return self.days[i];
}

impl Slot.slack -> int {
    return self.ls - self.es;
}

impl Slot.critical -> bool {
    return self.ls == self.es;
}

impl Schedule.starts(s: Slot) -> date {
    if s.length == 0 {
        return self.cal.day(max(s.es - 1, 0));
    }
    return self.cal.day(s.es);
}

impl Schedule.finishes(s: Slot) -> date {
    if s.length == 0 {
        return self.cal.day(max(s.es - 1, 0));
    }
    return self.cal.day(s.ef - 1);
}

impl Schedule.finish -> date {
    return self.cal.day(max(self.end - 1, 0));
}

impl Schedule.slot_of(it: Item) -> Slot | None {
    for s in self.slots {
        if s.item == it {
            return s;
        }
    }
    return None;
}

impl calendar -> Calendar {
    pr = project();
    return Calendar(first=parse_day(pr.start), holidays={parse_day(h) for h in pr.holidays});
}

impl gap_between(waiter: Item, on: Item) -> int {
    link = wait_link(waiter, on);
    return 0 if link is None else link.gap;
}

impl open_order(open_items: list[Item]) -> list[Item] {
    keys = {jid(it) for it in open_items};
    pending: dict[str, int] = {};
    for it in open_items {
        pending[jid(it)] = len([d for d in waits_on(it) if jid(d) in keys]);
    }
    order: list[Item] = [it for it in open_items if pending[jid(it)] == 0];
    i = 0;
    while i < len(order) {
        for w in waited_by(order[i]) {
            key = jid(w);
            if key in pending {
                pending[key] -= 1;
                if pending[key] == 0 {
                    order.append(w);
                }
            }
        }
        i += 1;
    }
    return order;
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    loops = find_loops();
    if loops {
        raise PlanError(
            "cannot schedule a plan with a loop: " + "; ".join([loop_text(c) for c in loops])
        );
    }
    sched = Schedule(cal=calendar());
    open_items = [it for it in items() if is_open(it)];
    order = open_order(open_items);
    by_key: dict[str, Slot] = {};
    for it in order {
        s = Slot(item=it, length=it.duration() + extra.get(it.name, 0));
        for dep in waits_on(it) {
            gap = gap_between(it, dep);
            ready_at = gap;
            if jid(dep) in by_key {
                ready_at = by_key[jid(dep)].ef + gap;
            }
            s.es = max(s.es, ready_at);
        }
        s.ef = s.es + s.length;
        sched.end = max(sched.end, s.ef);
        by_key[jid(it)] = s;
        sched.slots.append(s);
    }
    for it in reversed(order) {
        s = by_key[jid(it)];
        s.lf = sched.end;
        for w in waited_by(it) {
            if jid(w) in by_key {
                s.lf = min(s.lf, by_key[jid(w)].ls - gap_between(w, it));
            }
        }
        s.ls = s.lf - s.length;
    }
    sched.slots.sort(key=lambda (s: Slot) -> int { s.es });
    return sched;
}
