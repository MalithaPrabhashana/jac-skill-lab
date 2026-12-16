impl Calendar.is_workday(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(i: int) -> date {
    if not self.days {
        first = self.start;
        while not self.is_workday(first) {
            first = first + timedelta(days=1);
        }
        self.days.append(first);
    }
    while len(self.days) <= i {
        following = self.days[-1] + timedelta(days=1);
        while not self.is_workday(following) {
            following = following + timedelta(days=1);
        }
        self.days.append(following);
    }
    return self.days[max(i, 0)];
}

impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Schedule.first_date(s: Slot) -> date {
    if s.days == 0 {
        return self.calendar.day(max(s.early_start - 1, 0));
    }
    return self.calendar.day(s.early_start);
}

impl Schedule.last_date(s: Slot) -> date {
    if s.days == 0 {
        return self.first_date(s);
    }
    return self.calendar.day(s.early_finish - 1);
}

impl Schedule.finish_date -> date {
    return self.calendar.day(max(self.finish - 1, 0));
}

impl calendar_of(b: Board) -> Calendar {
    try {
        first = date.fromisoformat(b.start);
    } except ValueError {
        raise PlanError(f"the plan's start date '{b.start}' is not a date of the form YYYY-MM-DD");
    }
    return Calendar(start=first, holidays=set(b.holidays));
}

impl open_loop(b: Board, stuck: list[Item]) -> list[str] {
    names = {it.name for it in stuck};
    path: list[str] = [];
    at = stuck[0];
    while at.name not in path {
        path.append(at.name);
        for before in sort_items([at ->:WaitsFor:->]) {
            if before.name in names {
                at = before;
                break;
            }
        }
    }
    looped = path[path.index(at.name):];
    looped.append(at.name);
    return looped;
}

impl plan_schedule(b: Board, extra: dict[str, int] = {}) -> Schedule {
    cal = calendar_of(b);
    sched = Schedule(calendar=cal);
    open_items = [it for it in b.items() if not b.is_done(it)];
    by_name: dict[str, Slot] = {};
    for it in open_items {
        size = it.days() + extra.get(it.name, 0);
        by_name[it.name] = Slot(item=it, days=size);
    }
    waiting: dict[str, int] = {};
    for it in open_items {
        waiting[it.name] = len([p for p in [it ->:WaitsFor:->] if p.name in by_name]);
    }
    order: list[Slot] = [];
    queue = [by_name[n] for n in sorted(waiting) if waiting[n] == 0];
    while queue {
        s = queue.pop(0);
        order.append(s);
        s.early_finish = s.early_start + s.days;
        for e in b.waited_by(s.item) {
            after = source_of(e);
            if after.name not in by_name {
                continue;
            }
            later = by_name[after.name];
            later.early_start = max(later.early_start, s.early_finish + e.gap);
            waiting[after.name] -= 1;
            if waiting[after.name] == 0 {
                queue.append(later);
            }
        }
    }
    if len(order) < len(open_items) {
        stuck = [it for it in open_items if waiting[it.name] > 0];
        raise PlanError(
            "the plan has a loop, so it has no schedule: " + loop_text(open_loop(b, stuck))
        );
    }
    sched.finish = max([s.early_finish for s in order]) if order else 0;
    for s in reversed(order) {
        s.late_finish = sched.finish;
        for e in b.waited_by(s.item) {
            after = source_of(e);
            if after.name in by_name {
                later = by_name[after.name];
                s.late_finish = min(s.late_finish, later.late_finish - later.days - e.gap);
            }
        }
        s.slack = s.late_finish - s.early_finish;
    }
    sched.slots = sorted(
        order,
        key=lambda (s: Slot) -> tuple[int, int, str] {
            (s.early_start, s.early_finish, s.item.name)
        },
    );
    return sched;
}
