impl Calendar.is_working(d: date) -> bool {
    return d.weekday() < 5 and d not in self.holidays;
}

impl Calendar.day(i: int) -> date {
    if not self.days {
        d = self.start;
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= i {
        d = self.days[-1] + timedelta(days=1);
        while not self.is_working(d) {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[i];
}

impl Slot.slack -> int {
    return self.latest_start - self.start;
}

impl Slot.shown_start -> int {
    if self.length == 0 {
        return self.shown_finish();
    }
    return self.start;
}

impl Slot.shown_finish -> int {
    if self.length == 0 {
        return max(self.start - 1, 0);
    }
    return self.finish - 1;
}

impl Timeline.finish_day -> int {
    return max([s.shown_finish() for s in self.slots]) if self.slots else 0;
}

impl calendar_of(p: Project) -> Calendar {
    off: set[date] = set();
    for h in p.holidays {
        off.add(parse_day(h));
    }
    if p.start.strip() == "" {
        raise PlanError("the plan has no start date, so it cannot be scheduled");
    }
    return Calendar(start=parse_day(p.start), holidays=off);
}

impl open_order(open_items: list[Item]) -> list[Item] {
    keys = {jid(it) for it in open_items};
    waiting: dict[str, int] = {};
    for it in open_items {
        waiting[jid(it)] = len([b for b in [it ->:Waits:->] if jid(b) in keys]);
    }
    ordered: list[Item] = [it for it in open_items if waiting[jid(it)] == 0];
    i = 0;
    while i < len(ordered) {
        for after in [ordered[i] <-:Waits:<-] {
            k = jid(after);
            if k in keys {
                waiting[k] -= 1;
                if waiting[k] == 0 {
                    ordered.append(after);
                }
            }
        }
        i += 1;
    }
    if len(ordered) < len(open_items) {
        done_keys = {jid(it) for it in ordered};
        stuck = [it for it in open_items if jid(it) not in done_keys];
        at: Item = stuck[0];
        trail: list[Item] = [];
        seen: dict[str, int] = {};
        while jid(at) not in seen {
            seen[jid(at)] = len(trail);
            trail.append(at);
            at = [b for b in [at ->:Waits:->] if jid(b) in keys and jid(b) not in done_keys][0];
        }
        cycle = [x.name for x in trail[seen[jid(at)]:]] + [at.name];
        raise PlanError(
            f"the plan has a loop, so it cannot be scheduled: {' -> '.join(cycle)} (each waits for "
            f"the next); remove one of these waits with `planboard unwait`",
        );
    }
    return ordered;
}

impl plan_schedule(extra: dict[str, int]) -> Timeline {
    p = project();
    line = Timeline(cal=calendar_of(p));
    open_items = [it for it in all_items() if not is_finished(it)];
    ordered = open_order(open_items);
    slots: dict[str, Slot] = {};
    for it in ordered {
        s = Slot(it=it, length=it.duration() + extra.get(it.name, 0));
        for e in [edge it ->:Waits:->] {
            before: Item = [e -->][0];
            if jid(before) in slots {
                s.start = max(s.start, slots[jid(before)].finish + max(e.gap, 0));
            }
        }
        s.finish = s.start + s.length;
        slots[jid(it)] = s;
        line.slots.append(s);
    }
    line.end = max([s.finish for s in line.slots]) if line.slots else 0;
    for it in reversed(ordered) {
        s = slots[jid(it)];
        latest_finish = line.end;
        for e in [edge it <-:Waits:<-] {
            after: Item = [e <--][0];
            if jid(after) in slots {
                latest_finish = min(latest_finish, slots[jid(after)].latest_start - max(e.gap, 0));
            }
        }
        s.latest_start = latest_finish - s.length;
    }
    line.slots = sorted(
        line.slots, key=lambda (x: Slot) -> tuple[int, int, str] { (x.start, x.finish, x.it.name) }
    );
    return line;
}
