impl Calendar.is_working(day: date) -> bool {
    return day.weekday() < 5 and day not in self.holidays;
}

impl Calendar.day(index: int) -> date {
    while len(self.days) <= index {
        at = self.start;
        if self.days {
            at = self.days[-1] + timedelta(days=1);
        }
        while not self.is_working(at) {
            at = at + timedelta(days=1);
        }
        self.days.append(at);
    }
    return self.days[index];
}

impl Slot.start_index -> int {
    if self.days == 0 {
        return max(self.early_start - 1, 0);
    }
    return self.early_start;
}

impl Slot.finish_index -> int {
    if self.days == 0 {
        return max(self.early_start - 1, 0);
    }
    return self.early_end - 1;
}

impl Timeline.finish_index -> int {
    if not self.slots {
        return 0;
    }
    return max([s.finish_index() for s in self.slots]);
}

impl Timeline.critical -> list[Slot] {
    return [s for s in self.slots if s.slack == 0];
}

impl build_timeline(plan: Plan, extra: dict[str, int]) -> Timeline {
    if plan.start is None {
        raise PlanError("the plan has no start date to schedule from");
    }
    loops = find_loops(plan);
    if loops {
        raise PlanError(f"cannot schedule a plan with a loop: {loop_text(loops[0])}");
    }
    calendar = Calendar(start=plan.start, holidays=set(plan.holidays));
    done = plan.done_states();
    slots: dict[str, Slot] = {};
    for it in plan.items.values() {
        if not done.get(it.name, False) {
            slots[it.name] = Slot(item=it, days=it.days() + extra.get(it.name, 0));
        }
    }
    waiting: dict[str, int] = {};
    for slot in slots.values() {
        waiting[slot.item.name] = len([b for b in [slot.item ->:WaitsFor:->] if b.name in slots]);
    }
    queue = [name for name in slots.keys() if waiting[name] == 0];
    order: list[Slot] = [];
    while queue {
        slot = slots[queue.pop(0)];
        order.append(slot);
        slot.early_end = slot.early_start + slot.days;
        for link in [edge slot.item <-:WaitsFor:<-] {
            after = [link <--][0];
            if after.name not in slots {
                continue;
            }
            later = slots[after.name];
            later.early_start = max(later.early_start, slot.early_end + link.gap);
            waiting[after.name] -= 1;
            if waiting[after.name] == 0 {
                queue.append(after.name);
            }
        }
    }
    end = max([s.early_end for s in order] + [0]);
    for slot in reversed(order) {
        slot.late_end = end;
        for link in [edge slot.item <-:WaitsFor:<-] {
            after = [link <--][0];
            if after.name in slots {
                later = slots[after.name];
                late_start = later.late_end - later.days;
                slot.late_end = min(slot.late_end, late_start - link.gap);
            }
        }
        slot.slack = slot.late_end - slot.early_end;
    }
    order.sort(
        key=lambda (s: Slot) -> tuple[int, int, str] { (s.early_start, s.early_end, s.item.name) }
    );
    return Timeline(calendar=calendar, slots=order, end=end);
}
