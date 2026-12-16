impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(k: int) -> date {
    if not self.days {
        d = self.first;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= k {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(k, 0)];
}

impl show_day(d: date) -> str {
    return f"{DAY_NAMES[d.weekday()]} {d.isoformat()}";
}

impl Slot.first_day -> int {
    if self.length == 0 {
        return max(self.early_start - 1, 0);
    }
    return self.early_start;
}

impl Slot.last_day -> int {
    return max(self.early_end - 1, 0);
}

impl Schedule.finish_day -> int {
    return max(self.span - 1, 0);
}

impl Schedule.finish -> date {
    return self.cal.day(self.finish_day());
}

impl Schedule.slot(called: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == called {
            return s;
        }
    }
    return None;
}

impl calendar_of(plan: Plan) -> Calendar {
    return Calendar(first=date.fromisoformat(plan.proj.start), holidays=set(plan.proj.holidays));
}

impl schedule(plan: Plan, extra: dict[str, int]) -> Schedule {
    sched = Schedule(cal=calendar_of(plan));
    open_items = [it for it in plan.items() if not plan.is_done(it)];
    by_id: dict[str, Slot] = {};
    waiting: dict[str, int] = {};
    for it in open_items {
        slot = Slot(item=it, length=it.days() + extra.get(it.name, 0), early_start=0, early_end=0);
        by_id[jid(it)] = slot;
        waiting[jid(it)] = 0;
    }
    for it in open_items {
        for p in plan.prereqs(it) {
            if jid(p) in by_id {
                waiting[jid(it)] += 1;
            }
        }
    }
    order: list[Slot] = [];
    queue = [by_id[jid(it)] for it in open_items if waiting[jid(it)] == 0];
    while queue {
        s = queue.pop(0);
        order.append(s);
        for e in [edge s.item <-:Waits:<-] {
            after = plan.source(e);
            if jid(after) not in by_id {
                continue;
            }
            waiting[jid(after)] -= 1;
            if waiting[jid(after)] == 0 {
                queue.append(by_id[jid(after)]);
            }
        }
    }
    if len(order) < len(open_items) {
        found = loops(plan);
        named = loop_text(found[0]) if found else "unknown";
        raise PlanError(
            f"the plan has a loop, so it has no schedule: {named} (each waits for the next); run "
            f"`planboard check`",
        );
    }
    for s in order {
        start = 0;
        for e in [edge s.item ->:Waits:->] {
            before = plan.target(e);
            if jid(before) in by_id {
                start = max(start, by_id[jid(before)].early_end + e.gap);
            }
        }
        s.early_start = start;
        s.early_end = start + s.length;
        sched.span = max(sched.span, s.early_end);
    }
    for s in reversed(order) {
        bound = sched.span;
        for e in [edge s.item <-:Waits:<-] {
            after = plan.source(e);
            if jid(after) in by_id {
                bound = min(bound, by_id[jid(after)].late_start - e.gap);
            }
        }
        s.late_start = bound - s.length;
        s.slack = s.late_start - s.early_start;
    }
    sched.slots = sorted(
        order,
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.first_day(), s.early_end, s.item.name) },
    );
    return sched;
}
