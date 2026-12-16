impl Slot.critical -> bool {
    return self.slack == 0;
}

impl open_order(plan: Plan) -> list[Item] {
    todo = [i for i in plan.items() if not i.finished()];
    pending: dict[str, int] = {};
    for item in todo {
        pending[jid(item)] = len([b for b in item.waits_on() if not b.finished()]);
    }
    queue = [i for i in todo if pending[jid(i)] == 0];
    order: list[Item] = [];
    while queue {
        item = queue.pop(0);
        order.append(item);
        for after in item.waited_by() {
            if jid(after) in pending {
                pending[jid(after)] -= 1;
                if pending[jid(after)] == 0 {
                    queue.append(after);
                }
            }
        }
    }
    if len(order) < len(todo) {
        found = loops(plan);
        named = f": {loop_text(found[0])}" if found else "";
        raise PlanError(f"the plan has a loop, so it cannot be scheduled{named}");
    }
    return order;
}

impl timetable(plan: Plan, slipped: str = "", extra: int = 0) -> Timetable {
    order = open_order(plan);
    slots: dict[str, Slot] = {};
    end = 0;
    for item in order {
        start = 0;
        for before in item.waits_on() {
            if jid(before) in slots {
                link = item.wait_on(before);
                gap = link.gap if link is not None else 0;
                start = max(start, slots[jid(before)].finish + gap);
            }
        }
        days = item.days() + (extra if item.name == slipped else 0);
        slots[jid(item)] = Slot(item=item, start=start, finish=start + days);
        end = max(end, start + days);
    }
    latest: dict[str, int] = {};
    for item in reversed(order) {
        late = end;
        for after in item.waited_by() {
            if jid(after) in latest {
                link = after.wait_on(item);
                gap = link.gap if link is not None else 0;
                late = min(late, latest[jid(after)] - gap);
            }
        }
        slot = slots[jid(item)];
        latest[jid(item)] = late - (slot.finish - slot.start);
        slot.slack = latest[jid(item)] - slot.start;
    }
    rows = sorted(
        [slots[jid(i)] for i in order],
        key=lambda (s: Slot) -> tuple[int, int] { (s.start, s.finish) },
    );
    return Timetable(slots=rows, end=end);
}
