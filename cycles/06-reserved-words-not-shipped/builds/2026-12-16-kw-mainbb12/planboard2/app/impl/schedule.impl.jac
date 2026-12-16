impl Calendar.day(index: int) -> date {
    if not self.days {
        first = self.start;
        while first.weekday() >= 5 or first in self.holidays {
            first = first + timedelta(days=1);
        }
        self.days.append(first);
    }
    while len(self.days) <= index {
        nxt = self.days[-1] + timedelta(days=1);
        while nxt.weekday() >= 5 or nxt in self.holidays {
            nxt = nxt + timedelta(days=1);
        }
        self.days.append(nxt);
    }
    return self.days[max(index, 0)];
}

impl Slot.slack -> int {
    return self.late_end - self.end;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Schedule.start_date(slot: Slot) -> date {
    if slot.length == 0 {
        return self.finish_date(slot);
    }
    return self.calendar.day(slot.begin);
}

impl Schedule.finish_date(slot: Slot) -> date {
    if slot.end == 0 {
        return self.calendar.day(0);
    }
    return self.calendar.day(slot.end - 1);
}

impl Schedule.finish_day -> date {
    if self.finish == 0 {
        return self.calendar.day(0);
    }
    return self.calendar.day(self.finish - 1);
}

impl plan_calendar -> Calendar {
    plan = project();
    return Calendar(start=plan.start, holidays=set(plan.holidays));
}

impl make_schedule(extra: dict[str, int]) -> Schedule {
    loops = find_loops();
    if loops {
        names = "; ".join([loop_text(loop) for loop in loops]);
        raise PlanError(
            f"the plan has {len(loops)} {'loop' if len(loops) == 1 else 'loops'}, so it has no "
            f"schedule: {names} (each waits for the next)",
        );
    }
    result = Schedule(calendar=plan_calendar());
    slots: dict[str, Slot] = {};
    open_items = [i for i in items() if not is_done(i)];
    for item in open_items {
        slots[jid(item)] = Slot(item=item, length=days_of(item) + extra.get(item.name, 0));
    }
    waiting: dict[str, int] = {};
    for item in open_items {
        waiting[jid(item)] = len([b for b in [item ->:WaitsFor:->] if jid(b) in slots]);
    }
    ordered: list[Item] = [i for i in open_items if waiting[jid(i)] == 0];
    at = 0;
    while at < len(ordered) {
        item = ordered[at];
        at += 1;
        slot = slots[jid(item)];
        for link in waits_of(item) {
            before = wait_target(link);
            if jid(before) in slots {
                slot.begin = max(slot.begin, slots[jid(before)].end + link.gap);
            }
        }
        slot.end = slot.begin + slot.length;
        result.finish = max(result.finish, slot.end);
        for after in [item <-:WaitsFor:<-] {
            key = jid(after);
            if key in slots {
                waiting[key] -= 1;
                if waiting[key] == 0 {
                    ordered.append(after);
                }
            }
        }
    }
    for item in reversed(ordered) {
        slot = slots[jid(item)];
        slot.late_end = result.finish;
        for link in waiters_of(item) {
            after = wait_source(link);
            if jid(after) in slots {
                later = slots[jid(after)];
                slot.late_end = min(slot.late_end, later.late_end - later.length - link.gap);
            }
        }
    }
    result.slots = sorted(
        [slots[jid(i)] for i in ordered],
        key=lambda (s: Slot) -> tuple[int, int] { (s.begin, s.end) },
    );
    return result;
}
