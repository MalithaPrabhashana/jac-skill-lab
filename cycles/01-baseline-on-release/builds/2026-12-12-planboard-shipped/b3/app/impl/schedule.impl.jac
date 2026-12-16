impl Calendar.day(at: int) -> date {
    beyond = "the schedule runs past the year 9999: an estimate or a gap is too long";
    if at > 3000000 {
        raise PlanError(beyond);
    }
    try {
        while len(self.days) <= at {
            self.days.append(
                self.working(self.days[-1] + timedelta(days=1) if self.days else self.start)
            );
        }
    } except OverflowError {
        raise PlanError(beyond);
    }
    return self.days[at];
}

impl Calendar.working(since: date) -> date {
    day = since;
    while day.weekday() >= 5 or day in self.holidays {
        day += timedelta(days=1);
    }
    return day;
}

impl Slot.first(calendar: Calendar) -> date {
    return calendar.day(self.begin) if self.begin < self.end else self.last(calendar);
}

impl Slot.last(calendar: Calendar) -> date {
    return calendar.day(max(self.end - 1, 0));
}

impl Scheduler.place with Item entry {
    if here.done {
        return;
    }
    begin = 0;
    for link in [edge here ->:Waits:->] {
        earlier = [link -->][0];
        if not earlier.done {
            begin = max(begin, self.slots[jid(earlier)].end + link.gap);
        }
    }
    end = begin + here.days() + (self.extra if here is self.late else 0);
    self.slots[jid(here)] = Slot(item=here, begin=begin, end=end);
    self.finish = max(self.finish, end);
}

impl Scheduler.measure with Item exit {
    if here.done {
        return;
    }
    slot = self.slots[jid(here)];
    slot.slack = self.finish - slot.end;
    for link in [edge here <-:Waits:<-] {
        later = [link <--][0];
        if not later.done {
            after = self.slots[jid(later)];
            slot.slack = min(slot.slack, after.slack + after.begin - link.gap - slot.end);
        }
    }
}

impl Schedule.finish_day -> date {
    return self.calendar.day(max(self.finish - 1, 0));
}

impl schedule(plan: Plan, late: Item | None = None, extra: int = 0) -> Schedule {
    try {
        w = plan spawn Scheduler(late=late, extra=extra);
    } except OverflowError {
        raise PlanError("the schedule runs past the year 9999: an estimate or a gap is too long");
    }
    return Schedule(
        calendar=Calendar(start=plan.start, holidays=plan.holidays),
        slots=sorted(
            w.slots.values(), key=lambda (s: Slot) -> tuple[int, int] { (s.begin, s.end) }
        ),
        finish=w.finish,
    );
}
