impl Calendar.day(index: int) -> date {
    if not self.days {
        d = self.first;
        while d.weekday() >= 5 or d.isoformat() in self.off {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    while len(self.days) <= index {
        d = self.days[-1] + timedelta(days=1);
        while d.weekday() >= 5 or d.isoformat() in self.off {
            d = d + timedelta(days=1);
        }
        self.days.append(d);
    }
    return self.days[index];
}

impl Slot.slack -> int {
    return self.late_start - self.early_start;
}

impl Slot.critical -> bool {
    return self.slack() == 0;
}

impl Slot.start_date(cal: Calendar) -> date {
    if self.length == 0 {
        return self.finish_date(cal);
    }
    return cal.day(self.early_start);
}

impl Slot.finish_date(cal: Calendar) -> date {
    if self.early_end > 0 {
        return cal.day(self.early_end - 1);
    }
    return cal.day(0);
}

impl Timeline.finish_date -> date {
    if self.end > 0 {
        return self.calendar.day(self.end - 1);
    }
    return self.calendar.day(0);
}

impl Timeline.slot_of(called: str) -> Slot | None {
    for s in self.slots {
        if s.item.name == called {
            return s;
        }
    }
    return None;
}

impl make_calendar -> Calendar {
    proj = project();
    first = date.fromisoformat(proj.start);
    return Calendar(first=first, off=set(proj.holidays.keys()));
}

impl timeline(extra: dict[str, int]) -> Timeline {
    open_items = [it for it in all_items() if not is_done(it)];
    slots: dict[str, Slot] = {};
    waiting: dict[str, int] = {};
    for it in open_items {
        slots[jid(it)] = Slot(item=it, length=duration(it) + extra.get(it.name, 0));
        waiting[jid(it)] = 0;
    }
    for it in open_items {
        for p in [it ->:Waits:->] {
            if jid(p) in slots {
                waiting[jid(it)] += 1;
            }
        }
    }
    queue = [it for it in open_items if waiting[jid(it)] == 0];
    order: list[Item] = [];
    while queue {
        it = queue.pop(0);
        order.append(it);
        for link in waited_by(it) {
            key = jid(link.other);
            if key in waiting {
                waiting[key] -= 1;
                if waiting[key] == 0 {
                    queue.append(link.other);
                }
            }
        }
    }
    if len(order) < len(open_items) {
        placed = {jid(it) for it in order};
        for it in open_items {
            if jid(it) not in placed {
                loop = loop_through(it);
                if loop {
                    raise PlanError(
                        f"the plan has a loop, so it has no schedule: {' -> '.join(loop)} (-> "
                        f"means waits for); `planboard check` lists every problem",
                    );
                }
            }
        }
        raise PlanError("the plan has a loop, so it has no schedule; `planboard check` names it");
    }
    end = 0;
    for it in order {
        s = slots[jid(it)];
        start = 0;
        for link in waits_for(it) {
            key = jid(link.other);
            if key in slots {
                start = max(start, slots[key].early_end + link.gap);
            }
        }
        s.early_start = start;
        s.early_end = start + s.length;
        end = max(end, s.early_end);
    }
    for it in reversed(order) {
        s = slots[jid(it)];
        late = end;
        for link in waited_by(it) {
            key = jid(link.other);
            if key in slots {
                late = min(late, slots[key].late_start - link.gap);
            }
        }
        s.late_end = late;
        s.late_start = late - s.length;
    }
    ranked = [slots[jid(it)] for it in order];
    ranked.sort(key=lambda (s: Slot) -> int { s.early_start });
    return Timeline(slots=ranked, end=end, calendar=make_calendar());
}

impl parse_what_if(text: str) -> tuple[str, int] {
    cut = text.rfind("+");
    if cut <= 0 or not text[cut + 1:].isdigit() {
        raise UsageError(f"--if takes ITEM+N, such as design+3, and was given '{text}'");
    }
    return (text[:cut], int(text[cut + 1:]));
}
