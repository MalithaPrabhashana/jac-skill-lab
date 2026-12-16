impl count(n: int, what: str) -> str {
    return f"{n} {what}" if n == 1 else f"{n} {what}s";
}

impl columns(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths = [max([len(row[c]) for row in rows]) for c in range(len(rows[0]))];
    return [
        "  ".join([cell.ljust(widths[c]) for (c, cell) in enumerate(row)]).rstrip()
        for row in rows
    ];
}

impl state(item: Item) -> str {
    return "done" if item.done else "open";
}

impl size(item: Item) -> str {
    return count(item.days(), "day") if isinstance(item, Task) else "";
}

impl people_on(item: Item) -> str {
    parts = [
        f"{role} " + ", ".join([p.name for p in people])
        for (role, people) in roles(item)
        if people
    ];
    return "; ".join(parts);
}

impl list_items(plan: Plan) -> list[str] {
    rows = [[i.name, i.kind(), state(i), size(i), people_on(i)] for i in plan.items()];
    return columns(rows) or ["No items yet."];
}

impl list_people(plan: Plan) -> list[str] {
    rows = [
        [p.name, ", ".join([t.name for t in [p <-:Member:<-]]) or "in no team"]
        for p in plan.people()
    ];
    return columns(rows) or ["No people yet."];
}

impl list_teams(plan: Plan) -> list[str] {
    rows = [
        [t.name, ", ".join([p.name for p in [t ->:Member:->]]) or "no members"]
        for t in plan.teams()
    ];
    return columns(rows) or ["No teams yet."];
}

impl list_holidays(plan: Plan) -> list[str] {
    return [day_text(d) for d in plan.holidays] or ["No holidays yet."];
}

impl roles(item: Item) -> list[tuple[str, list[Person]]] {
    if isinstance(item, Task) {
        return [("lead", [item <-:Leads:<-]), ("helpers", [item <-:Helps:<-])];
    }
    if isinstance(item, Approval) {
        return [("approver", [item <-:Approves:<-])];
    }
    return [];
}

impl gap_and_reason(w: Waits) -> str {
    said = f"gap {count(w.gap, 'working day')}" if w.gap else "no gap";
    return f"{said} ({w.reason})" if w.reason else said;
}

impl indented(title: str, rows: list[list[str]], empty: str) -> list[str] {
    if not rows {
        return [f"  {title}: {empty}"];
    }
    return [f"  {title}:"] + ["    " + line for line in columns(rows)];
}

impl show_item(item: Item) -> list[str] {
    lines = [item.name, f"  kind: {item.kind()}", f"  state: {state(item)}"];
    if not isinstance(item, Milestone) {
        lines.append(f"  takes: {count(item.days(), 'working day')}");
    }
    for (role, people) in roles(item) {
        lines.append(f"  {role}: " + (", ".join([p.name for p in people]) or "nobody"));
    }
    back = [
        [w.needed().name, state(w.needed()), gap_and_reason(w)]
        for w in [edge item ->:Waits:->]
    ];
    ahead = [
        [w.waiter().name, state(w.waiter()), gap_and_reason(w)]
        for w in [edge item <-:Waits:<-]
    ];
    return (
        lines
        + indented("waits for", back, "nothing")
        + indented("what waits for it", ahead, "nothing")
    );
}

impl show_person(person: Person) -> list[str] {
    held: list[tuple[str, list[Item]]] = [
        ("lead", [t for t in [person ->:Leads:->]]),
        ("helper", [t for t in [person ->:Helps:->]]),
        ("approver", [a for a in [person ->:Approves:->]]),
    ];
    rows = [[i.name, i.kind(), role] for (role, items) in held for i in items if not i.done];
    teams = ", ".join([t.name for t in [person <-:Member:<-]]) or "none";
    return [person.name, f"  teams: {teams}"] + indented("open items", rows, "none");
}

impl show_team(team: Team) -> list[str] {
    rows = [
        [p.name, "leads " + count(len([p ->:Leads:->][?:Task, done == False]), "open item")]
        for p in [team ->:Member:->]
    ];
    return [team.name] + indented("members", rows, "none");
}

impl step_row(step: Step) -> list[str] {
    return [step.item.name, count(step.away, "step"), step.item.kind(), people_on(step.item)];
}

impl show_blocked_by(item: Item) -> list[str] {
    if item.done {
        return [f'"{item.name}" is done: nothing holds it up'];
    }
    return columns([step_row(s) for s in blocked_by(item)]) or [f'Nothing holds up "{item.name}"'];
}

impl show_impact(item: Item) -> list[str] {
    if item.done {
        return [f'"{item.name}" is done: it cannot slip'];
    }
    return columns([step_row(s) for s in impact(item)]) or [
        f'Nothing moves if "{item.name}" slips',
    ];
}

impl show_unowned(item: Item) -> list[str] {
    nearest = unowned(item);
    if nearest is None {
        return [f'Nothing open that "{item.name}" waits on is without a lead'];
    }
    return columns([step_row(nearest)]);
}

impl show_ready(plan: Plan) -> list[str] {
    rows: list[list[str]] = [];
    for item in ready(plan) {
        gaps = [
            f'leave {count(w.gap, "working day")} after "{w.needed().name}"'
                + (f" ({w.reason})" if w.reason else "")
            for w in [edge item ->:Waits:gap > 0:->]
        ];
        rows.append([
            item.name,
            item.kind(),
            size(item),
            "; ".join([people_on(item) or "no lead"] + gaps),
        ]);
    }
    return columns(rows) or ["Nothing is ready to start."];
}

impl day_text(day: date) -> str {
    return day.strftime("%a ") + day.isoformat();
}

impl schedule_rows(planned: Schedule) -> list[str] {
    rows = [["", "ITEM", "KIND", "START", "FINISH", "ROOM TO SLIP"]];
    for slot in planned.slots {
        rows.append([
            "" if slot.room else "*",
            slot.item.name,
            slot.item.kind(),
            day_text(planned.first_day(slot)),
            day_text(planned.last_day(slot)),
            count(slot.room, "day") if slot.room else "none",
        ]);
    }
    return columns(rows) + ["", "* on the longest chain, with no room to slip"];
}

impl show_schedule(plan: Plan) -> list[str] {
    planned = make_schedule(plan);
    if not planned.slots {
        return ["No open items: nothing is left to schedule."];
    }
    return schedule_rows(planned) + [f"The project finishes on {day_text(planned.finish_day())}"];
}

impl show_what_if(plan: Plan, late: Item, extra: int) -> list[str] {
    before = make_schedule(plan);
    after = make_schedule(plan, late, extra);
    moved = after.finish - before.finish;
    (was, now) = (day_text(before.finish_day()), day_text(after.finish_day()));
    said = f"The project still finishes on {now}: it moves 0 working days";
    if moved {
        said = f"The project finishes on {now}, not {was}: it moves {count(moved, 'working day')}";
    }
    return (
        [f'If "{late.name}" took {extra} more working day{"" if extra == 1 else "s"}:', ""]
        + schedule_rows(after)
        + [said]
    );
}
