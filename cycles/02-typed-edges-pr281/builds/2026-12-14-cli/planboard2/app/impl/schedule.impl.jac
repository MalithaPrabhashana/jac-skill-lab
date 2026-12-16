impl Calendar.day(i: int) -> date {
    while len(self.days) <= i {
        d = self.days[-1] + timedelta(days=1) if self.days else self.first;
        while d.weekday() >= 5 or d.isoformat() in self.off {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[i];
}

impl Slot.finish -> int {
    return self.early + self.length;
}

impl Slot.room -> int {
    return self.late - self.early;
}

impl Slot.critical -> bool {
    return self.late == self.early;
}

impl Schedule.start_of(s: Slot) -> date {
    if s.length == 0 {
        return self.end_of(s);
    }
    return self.calendar.day(s.early);
}

impl Schedule.end_of(s: Slot) -> date {
    return self.calendar.day(max(s.finish() - 1, 0));
}

impl Schedule.finish_date -> date {
    return self.calendar.day(max(self.finish - 1, 0));
}

impl make_calendar -> Calendar {
    pr = project();
    return Calendar(first=parse_date(pr.start), off=set(pr.holidays));
}

impl length_of_item(it: Item) -> int {
    if isinstance(it, Task) {
        return it.estimate;
    }
    if isinstance(it, Approval) {
        return 1;
    }
    return 0;
}

impl plan_schedule(extra: dict[str, int] = {}) -> Schedule {
    sched = Schedule(calendar=make_calendar());
    slot_of: dict[str, Slot] = {};
    for it in all_items() {
        if is_done(it) {
            continue;
        }
        s = Slot(item=it, length=length_of_item(it) + extra.get(it.name, 0));
        slot_of[jid(it)] = s;
        sched.slots.append(s);
    }
    before: dict[str, list[tuple[Slot, int]]] = {};
    after: dict[str, list[tuple[Slot, int]]] = {};
    waiting: dict[str, int] = {};
    for s in sched.slots {
        k = jid(s.item);
        before[k] = [];
        after[k] = [];
        waiting[k] = 0;
    }
    for s in sched.slots {
        k = jid(s.item);
        for w in [edge s.item ->:WaitsFor:->] {
            other = [w -->][0];
            ok = jid(other);
            if ok not in slot_of {
                continue;
            }
            before[k].append((slot_of[ok], w.gap));
            after[ok].append((s, w.gap));
            waiting[k] += 1;
        }
    }
    order: list[Slot] = [s for s in sched.slots if waiting[jid(s.item)] == 0];
    at = 0;
    while at < len(order) {
        s = order[at];
        at += 1;
        for (nxt, gap) in after[jid(s.item)] {
            nk = jid(nxt.item);
            waiting[nk] -= 1;
            if waiting[nk] == 0 {
                order.append(nxt);
            }
        }
    }
    if len(order) < len(sched.slots) {
        stuck = {jid(s.item) for s in sched.slots if waiting[jid(s.item)] > 0};
        rings = [ring for ring in find_loops() if all([jid(r) in stuck for r in ring])];
        if rings {
            raise PlanError(
                "the plan has a loop, so it cannot be scheduled: "
                    + "; ".join([loop_text(r) for r in rings])
                    + " (`planboard check` lists every problem)",
            );
        }
        raise PlanError(
            "the plan has a loop, so it cannot be scheduled (`planboard check` lists every problem)"
        );
    }
    for s in order {
        for (prev, gap) in before[jid(s.item)] {
            s.early = max(s.early, prev.finish() + gap);
        }
        sched.finish = max(sched.finish, s.finish());
    }
    for s in reversed(order) {
        latest = sched.finish;
        for (nxt, gap) in after[jid(s.item)] {
            latest = min(latest, nxt.late - gap);
        }
        s.late = latest - s.length;
    }
    sched.slots = sorted(
        sched.slots,
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.early, s.finish(), s.item.name) },
    );
    return sched;
}
