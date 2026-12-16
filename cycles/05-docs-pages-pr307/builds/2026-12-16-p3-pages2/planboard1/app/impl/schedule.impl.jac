impl Calendar.is_workday(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(n: int) -> date {
    while len(self.days) <= n {
        d = self.first if not self.days else self.days[-1] + timedelta(days=1);
        while not self.is_workday(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[n];
}

impl calendar_of(plan: Plan) -> Calendar {
    return Calendar(first=parse_date(plan.start), holidays=set(plan.holidays));
}

impl open_order(plan: Plan) -> list[Item] {
    open_items = [i for i in items_of(plan) if not is_done(i)];
    waiting: dict[str, int] = {};
    for i in open_items {
        waiting[jid(i)] = len([p for p in prereqs(i) if not is_done(p)]);
    }
    order: list[Item] = [i for i in open_items if waiting[jid(i)] == 0];
    k = 0;
    while k < len(order) {
        for s in dependents(order[k]) {
            if jid(s) in waiting {
                waiting[jid(s)] -= 1;
                if waiting[jid(s)] == 0 {
                    order.append(s);
                }
            }
        }
        k += 1;
    }
    if len(order) < len(open_items) {
        loops = find_loops(plan);
        named = loop_text(loops[0]) if loops else "among the open items";
        raise PlanError(f"the plan has a loop, so it has no schedule: {named}");
    }
    return order;
}

impl schedule_plan(plan: Plan, extra: dict[str, int]) -> Schedule {
    order = open_order(plan);
    slots: dict[str, Slot] = {};
    end = 0;
    for i in order {
        start = 0;
        for e in [edge i ->:Waits:->] {
            p: Item = [e -->][0];
            if jid(p) in slots {
                start = max(start, slots[jid(p)].finish + e.gap);
            }
        }
        length = max(duration(i) + extra.get(i.name, 0), 0);
        slots[jid(i)] = Slot(item=i, start=start, finish=start + length);
        end = max(end, start + length);
    }
    for i in reversed(order) {
        s = slots[jid(i)];
        latest = end;
        for e in [edge i <-:Waits:<-] {
            d: Item = [e <--][0];
            if jid(d) in slots {
                after = slots[jid(d)];
                latest = min(latest, after.start + after.slack - e.gap);
            }
        }
        s.slack = latest - s.finish;
    }
    ordered = sorted([slots[jid(i)] for i in order], key=lambda (s: Slot) -> int { s.start });
    return Schedule(slots=ordered, end=end, cal=calendar_of(plan));
}

impl start_date(sched: Schedule, s: Slot) -> date {
    if s.finish == s.start and s.start > 0 {
        return sched.cal.day(s.start - 1);
    }
    return sched.cal.day(s.start);
}

impl finish_date(sched: Schedule, s: Slot) -> date {
    if s.finish == s.start {
        return start_date(sched, s);
    }
    return sched.cal.day(s.finish - 1);
}

impl end_date(sched: Schedule) -> date {
    return sched.cal.day(max(sched.end - 1, 0));
}

impl critical(s: Slot) -> bool {
    return s.slack == 0;
}
