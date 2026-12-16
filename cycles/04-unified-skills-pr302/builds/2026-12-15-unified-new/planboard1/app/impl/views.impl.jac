impl table(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [];
    for row in rows {
        for (i, cell) in enumerate(row) {
            if i >= len(widths) {
                widths.append(0);
            }
            widths[i] = max(widths[i], len(cell));
        }
    }
    lines: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[i]) for (i, cell) in enumerate(row)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl status_of(item: Item) -> str {
    return "done" if is_done(item) else "open";
}

impl role_of(person: Person, item: Item) -> str | None {
    if person in [item <-:Leads:<-] {
        return "lead";
    }
    if person in [item <-:Helps:<-] {
        return "helper";
    }
    if person in [item <-:Approves:<-] {
        return "approver";
    }
    return None;
}

impl wait_text(w: Wait) -> str {
    text = w.other.name;
    notes: list[str] = [];
    if w.gap {
        notes.append(f"gap {days(w.gap)}");
    }
    if w.reason {
        notes.append(f"\"{w.reason}\"");
    }
    if notes {
        text += " (" + ", ".join(notes) + ")";
    }
    return text;
}

impl list_items(open_only: bool) -> list[str] {
    rows: list[list[str]] = [];
    for item in all_items() {
        if open_only and is_done(item) {
            continue;
        }
        size = "-";
        if isinstance(item, Task) {
            size = f"{item.estimate or 0}d";
        } elif isinstance(item, Approval) {
            size = "1d";
        }
        who = "";
        lead = lead_of(item);
        approver = approver_of(item);
        if lead is not None {
            who = f"lead {lead.name}";
        } elif approver is not None {
            who = f"approver {approver.name}";
        } elif isinstance(item, Task) {
            who = "no lead";
        }
        rows.append([item.name, item.kind(), status_of(item), size, who, item.title]);
    }
    if not rows {
        return ["no open items" if open_only else "no items"];
    }
    return table(rows);
}

impl list_people -> list[str] {
    rows: list[list[str]] = [];
    for person in all_people() {
        teams = [t.name for t in teams_of(person)];
        rows.append([person.name, "teams: " + ", ".join(teams) if teams else "no team"]);
    }
    if not rows {
        return ["no people"];
    }
    return table(rows);
}

impl list_teams -> list[str] {
    rows: list[list[str]] = [];
    for team in all_teams() {
        members = [p.name for p in members_of(team)];
        count = f"{len(members)} member" + ("" if len(members) == 1 else "s");
        rows.append([team.name, count, ", ".join(members)]);
    }
    if not rows {
        return ["no teams"];
    }
    return table(rows);
}

impl list_holidays -> list[str] {
    holidays = project().holidays;
    if not holidays {
        return ["no holidays"];
    }
    return list(holidays);
}

impl show(name: str) -> list[str] {
    item = find_item(name);
    if item is not None {
        return show_item(item);
    }
    person = find_person(name);
    if person is not None {
        return show_person(person);
    }
    team = find_team(name);
    if team is not None {
        return show_team(team);
    }
    raise PlanError(f"there is no item, person or team named '{name}'");
}

impl show_item(item: Item) -> list[str] {
    lines = [f"{item.name}: {item.kind()}, {status_of(item)}"];
    if item.title {
        lines.append(f"title: {item.title}");
    }
    if isinstance(item, Task) {
        lines.append(f"estimate: {days(item.estimate or 0)}");
    } elif isinstance(item, Approval) {
        lines.append("takes: 1 working day");
    } else {
        lines.append("takes: no time; done when everything it waits for is done");
    }
    lead = lead_of(item);
    if lead is not None {
        lines.append(f"lead: {lead.name}");
    } elif isinstance(item, Task) {
        lines.append("lead: none");
    }
    helpers = [p.name for p in helpers_of(item)];
    if helpers {
        lines.append("helpers: " + ", ".join(helpers));
    }
    approver = approver_of(item);
    if approver is not None {
        lines.append(f"approver: {approver.name}");
    } elif isinstance(item, Approval) {
        lines.append("approver: none");
    }
    waits = waits_of(item);
    if waits {
        lines.append("waits for:");
        for w in waits {
            lines.append(f"  {wait_text(w)} [{status_of(w.other)}]");
        }
    } else {
        lines.append("waits for: nothing");
    }
    waiters = waited_by(item);
    if waiters {
        lines.append("waited on by:");
        for w in waiters {
            lines.append(f"  {wait_text(w)} [{status_of(w.other)}]");
        }
    } else {
        lines.append("waited on by: nothing");
    }
    return lines;
}

impl show_person(person: Person) -> list[str] {
    lines = [f"{person.name}: person"];
    teams = [t.name for t in teams_of(person)];
    lines.append("teams: " + (", ".join(teams) if teams else "none"));
    rows: list[list[str]] = [];
    for item in all_items() {
        role = role_of(person, item);
        if role is not None and not is_done(item) {
            rows.append(["  " + item.name, item.kind(), role]);
        }
    }
    if rows {
        lines.append("open items:");
        lines.extend(table(rows));
    } else {
        lines.append("open items: none");
    }
    return lines;
}

impl show_team(team: Team) -> list[str] {
    lines = [f"{team.name}: team"];
    members = members_of(team);
    if not members {
        lines.append("members: none");
        return lines;
    }
    lines.append("members:");
    rows: list[list[str]] = [];
    for person in members {
        leads = len([i for i in [person ->:Leads:->] if not is_done(i)]);
        rows.append(["  " + person.name, f"leads {leads} open item" + ("" if leads == 1 else "s")]);
    }
    lines.extend(table(rows));
    return lines;
}

