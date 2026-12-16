impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.at(n: int) -> date {
    while len(self.days) <= n {
        d = self.days[-1] + timedelta(days=1) if self.days else self.first;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[n];
}

impl Schedule.slot(called: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == called {
            return s;
        }
    }
    return None;
}

impl calendar_of(project: Project) -> Calendar {
    return Calendar(
        first=parse_date(project.start), holidays={parse_date(h) for h in project.holidays}
    );
}

impl length_of(i: Item) -> int {
    if isinstance(i, Task) {
        return i.estimate;
    }
    if isinstance(i, Approval) {
        return 1;
    }
    return 0;
}

impl open_order(open: list[Item]) -> list[Item] {
    keys = {jid(i) for i in open};
    waiting: dict[str, int] = {};
    for i in open {
        waiting[jid(i)] = len([w for w in waits_of(i) if jid(wait_target(w)) in keys]);
    }
    queue = [i for i in open if waiting[jid(i)] == 0];
    order: list[Item] = [];
    while queue {
        i = queue.pop(0);
        order.append(i);
        for w in waiters_of(i) {
            s = wait_source(w);
            k = jid(s);
            if k in keys {
                waiting[k] -= 1;
                if waiting[k] == 0 {
                    queue.append(s);
                }
            }
        }
    }
    if len(order) < len(open) {
        loops = [loop_text(l) for l in find_loops()];
        raise PlanError(
            "the plan has a loop, so it has no schedule; each waits for the next: "
                + "; ".join(loops),
        );
    }
    return order;
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    open = [i for i in items() if not is_done(i)];
    order = open_order(open);
    slots: dict[str, Slot] = {};
    for i in order {
        s = Slot(item=i, length=length_of(i) + extra.get(i.name, 0));
        for w in waits_of(i) {
            t = wait_target(w);
            ready = slots[jid(t)].finish if jid(t) in slots else 0;
            s.start = max(s.start, ready + w.gap);
        }
        s.finish = s.start + s.length;
        slots[jid(i)] = s;
    }
    end = max([s.finish for s in slots.values()], default=0);
    latest: dict[str, int] = {};
    for i in reversed(order) {
        s = slots[jid(i)];
        late_finish = end;
        for w in waiters_of(i) {
            k = jid(wait_source(w));
            if k in latest {
                late_finish = min(late_finish, latest[k] - w.gap);
            }
        }
        latest[jid(i)] = late_finish - s.length;
        s.slack = latest[jid(i)] - s.start;
    }
    ordered = sorted(
        slots.values(),
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.start, s.finish, s.item.name) },
    );
    return Schedule(slots=ordered, finish=end);
}
