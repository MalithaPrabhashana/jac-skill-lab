impl Calendar.working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(i: int) -> date {
    if not self.days {
        d = self.start;
        while not self.working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= i {
        d = self.days[-1] + timedelta(days=1);
        while not self.working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[max(i, 0)];
}

impl Slot.slack -> int {
    return self.late_start - self.early_start;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Schedule.slot(called: str) -> Slot | None {
    for s in self.slots {
        if s.it.name == called {
            return s;
        }
    }
    return None;
}

impl Schedule.start_day(s: Slot) -> date {
    if s.length == 0 {
        return self.calendar.day(s.early_start - 1);
    }
    return self.calendar.day(s.early_start);
}

impl Schedule.finish_day(s: Slot) -> date {
    return self.calendar.day(s.early_finish - 1);
}

impl Schedule.end_day -> date | None {
    if not self.slots {
        return None;
    }
    return self.calendar.day(self.finish - 1);
}

impl plan_calendar -> Calendar {
    proj = project();
    return Calendar(date.fromisoformat(proj.start), set(proj.holidays));
}

impl length_of(it: Item, extra: dict[str, int]) -> int {
    if isinstance(it, Task) {
        base = it.estimate if it.estimate is not None else 0;
    } elif isinstance(it, Approval) {
        base = 1;
    } else {
        base = 0;
    }
    return base + extra.get(it.name, 0);
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    state = done_map();
    open_items = [it for it in items() if not state[it.name]];
    slots: dict[str, Slot] = {};
    for it in open_items {
        slots[it.name] = Slot(it, length_of(it, extra));
    }
    preds: dict[str, list[tuple[str, int]]] = {};
    succs: dict[str, list[tuple[str, int]]] = {};
    for it in open_items {
        preds[it.name] = [];
        succs.setdefault(it.name, []);
        for e in waits_of(it) {
            other = wait_target(e).name;
            if other in slots {
                preds[it.name].append((other, e.gap));
                succs.setdefault(other, []).append((it.name, e.gap));
            }
        }
    }
    waiting = {name: len(preds[name]) for name in slots};
    order = [name for name in slots if waiting[name] == 0];
    i = 0;
    while i < len(order) {
        cur = order[i];
        i += 1;
        for (nxt, _) in succs[cur] {
            waiting[nxt] -= 1;
            if waiting[nxt] == 0 {
                order.append(nxt);
            }
        }
    }
    if len(order) < len(slots) {
        stuck = {
            name: [p for (p, _) in preds[name] if waiting[p] > 0]
            for name in slots
            if waiting[name] > 0
        };
        loops = loops_in(stuck);
        named = loop_text(loops[0]) if loops else "among " + ", ".join(sorted(stuck));
        raise PlanError(
            f"the plan has a loop, so it cannot be scheduled: {named}; run `planboard check`"
        );
    }
    finish = 0;
    for name in order {
        s = slots[name];
        s.early_start = max([0] + [slots[p].early_finish + gap for (p, gap) in preds[name]]);
        s.early_finish = s.early_start + s.length;
        finish = max(finish, s.early_finish);
    }
    for name in reversed(order) {
        s = slots[name];
        s.late_finish = min([finish] + [slots[n].late_start - gap for (n, gap) in succs[name]]);
        s.late_start = s.late_finish - s.length;
    }
    ordered = sorted(
        [slots[name] for name in order],
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.early_start, s.early_finish, s.it.name) },
    );
    return Schedule(ordered, finish, plan_calendar());
}
