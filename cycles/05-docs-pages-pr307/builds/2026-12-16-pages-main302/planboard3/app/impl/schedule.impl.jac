impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(i: int) -> date {
    while len(self.days) <= i {
        d = self.start if not self.days else self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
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
    if s.length == 0 and s.early_start > 0 {
        return self.cal.day(s.early_start - 1);
    }
    return self.cal.day(s.early_start);
}

impl Schedule.finish_date(s: Slot) -> date {
    if s.length == 0 {
        return self.start_date(s);
    }
    return self.cal.day(s.early_finish - 1);
}

impl Schedule.end_date -> date {
    return self.cal.day(max(self.finish - 1, 0));
}

impl calendar -> Calendar {
    plan = project();
    return Calendar(start=as_date(plan.start), holidays={as_date(h) for h in plan.holidays});
}

impl schedule(extra: dict[str, int] = {}) -> Schedule {
    found = loops();
    if found {
        raise PlanError(
            f"the plan has a loop, so it has no schedule: {loop_text(found[0])}\n"
            f"run `planboard check` to see every problem",
        );
    }
    slots: dict[str, Slot] = {};
    for it in items() {
        if is_open(it) {
            slots[it.name] = Slot(item=it, length=it.duration() + extra.get(it.name, 0));
        }
    }
    waiting: dict[str, int] = {};
    for (n, s) in slots.items() {
        waiting[n] = len([b for b in [s.item ->:WaitsFor:->] if b.name in slots]);
    }
    queue: list[str] = [n for n in slots if waiting[n] == 0];
    order: list[str] = [];
    while queue {
        n = queue.pop(0);
        order.append(n);
        s = slots[n];
        s.early_finish = s.early_start + s.length;
        for e in [edge s.item <-:WaitsFor:<-] {
            for after in [e <--][?:Item] {
                if after.name not in slots {
                    continue;
                }
                nxt = slots[after.name];
                nxt.early_start = max(nxt.early_start, s.early_finish + e.gap);
                waiting[after.name] -= 1;
                if waiting[after.name] == 0 {
                    queue.append(after.name);
                }
            }
        }
    }
    finish = max([s.early_finish for s in slots.values()], default=0);
    for n in reversed(order) {
        s = slots[n];
        s.late_finish = finish;
        for e in [edge s.item <-:WaitsFor:<-] {
            for after in [e <--][?:Item] {
                if after.name in slots {
                    s.late_finish = min(s.late_finish, slots[after.name].late_start - e.gap);
                }
            }
        }
        s.late_start = s.late_finish - s.length;
    }
    ordered = sorted([slots[n] for n in order], key=lambda (s: Slot) -> int { s.early_start });
    return Schedule(slots=ordered, finish=finish, cal=calendar());
}

impl what_if(name: str, more: int) -> tuple[Schedule, Schedule] {
    it = item(name);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone and takes no time: ask about an item it waits for"
        );
    }
    if is_done(it) {
        raise PlanError(f"{it.name} is done: it cannot take longer");
    }
    return (schedule(), schedule({it.name: more}));
}
