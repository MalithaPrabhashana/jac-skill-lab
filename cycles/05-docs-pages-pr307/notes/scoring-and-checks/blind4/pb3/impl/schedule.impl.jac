impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d.isoformat() not in self.holidays;
}

impl Calendar.day(n: int) -> date {
    if n < 0 {
        n = 0;
    }
    if not self.days {
        d = self.start;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= n {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[n];
}

impl Slot.critical -> bool {
    return self.slack == 0;
}

impl Slot.start_day(cal: Calendar) -> date {
    if self.length == 0 {
        return self.finish_day(cal);
    }
    return cal.day(self.early_start);
}

impl Slot.finish_day(cal: Calendar) -> date {
    return cal.day(self.early_finish - 1);
}

impl Schedule.finish_day -> date {
    return self.calendar.day(self.end - 1);
}

impl calendar_of(p: Plan) -> Calendar {
    if p.start == "" {
        raise PlanError("the plan has no valid start date; see `planboard check`");
    }
    return Calendar(start=date.fromisoformat(p.start), holidays=set(p.holidays));
}

impl length_of(i: Item, extra: dict[str, int]) -> int {
    base = 0;
    if isinstance(i, Task) {
        base = i.estimate;
    } elif isinstance(i, Approval) {
        base = 1;
    }
    return base + extra.get(i.name, 0);
}

impl open_order(items: list[Item]) -> list[Item] {
    opened = [i for i in items if not is_done(i)];
    keys = {jid(i) for i in opened};
    waiting: dict[str, int] = {};
    for i in opened {
        waiting[jid(i)] = len([w for w in [i ->:Waits:->] if jid(w) in keys]);
    }
    order: list[Item] = [];
    queue = [i for i in opened if waiting[jid(i)] == 0];
    while queue {
        i = queue.pop(0);
        order.append(i);
        for s in [i <-:Waits:<-] {
            if jid(s) in keys {
                waiting[jid(s)] -= 1;
                if waiting[jid(s)] == 0 {
                    queue.append(s);
                }
            }
        }
    }
    if len(order) < len(opened) {
        loops = find_loops(opened);
        named = loop_text(loops[0]) if loops else "some items wait for each other";
        raise PlanError(f"the plan has a loop, so it cannot be scheduled: {named}");
    }
    return order;
}

impl make_schedule(p: Plan, items: list[Item], extra: dict[str, int]) -> Schedule {
    cal = calendar_of(p);
    order = open_order(items);
    slots: dict[str, Slot] = {};
    for i in order {
        s = Slot(item=i, length=length_of(i, extra));
        for e in [edge i ->:Waits:->] {
            before = [e -->][0];
            if jid(before) in slots {
                s.early_start = max(s.early_start, slots[jid(before)].early_finish + e.gap);
            }
        }
        s.early_finish = s.early_start + s.length;
        slots[jid(i)] = s;
    }
    end = max([s.early_finish for s in slots.values()], default=0);
    for i in reversed(order) {
        s = slots[jid(i)];
        late_finish = end;
        for e in [edge i <-:Waits:<-] {
            after = [e <--][0];
            if jid(after) in slots {
                late_finish = min(late_finish, slots[jid(after)].late_start - e.gap);
            }
        }
        s.late_start = late_finish - s.length;
        s.slack = s.late_start - s.early_start;
    }
    ranked = sorted(
        slots.values(),
        key=lambda (s: Slot) -> tuple[int, int, str] {
            (s.early_start, s.early_finish, s.item.name)
        },
    );
    return Schedule(calendar=cal, slots=ranked, end=end);
}
