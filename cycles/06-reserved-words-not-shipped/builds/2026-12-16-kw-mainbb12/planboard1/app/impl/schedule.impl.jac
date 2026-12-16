impl Calendar.day(n: int) -> date {
    while len(self.days) <= n {
        d = self.first;
        if self.days {
            d = self.days[-1] + timedelta(days=1);
        }
        while d.weekday() >= 5 or d.isoformat() in self.holidays {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(n, 0)];
}

impl Slot.last -> int {
    return max(self.end - 1, 0);
}

impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Schedule.start_of(slot: Slot) -> date {
    if slot.end == slot.start {
        return self.calendar.day(slot.last());
    }
    return self.calendar.day(slot.start);
}

impl Schedule.finish_of(slot: Slot) -> date {
    return self.calendar.day(slot.last());
}

impl Schedule.finish_day -> date {
    return self.calendar.day(self.finish);
}

impl calendar_of(plan: Plan) -> Calendar {
    if not plan.start {
        raise PlanError("the plan has no start date, so it has no schedule");
    }
    return Calendar(first=parse_day(plan.start), holidays=set(plan.holidays));
}

impl open_order(plan: Plan) -> list[Item] {
    found = loops(plan);
    if found {
        raise PlanError(f"the plan has a loop, so it has no schedule: {loop_text(found[0])}");
    }
    open_items = [i for i in by_name(items_of(plan)) if not is_done(i)];
    keys = {jid(i) for i in open_items};
    waiting: dict[str, int] = {};
    for i in open_items {
        waiting[jid(i)] = len([b for b in waits_on(i) if jid(b) in keys]);
    }
    queue = [i for i in open_items if waiting[jid(i)] == 0];
    order: list[Item] = [];
    while queue {
        i = queue.pop(0);
        order.append(i);
        for a in by_name(waited_by(i)) {
            key = jid(a);
            if key in keys {
                waiting[key] -= 1;
                if waiting[key] == 0 {
                    queue.append(a);
                }
            }
        }
    }
    return order;
}

impl plan_schedule(plan: Plan, extra: dict[str, int]) -> Schedule {
    cal = calendar_of(plan);
    order = open_order(plan);
    slots: dict[str, Slot] = {};
    for i in order {
        begin = 0;
        for b in waits_on(i) {
            if jid(b) in slots {
                begin = max(begin, slots[jid(b)].end + wait_link(i, b).gap);
            }
        }
        length = duration_of(i) + extra.get(i.name, 0);
        slots[jid(i)] = Slot(item=i, start=begin, end=begin + length);
    }
    finish_line = max([sl.end for sl in slots.values()], default=0);
    for i in reversed(order) {
        sl = slots[jid(i)];
        latest = finish_line;
        for a in waited_by(i) {
            if jid(a) in slots {
                later = slots[jid(a)];
                latest = min(latest, later.start + later.slack - wait_link(a, i).gap);
            }
        }
        sl.slack = latest - sl.end;
    }
    ordered = sorted(
        slots.values(),
        key=lambda (sl: Slot) -> tuple[int, int, str] { (sl.start, sl.end, sl.item.name) },
    );
    return Schedule(
        calendar=cal, slots=ordered, finish=max([sl.last() for sl in ordered], default=0)
    );
}
