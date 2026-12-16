impl Dating.length(item: Item) -> int {
    return item.days() + (self.extra if item is self.longer else 0);
}

impl Dating.held_by(item: Item, other: Item) -> bool {
    return other.done or not item.done;
}

impl Dating.begin with Plan entry {
    for item in here.items() {
        self.undated[jid(item)] = len([o for o in [item ->:Waits:->] if self.held_by(item, o)]);
        if self.undated[jid(item)] == 0 {
            visit item;
        }
    }
}

impl Dating.earliest with Item entry {
    begins = 0;
    for wait_edge in [edge here ->:Waits:->] {
        other = [wait_edge -->][0];
        if self.held_by(here, other) {
            begins = max(begins, self.slots[jid(other)].ends + wait_edge.gap);
        }
    }
    slot = Slot(item=here, begins=begins, ends=begins + self.length(here));
    self.slots[jid(here)] = slot;
    if not here.done {
        self.ends = max(self.ends, slot.ends);
        report slot;
    }
    for after in [<-:Waits:<-] {
        if self.held_by(after, here) {
            self.undated[jid(after)] -= 1;
            if self.undated[jid(after)] == 0 {
                visit after;
            }
        }
    }
}

impl Dating.latest with Item exit {
    slot = self.slots[jid(here)];
    limit = self.ends;
    for wait_edge in [edge here <-:Waits:<-] {
        after = self.slots[jid([wait_edge <--][0])];
        if not after.item.done {
            limit = min(limit, after.begins + after.room - wait_edge.gap);
        }
    }
    slot.room = limit - slot.ends;
}

impl schedule(plan: Plan, longer: Item | None = None, extra: int = 0) -> Schedule {
    if longer is not None and longer.done {
        raise PlanError(f"'{longer.name}' is done: it takes no more days");
    }
    loops = loops_in(plan);
    if loops {
        raise PlanError(
            "\n  ".join(["a plan with a loop has no schedule:"] + [loop.tell() for loop in loops])
        );
    }
    calendar = Calendar(start=plan.start, holidays=plan.holidays);
    try {
        dating = plan spawn Dating(longer=longer, extra=extra);
        items: list[Dated] = [];
        for slot in sorted(
            dating.reports, key=lambda (s: Slot) -> tuple[int, int] { (s.begins, s.ends) }
        ) {
            finish = calendar.day(max(slot.ends - 1, 0));
            start = calendar.day(slot.begins) if slot.ends > slot.begins else finish;
            items.append(Dated(item=slot.item, start=start, finish=finish, room=slot.room));
        }
        return Schedule(
            items=items, finish=calendar.day(max(dating.ends - 1, 0)), length=dating.ends
        );
    } except OverflowError {
        raise PlanError("the schedule runs past the year 9999");
    }
}
