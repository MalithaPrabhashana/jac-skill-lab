impl table(rows: list[list[str]]) -> list[str] {
    widths: list[int] = [];
    for row in rows {
        for (col, cell) in enumerate(row) {
            if col >= len(widths) {
                widths.append(0);
            }
            widths[col] = max(widths[col], len(cell));
        }
    }
    lines: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[col]) for (col, cell) in enumerate(row)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl plural(count: int, word: str) -> str {
    return f"{count} {word}" if count == 1 else f"{count} {word}s";
}

impl describe(item: Item) -> str {
    kind = kind_of(item);
    if isinstance(item, Task) {
        return f"{kind}, {plural(item.estimate, 'day')}, {status_of(item)}";
    }
    if isinstance(item, Approval) {
        return f"{kind}, 1 day, {status_of(item)}";
    }
    return f"{kind}, {status_of(item)}";
}

impl list_items -> list[str] {
    all_items = items();
    if not all_items {
        return ["no items yet"];
    }
    rows: list[list[str]] = [];
    for item in all_items {
        who = "";
        if isinstance(item, Task) {
            lead = lead_of(item);
            who = f"lead {lead.name}" if lead is not None else "no lead";
        } elif isinstance(item, Approval) {
            approvers = staff_of(item, Role.APPROVER);
            who = f"approver {approvers[0].name}" if approvers else "no approver";
        }
        days = str(days_of(item)) + "d" if not isinstance(item, Milestone) else "-";
        rows.append([item.name, kind_of(item), status_of(item), days, who]);
    }
    return table(rows);
}

impl list_people -> list[str] {
    everyone = people();
    if not everyone {
        return ["no people yet"];
    }
    rows: list[list[str]] = [];
    for person in everyone {
        team_names = [t.name for t in teams_of(person)];
        rows.append([person.name, ", ".join(team_names) if team_names else "no team"]);
    }
    return table(rows);
}

impl list_teams -> list[str] {
    every_team = teams();
    if not every_team {
        return ["no teams yet"];
    }
    rows: list[list[str]] = [];
    for team in every_team {
        members = [p.name for p in members_of(team)];
        rows.append([
            team.name,
            plural(len(members), "member") + (": " + ", ".join(members) if members else ""),
        ]);
    }
    return table(rows);
}

impl list_holidays -> list[str] {
    days = project().holidays;
    if not days {
        return ["no holidays"];
    }
    return [f"{d.isoformat()}  {d.strftime('%A')}" for d in days];
}

impl wait_note(link: WaitsFor) -> str {
    parts: list[str] = [];
    if link.gap {
        parts.append(f"gap {plural(link.gap, 'working day')}");
    }
    if link.reason {
        parts.append(f"\"{link.reason}\"");
    }
    return ", ".join(parts);
}

impl show_item(called: str) -> list[str] {
    item = find_item(called);
    lines = [f"{item.name} ({describe(item)})"];
    if isinstance(item, Task) {
        lead = lead_of(item);
        helpers = [p.name for p in staff_of(item, Role.HELPER)];
        lines.append(f"  lead: {lead.name if lead is not None else 'nobody'}");
        lines.append(f"  helpers: {', '.join(helpers) if helpers else 'none'}");
    } elif isinstance(item, Approval) {
        approvers = [p.name for p in staff_of(item, Role.APPROVER)];
        lines.append(f"  approver: {approvers[0] if approvers else 'nobody'}");
    } else {
        lines.append("  nobody is on a milestone");
    }
    befores = waits_of(item);
    if befores {
        lines.append("  waits for:");
        rows: list[list[str]] = [];
        for link in befores {
            target = wait_target(link);
            rows.append(["  ", target.name, kind_of(target), status_of(target), wait_note(link)]);
        }
        lines.extend(table(rows));
    } else {
        lines.append("  waits for: nothing");
    }
    afters = waiters_of(item);
    if afters {
        lines.append("  waited on by:");
        rows: list[list[str]] = [];
        for link in afters {
            source = wait_source(link);
            rows.append(["  ", source.name, kind_of(source), status_of(source), wait_note(link)]);
        }
        lines.extend(table(rows));
    } else {
        lines.append("  waited on by: nothing");
    }
    return lines;
}

impl show_person(called: str) -> list[str] {
    person = find_person(called);
    team_names = [t.name for t in teams_of(person)];
    lines = [person.name, f"  teams: {', '.join(team_names) if team_names else 'none'}"];
    rows: list[list[str]] = [];
    for work in work_of(person) {
        item = work_item(work);
        if not is_done(item) {
            rows.append(["  ", item.name, kind_of(item), work.role.value]);
        }
    }
    if rows {
        lines.append("  open items:");
        lines.extend(table(rows));
    } else {
        lines.append("  open items: none");
    }
    return lines;
}

impl open_led(person: Person) -> int {
    count = 0;
    for work in work_of(person) {
        if work.role == Role.LEAD and not is_done(work_item(work)) {
            count += 1;
        }
    }
    return count;
}

impl show_team(called: str) -> list[str] {
    team = find_team(called);
    members = members_of(team);
    lines = [f"{team.name} ({plural(len(members), 'member')})"];
    rows: list[list[str]] = [];
    for person in members {
        rows.append(["  ", person.name, f"leads {plural(open_led(person), 'open item')}"]);
    }
    lines.extend(table(rows));
    return lines;
}

impl chain_rows(found: list[Reached]) -> list[str] {
    rows: list[list[str]] = [];
    for hit in found {
        rows.append([
            "  ",
            plural(hit.steps, "step"),
            hit.item.name,
            kind_of(hit.item),
            status_of(hit.item),
        ]);
    }
    return table(rows);
}