impl summary -> list[str] {
    proj = project();
    items = all_items();
    open_count = len([i for i in items if not is_done(i)]);
    return [
        f"project {proj.name}, starting {proj.start}",
        f"{len(items)} items ({open_count} open), {len(all_people())} people, {len(all_teams())} "
        f"team"
            + ("" if len(all_teams()) == 1 else "s"),
    ];
}

impl who_line(item: Item) -> str {
    lead = lead_of(item);
    if lead is not None {
        return f"lead {lead.name}";
    }
    approver = approver_of(item);
    if approver is not None {
        return f"approver {approver.name}";
    }
    if isinstance(item, Task) {
        return "no lead";
    }
    return "";
}

impl step_rows(steps: list[Step]) -> list[str] {
    rows: list[list[str]] = [];
    for s in steps {
        away = "1 step" if s.steps == 1 else f"{s.steps} steps";
        rows.append([away, s.item.name, s.item.kind(), status_of(s.item), who_line(s.item)]);
    }
    return table(rows);
}

impl show_blocked_by(name: str) -> list[str] {
    item = item_named(name);
    steps = blocked_by(item);
    if not steps {
        return [f"{item.name} waits for nothing"];
    }
    still = len([s for s in steps if not is_done(s.item)]);
    head = f"{item.name} waits for {len(steps)} item" + ("" if len(steps) == 1 else "s");
    lines = [head + f", {still} still open, nearest first:"] + step_rows(steps);
    if any([item in prereqs(s.item) for s in steps]) {
        lines.append(
            f"note: {item.name} is on a loop of waits, so it can never start; `planboard check` "
            f"names it",
        );
    }
    return lines;
}

impl show_impact(name: str) -> list[str] {
    item = item_named(name);
    steps = impact(item);
    if not steps {
        return [f"nothing waits for {item.name}: if it slips, nothing else moves"];
    }
    head = f"if {item.name} slips, {len(steps)} item" + (" moves" if len(steps) == 1 else "s move");
    lines = [head + ", nearest first:"] + step_rows(steps);
    if any([item in dependents(s.item) for s in steps]) {
        lines.append(f"note: {item.name} is on a loop of waits; `planboard check` names it");
    }
    return lines;
}

impl show_ready -> list[str] {
    items = ready();
    if not items {
        return ["nothing is ready to start"];
    }
    rows: list[list[str]] = [];
    for item in items {
        rows.append([item.name, item.kind(), days(item.duration()), who_line(item)]);
    }
    return table(rows);
}

impl show_unowned(name: str) -> list[str] {
    item = item_named(name);
    found = unowned(item);
    if found is None {
        return [f"everything {item.name} waits for is done or has someone on it"];
    }
    away = "1 step" if found.steps == 1 else f"{found.steps} steps";
    what = "approver" if isinstance(found.item, Approval) else "lead";
    return [
        f"{found.item.name} ({found.item.kind()}, {away} back from {item.name}) is open and has no "
        f"{what}",
    ];
}

impl show_schedule(what_if: str | None, more: int) -> list[str] {
    proj = project();
    cal = calendar_from(proj.start, proj.holidays);
    extra: dict[str, int] = {};
    base = plan_schedule(extra);
    sched = base;
    lines: list[str] = [];
    if what_if is not None {
        item = item_named(what_if);
        if is_done(item) {
            raise PlanError(f"{item.name} is done, so it cannot slip");
        }
        extra[item.name] = more;
        sched = plan_schedule(extra);
        lines.append(f"what if {item.name} took {days(more)} more:");
    }
    held = len(proj.holidays);
    lines.append(
        f"schedule of {proj.name}, from {show_day(cal.day(0))}; working days are Monday to Friday"
            + (f", less {held} holiday" + ("" if held == 1 else "s") if held else ""),
    );
    if not sched.slots {
        lines.append("every item is done: nothing is left to schedule");
        return lines;
    }
    rows: list[list[str]] = [];
    for s in sched.slots {
        first = cal.day(s.early);
        last = cal.day(s.finish() - 1)
            if s.length > 0
            else cal.day(s.early - 1 if s.early > 0 else 0);
        row = [
            "*" if s.critical() else " ",
            s.item.name,
            s.item.kind(),
            show_day(first) if s.length > 0 else "",
            show_day(last),
            f"{s.length}d",
            "on the longest chain" if s.critical() else f"slack {s.slack()}d",
        ];
        if what_if is not None {
            before = base.slot_of(s.item.name);
            moved = s.finish() - before.finish() if before is not None else 0;
            row.append(f"moves {moved}d" if moved else "");
        }
        rows.append(row);
    }
    lines.extend(table(rows));
    finish = cal.day(sched.end - 1) if sched.end > 0 else cal.day(0);
    lines.append(f"the project finishes on {show_day(finish)}, after {days(sched.end)}");
    if what_if is not None {
        moved = sched.end - base.end;
        was = cal.day(base.end - 1) if base.end > 0 else cal.day(0);
        if moved == 0 {
            lines.append(f"the project finish does not move: it stays {show_day(was)}");
        } else {
            lines.append(
                f"the project finish moves by {days(moved)}: from {show_day(was)} to "
                f"{show_day(finish)}",
            );
        }
    }
    lines.append("* marks the items on the longest chain: they have no room to slip");
    return lines;
}
