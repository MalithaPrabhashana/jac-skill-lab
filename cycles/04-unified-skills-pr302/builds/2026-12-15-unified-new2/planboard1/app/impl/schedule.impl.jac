impl open_items(plan: Plan) -> list[Item] {
    return [i for i in items_of(plan) if not is_done(i)];
}

impl order_or_loop(plan: Plan, items: list[Item]) -> list[Item] {
    keys = {jid(i) for i in items};
    waiting: dict[str, int] = {};
    for i in items {
        waiting[jid(i)] = len([p for p in prerequisites(i) if jid(p) in keys]);
    }
    ready = [i for i in items if waiting[jid(i)] == 0];
    out: list[Item] = [];
    while ready {
        i = ready.pop(0);
        out.append(i);
        for d in dependents(i) {
            key = jid(d);
            if key in waiting {
                waiting[key] -= 1;
                if waiting[key] == 0 {
                    ready.append(d);
                }
            }
        }
    }
    if len(out) < len(items) {
        loops = [loop_text(lp) for lp in loops_in(plan)];
        raise PlanError(
            f"the plan has a loop, so it has no schedule: {'; '.join(loops)} (run: planboard check)"
        );
    }
    return out;
}

impl schedule_of(plan: Plan, slower: Item | None = None, extra: int = 0) -> Schedule {
    items = open_items(plan);
    slots: dict[str, Slot] = {};
    for i in items {
        n = duration_of(i);
        if slower is not None and i is slower {
            n += extra;
        }
        slots[jid(i)] = Slot(item=i, length=n);
    }
    ordered = order_or_loop(plan, items);
    for i in ordered {
        s = slots[jid(i)];
        for e in waits_of(i) {
            key = jid(wait_target(e));
            if key in slots {
                s.start = max(s.start, slots[key].finish + e.gap);
            }
        }
        s.finish = s.start + s.length;
    }
    end = max([s.finish for s in slots.values()], default=0);
    latest: dict[str, int] = {};
    for i in reversed(ordered) {
        s = slots[jid(i)];
        late_finish = end;
        for e in waiters_of(i) {
            key = jid(wait_source(e));
            if key in slots {
                late_finish = min(late_finish, latest[key] - e.gap);
            }
        }
        latest[jid(i)] = late_finish - s.length;
        s.slack = latest[jid(i)] - s.start;
    }
    listed = sorted(
        slots.values(),
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.start, s.finish, s.item.name) },
    );
    return Schedule(slots=listed, end=end);
}

impl start_day(cal: Calendar, s: Slot) -> date {
    if s.length == 0 {
        return finish_day(cal, s);
    }
    return cal.day(s.start);
}

impl finish_day(cal: Calendar, s: Slot) -> date {
    return cal.day(max(s.finish - 1, 0));
}

impl end_day(cal: Calendar, sched: Schedule) -> date {
    return cal.day(max(sched.end - 1, 0));
}
