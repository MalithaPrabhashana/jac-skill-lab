impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.next_working(d: date) -> date {
    cur = d;
    while not self.is_working(cur) {
        cur = cur + timedelta(days=1);
    }
    return cur;
}

impl Calendar.day(i: int) -> date {
    if not self.days {
        self.days.append(self.next_working(self.first));
    }
    while len(self.days) <= i {
        self.days.append(self.next_working(self.days[-1] + timedelta(days=1)));
    }
    return self.days[i];
}

impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Schedule.start_date(s: Slot) -> date {
    if s.length == 0 {
        return self.calendar.day(max(s.start - 1, 0));
    }
    return self.calendar.day(s.start);
}

impl Schedule.finish_date(s: Slot) -> date {
    if s.length == 0 {
        return self.start_date(s);
    }
    return self.calendar.day(s.finish - 1);
}

impl Schedule.end_date -> date {
    return self.calendar.day(max(self.end - 1, 0));
}

impl Schedule.slot_of(name: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == name {
            return s;
        }
    }
    return None;
}

impl open_order(open_items: list[Item]) -> list[Item] {
    names = set(it.name for it in open_items);
    waiting: dict[str, int] = {};
    for it in open_items {
        waiting[it.name] = len([p for p in prereqs(it) if p.name in names]);
    }
    order: list[Item] = [it for it in open_items if waiting[it.name] == 0];
    i = 0;
    while i < len(order) {
        cur = order[i];
        i += 1;
        for d in dependents(cur) {
            if d.name in names {
                waiting[d.name] -= 1;
                if waiting[d.name] == 0 {
                    order.append(d);
                }
            }
        }
    }
    if len(order) < len(open_items) {
        stuck = set(it.name for it in open_items) - set(it.name for it in order);
        for cycle in all_loops() {
            if all(c.name in stuck for c in cycle) {
                raise PlanError(
                    f"the plan has a loop, so it cannot be scheduled: {loop_text(cycle)}; run "
                    f"'planboard check'",
                );
            }
        }
        raise PlanError("the plan has a loop, so it cannot be scheduled; run 'planboard check'");
    }
    return order;
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    proj = project();
    first = parse_date(proj.start);
    if first is None {
        raise PlanError(
            f"the plan's start date '{proj.start}' is not a date; run 'planboard check'"
        );
    }
    cal = Calendar(first=first, holidays=set(proj.holidays));
    open_items = [it for it in items() if not is_done(it)];
    order = open_order(open_items);
    slots: dict[str, Slot] = {};
    for it in order {
        es = 0;
        for e in waits(it) {
            p = slots.get(edge_target(e).name);
            if p is not None {
                es = max(es, p.finish + e.gap);
            }
        }
        length = duration(it) + extra.get(it.name, 0);
        slots[it.name] = Slot(item=it, length=length, start=es, finish=es + length);
    }
    end = max([s.finish for s in slots.values()], default=0);
    latest: dict[str, int] = {};
    for it in reversed(order) {
        s = slots[it.name];
        lf = end;
        for e in waited_by(it) {
            later = edge_source(e).name;
            if later in latest {
                lf = min(lf, latest[later] - e.gap);
            }
        }
        latest[it.name] = lf - s.length;
        s.slack = latest[it.name] - s.start;
    }
    ordered = sorted(
        [slots[it.name] for it in order],
        key=lambda (s: Slot) -> tuple[int, int] { (s.start, s.finish) },
    );
    return Schedule(slots=ordered, end=end, calendar=cal);
}