impl show_blocked_by(called: str) -> list[str] {
    item = find_item(called);
    found = reach(item, True);
    if not found {
        return [f"{item.name} waits for nothing: it can start as soon as it likes"];
    }
    still = len([r for r in found if not is_done(r.item)]);
    lines = [
        f"{item.name} waits for {plural(len(found), 'item')} ({still} still open), nearest first:",
    ];
    lines.extend(chain_rows(found));
    if in_loop(item) {
        lines.append(
            f"{item.name} is in a loop: it waits for itself, so it can never start (see `planboard "
            f"check`)",
        );
    }
    return lines;
}

impl show_impact(called: str) -> list[str] {
    item = find_item(called);
    found = [r for r in reach(item, False) if not is_done(r.item)];
    if not found {
        return [f"nothing moves if {item.name} slips: no open item waits for it"];
    }
    lines = [
        f"if {item.name} slips, {plural(len(found), 'open item')} move with it, nearest first:",
    ];
    lines.extend(chain_rows(found));
    if in_loop(item) {
        lines.append(
            f"{item.name} is in a loop: it waits for itself, so it can never start (see `planboard "
            f"check`)",
        );
    }
    return lines;
}

impl show_ready -> list[str] {
    found = ready_items();
    if not found {
        return ["nothing can start today: every open item waits for something open"];
    }
    rows: list[list[str]] = [];
    for item in found {
        who = "";
        if isinstance(item, Task) {
            lead = lead_of(item);
            who = f"lead {lead.name}" if lead is not None else "no lead";
        } elif isinstance(item, Approval) {
            approvers = staff_of(item, Role.APPROVER);
            who = f"approver {approvers[0].name}" if approvers else "no approver";
        }
        rows.append([item.name, kind_of(item), plural(days_of(item), "day"), who]);
    }
    return table(rows);
}

impl show_unowned(called: str) -> list[str] {
    item = find_item(called);
    hit = nearest_unowned(item);
    if hit is None {
        return [f"no open item that {item.name} waits on is without a lead"];
    }
    role = "approver" if isinstance(hit.item, Approval) else "lead";
    return [
        f"{hit.item.name} ({kind_of(hit.item)}, {plural(hit.steps, 'step')} back from {item.name}) "
        f"is open and has no {role}",
    ];
}

impl day_text(day: date) -> str {
    return day.strftime("%a %Y-%m-%d");
}

impl schedule_rows(plan: Schedule, base: Schedule | None) -> list[str] {
    rows: list[list[str]] = [["", "item", "kind", "days", "start", "finish", "slack"]];
    before: dict[str, Slot] = {};
    if base is not None {
        rows[0].append("moves");
        for slot in base.slots {
            before[slot.item.name] = slot;
        }
    }
    for slot in plan.slots {
        mark = "*" if slot.critical() else "";
        days = str(slot.length) if slot.length else "-";
        row = [
            mark,
            slot.item.name,
            kind_of(slot.item),
            days,
            day_text(plan.start_date(slot)),
            day_text(plan.finish_date(slot)),
            str(slot.slack()),
        ];
        if base is not None {
            old = before[slot.item.name];
            moved = slot.end - old.end;
            row.append(f"+{moved}" if moved > 0 else "");
        }
        rows.append(row);
    }
    return table(rows);
}

impl show_schedule(slip_item: str, slip_days: int) -> list[str] {
    plan_info = project();
    extra: dict[str, int] = {};
    if slip_item {
        item = find_item(slip_item);
        if is_done(item) {
            raise PlanError(f"'{slip_item}' is done, so it cannot slip");
        }
        extra[item.name] = slip_days;
    }
    plan = make_schedule(extra);
    if not plan.slots {
        return [f"{plan_info.name}: every item is done; nothing left to schedule"];
    }
    base: Schedule | None = None;
    lines: list[str] = [];
    if slip_item {
        nothing_extra: dict[str, int] = {};
        base = make_schedule(nothing_extra);
        lines.append(f"as if {slip_item} took {plural(slip_days, 'more working day')}:");
    }
    first_day = plan.calendar.day(0);
    lines.append(
        f"{plan_info.name}: {plural(len(plan.slots), 'open item')}, from {day_text(first_day)}, in "
        f"working days (Mon-Fri, less {plural(len(plan_info.holidays), 'holiday')})",
    );
    lines.extend(schedule_rows(plan, base));
    lines.append("* on the longest chain: no room to slip (slack 0)");
    finish = f"the project finishes {day_text(plan.finish_day())}, after "
        f"{plural(plan.finish, 'working day')}";
    if base is not None {
        moved = plan.finish - base.finish;
        calendar_days = (plan.finish_day() - base.finish_day()).days;
        if moved == 0 {
            finish += f": the same as without the slip, as {slip_item} had room to slip";
        } else {
            finish += f" instead of {day_text(base.finish_day())}: {plural(moved, 'working day')} "
                f"({plural(calendar_days, 'calendar day')}) later";
        }
    }
    lines.append(finish);
    return lines;
}

impl check_lines(path: str, problems: list[str]) -> list[str] {
    if not problems {
        return [
            f"{path} is fine: {plural(len(items()), 'item')}, {plural(len(people()), 'person')}, "
            f"{plural(len(teams()), 'team')}, no loops",
        ];
    }
    lines = [f"{path} has {plural(len(problems), 'problem')}:"];
    lines.extend([f"  {p}" for p in problems]);
    return lines;
}
