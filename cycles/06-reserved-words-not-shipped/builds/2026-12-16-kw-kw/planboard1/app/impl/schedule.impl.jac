impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    if not self.days {
        d = self.start;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= index {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[index];
}

impl Slot.slack -> int {
    return self.late_start - self.early_start;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Schedule.start_date(s: Slot) -> date {
    if s.duration == 0 {
        return self.finish_date(s);
    }
    return self.calendar.day(s.early_start);
}

impl Schedule.finish_date(s: Slot) -> date {
    return self.calendar.day(max(s.early_finish - 1, 0));
}

impl Schedule.project_finish -> date | None {
    if not self.slots {
        return None;
    }
    return self.calendar.day(max(self.finish - 1, 0));
}

impl calendar_of(plan: Plan) -> Calendar {
    start = parse_day(plan.start);
    if start is None {
        raise PlanError(
            f"the plan's start date '{plan.start}' is not a date: write it as YYYY-MM-DD"
        );
    }
    return Calendar(start=start, holidays=set(plan.holidays));
}

impl duration_of(it: Item) -> int {
    if isinstance(it, Task) {
        return it.estimate;
    }
    if isinstance(it, Approval) {
        return 1;
    }
    return 0;
}

impl make_schedule(plan: Plan, extra_item: str = "", extra_days: int = 0) -> Schedule {
    loops = find_loops(plan);
    if loops {
        raise PlanError(
            f"the plan has a loop, so it has no schedule: {loop_text(loops[0])} (each waits for "
            f"the next). `planboard check` lists every problem",
        );
    }
    if extra_item != "" {
        target = plan.item(extra_item);
        if is_done(target) {
            raise PlanError(f"'{extra_item}' is done: it cannot slip");
        }
    }
    sched = Schedule(calendar=calendar_of(plan));
    slots: dict[str, Slot] = {};
    open_items: list[Item] = [];
    for it in plan.items() {
        if not is_done(it) {
            d = duration_of(it);
            if it.name == extra_item {
                d += extra_days;
            }
            slot = Slot(it=it, duration=d);
            slots[jid(it)] = slot;
            sched.slots.append(slot);
            open_items.append(it);
        }
    }
    waiting: dict[str, int] = {};
    for it in open_items {
        waiting[jid(it)] = len([w for w in waits_of(it) if jid(w.on) in slots]);
    }
    order: list[Item] = [it for it in open_items if waiting[jid(it)] == 0];
    i = 0;
    while i < len(order) {
        it = order[i];
        i += 1;
        for w in waits_on(it) {
            k = jid(w.waiter);
            if k in slots {
                waiting[k] -= 1;
                if waiting[k] == 0 {
                    order.append(w.waiter);
                }
            }
        }
    }
    for it in order {
        s = slots[jid(it)];
        es = 0;
        for w in waits_of(it) {
            k = jid(w.on);
            if k in slots {
                es = max(es, slots[k].early_finish + w.gap);
            }
        }
        s.early_start = es;
        s.early_finish = es + s.duration;
        sched.finish = max(sched.finish, s.early_finish);
    }
    for it in reversed(order) {
        s = slots[jid(it)];
        lf = sched.finish;
        for w in waits_on(it) {
            k = jid(w.waiter);
            if k in slots {
                lf = min(lf, slots[k].late_start - w.gap);
            }
        }
        s.late_finish = lf;
        s.late_start = lf - s.duration;
    }
    return sched;
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}
