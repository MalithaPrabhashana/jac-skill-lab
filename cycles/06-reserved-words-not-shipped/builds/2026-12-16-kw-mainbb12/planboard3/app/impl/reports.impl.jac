impl step_rows(found: list[Step]) -> list[str] {
    rows: list[list[str]] = [];
    for st in found {
        rows.append([
            "1 step" if st.steps == 1 else f"{st.steps} steps",
            st.item.name,
            st.item.kind(),
            state_of(st.item),
        ]);
    }
    return table(rows);
}

impl note_loop(it: Item, s: Session) {
    cyc = loop_through(it);
    if cyc {
        s.notes.append(f"planboard: warning: {it.name} is in a loop: {loop_text(cyc)}");
    }
}

impl cmd_blocked_by(args: any, s: Session) {
    it = need_item(args.item);
    found = blocked_by(it);
    if not found {
        s.say(f"{it.name} waits for nothing");
    }
    for line in step_rows(found) {
        s.say(line);
    }
    note_loop(it, s);
}

impl cmd_impact(args: any, s: Session) {
    it = need_item(args.item);
    found = impact(it);
    if not found {
        s.say(f"nothing waits for {it.name}");
    }
    for line in step_rows(found) {
        s.say(line);
    }
    note_loop(it, s);
}

impl cmd_ready(s: Session) {
    items = ready();
    if not items {
        if all([is_done(it) for it in all_items()]) {
            s.say("nothing is open");
        } else {
            s.say("nothing is ready: every open item waits for something open");
        }
        return;
    }
    rows: list[list[str]] = [];
    for it in items {
        rows.append([it.name, it.kind(), length_of(it), people_on(it) or "nobody"]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl cmd_unowned(args: any, s: Session) {
    it = need_item(args.item);
    st = unowned(it);
    if st is None {
        s.say(f"every open item that {it.name} waits on has a lead");
        return;
    }
    found = st.item;
    what = "no approver" if isinstance(found, Approval) else "no lead";
    for line in table([
        [
            "1 step" if st.steps == 1 else f"{st.steps} steps",
            found.name,
            found.kind(),
            state_of(found),
            what,
        ],
    ]) {
        s.say(line);
    }
}

impl slot_dates(sl: Slot, cal: WorkCalendar) -> tuple[str, str] {
    if sl.length == 0 {
        at = show_date(cal.day(sl.early - 1 if sl.early > 0 else 0));
        return (at, at);
    }
    return (show_date(cal.day(sl.early)), show_date(cal.day(sl.finish - 1)));
}

impl finish_of(sched: Schedule, cal: WorkCalendar) -> date {
    return cal.day(sched.end - 1 if sched.end > 0 else 0);
}

impl schedule_lines(sched: Schedule, cal: WorkCalendar, project: str) -> list[str] {
    lines = [
        f"{project}: starts {show_date(cal.day(0))}, finishes {show_date(finish_of(sched, cal))}, "
        f"{workdays(sched.end)} in all",
    ];
    rows: list[list[str]] = [];
    for sl in sched.slots {
        (first, last) = slot_dates(sl, cal);
        rows.append([
            "*" if sl.slack == 0 else " ",
            sl.item.name,
            sl.item.kind(),
            first,
            last,
            "no room to slip" if sl.slack == 0 else f"can slip {workdays(sl.slack)}",
        ]);
    }
    lines.extend(table(rows));
    lines.append("* marks the longest chain: the items with no room to slip");
    return lines;
}

impl need_calendar -> WorkCalendar {
    plan = the_plan();
    try {
        return make_calendar(plan.start, plan.holidays);
    } except ValueError {
        raise PlanError(
            "the plan has no valid start date, so it has no schedule: run `planboard check`"
        );
    }
}

impl cmd_schedule(args: any, s: Session) {
    plan = the_plan();
    cal = need_calendar();
    slip: str | None = args.slip;
    base = plan_schedule({});
    if slip is None {
        if not base.slots {
            s.say("everything is done: there is nothing left to schedule");
            return;
        }
        for line in schedule_lines(base, cal, plan.project) {
            s.say(line);
        }
        return;
    }
    (name, _, more) = slip.rpartition("+");
    extra = int(more);
    it = need_item(name);
    if is_done(it) {
        raise PlanError(f"{it.name} is done, so it cannot slip");
    }
    after = plan_schedule({it.name: extra});
    s.say(f"if {it.name} took {workdays(extra)} more:");
    for line in schedule_lines(after, cal, plan.project) {
        s.say(line);
    }
    moved = after.end - base.end;
    was = finish_of(base, cal);
    now = finish_of(after, cal);
    if moved == 0 {
        s.say(
            f"the project still finishes {show_date(now)}: {it.name} can slip {workdays(extra)} "
            f"without moving it",
        );
    } else {
        s.say(
            f"the project finish moves {workdays(moved)} later, from {show_date(was)} to "
            f"{show_date(now)} ({(now - was).days} calendar days)",
        );
    }
}

impl workdays(n: int) -> str {
    return "1 working day" if n == 1 else f"{n} working days";
}

impl cmd_check(s: Session) {
    lines = [p.text for p in s.problems];
    for cyc in find_loops() {
        lines.append(f"loop: {loop_text(cyc)} (each waits for the next)");
    }
    if not lines {
        s.say(f"no problems found in {s.path}");
        return;
    }
    for line in lines {
        s.say(line);
    }
    s.say(f"{len(lines)} problem(s) found in {s.path}");
    s.status = 1;
}
