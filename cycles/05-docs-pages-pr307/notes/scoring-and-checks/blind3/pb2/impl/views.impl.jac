impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl size_of(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "-";
    }
    days = it.duration();
    return f"{days} day" if days == 1 else f"{days} days";
}

impl columns(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [0] * max([len(r) for r in rows]);
    for r in rows {
        for (i, cell) in enumerate(r) {
            widths[i] = max(widths[i], len(cell));
        }
    }
    lines: list[str] = [];
    for r in rows {
        cells = [cell.ljust(widths[i]) for (i, cell) in enumerate(r)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl item_lines(items: list[Item]) -> list[str] {
    rows: list[list[str]] = [];
    for it in items {
        who = owner_of(it);
        role = "approver" if isinstance(it, Approval) else "lead";
        owner = f"{role} {who.name}" if who is not None else "";
        rows.append([it.name, it.kind(), status_of(it), size_of(it), owner]);
    }
    return columns(rows);
}

impl people_lines(people: list[Person]) -> list[str] {
    rows: list[list[str]] = [];
    for p in people {
        teams = ", ".join([t.name for t in teams_of(p)]);
        rows.append([p.name, teams]);
    }
    return columns(rows);
}

impl team_lines(teams: list[Team]) -> list[str] {
    rows: list[list[str]] = [];
    for t in teams {
        n = len(members_of(t));
        rows.append([t.name, f"{n} member" if n == 1 else f"{n} members"]);
    }
    return columns(rows);
}

impl wait_line(other: Item, w: Waits) -> str {
    parts = [other.name, f"({status_of(other)})"];
    if w.gap {
        parts.append(f"gap {days_text(w.gap)}");
    }
    if w.reason {
        parts.append(f"\"{w.reason}\"");
    }
    return "    " + "  ".join(parts);
}

impl item_page(it: Item) -> list[str] {
    lines = [f"{it.name}: {it.kind()}, {status_of(it)}"];
    if isinstance(it, Task) {
        lines.append(f"  estimate: {size_of(it)}");
    } elif isinstance(it, Approval) {
        lines.append("  takes: 1 day");
    } else {
        lines.append("  takes no time; done when everything it waits for is done");
    }
    if isinstance(it, Approval) {
        who = owner_of(it);
        lines.append(f"  approver: {who.name if who is not None else '(none)'}");
    } elif isinstance(it, Task) {
        who = lead_of(it);
        lines.append(f"  lead: {who.name if who is not None else '(none)'}");
        helpers = people_in(HELPER, it);
        lines.append(f"  helpers: {', '.join([p.name for p in helpers]) if helpers else '(none)'}");
    }
    before = waits_on(it);
    lines.append("  waits for:" if before else "  waits for: nothing");
    for w in before {
        lines.append(wait_line(target_of(w), w));
    }
    after = waited_by(it);
    lines.append("  waited on by:" if after else "  waited on by: nothing");
    for w in after {
        lines.append(wait_line(source_of(w), w));
    }
    return lines;
}

impl person_page(p: Person) -> list[str] {
    teams = teams_of(p);
    lines = [p.name, f"  teams: {', '.join([t.name for t in teams]) if teams else '(none)'}"];
    rows: list[list[str]] = [];
    for (it, role) in roles_of(p) {
        if not is_done(it) {
            rows.append(["    " + it.name, it.kind(), role]);
        }
    }
    lines.append("  open items:" if rows else "  open items: none");
    lines.extend(columns(rows));
    return lines;
}

impl team_page(t: Team) -> list[str] {
    members = members_of(t);
    lines = [t.name];
    if not members {
        lines.append("  members: none");
        return lines;
    }
    lines.append("  members, and the open items each leads:");
    rows: list[list[str]] = [];
    for p in members {
        leads = len([it for (it, role) in roles_of(p) if role == LEAD and not is_done(it)]);
        rows.append(["    " + p.name, str(leads)]);
    }
    lines.extend(columns(rows));
    return lines;
}

impl chain_lines(chain: list[tuple[Item, int]]) -> list[str] {
    rows: list[list[str]] = [];
    for (it, steps) in chain {
        rows.append([
            it.name,
            it.kind(),
            status_of(it),
            "1 step" if steps == 1 else f"{steps} steps",
        ]);
    }
    return columns(rows);
}

impl schedule_lines(s: Schedule) -> list[str] {
    proj = project();
    cal = s.calendar;
    open = s.open_slots();
    if not open {
        return [f"{proj.name}: every item is done"];
    }
    lines = [
        f"{proj.name}: starts {cal.label(cal.day(0))}, finishes {cal.label(s.finish_day())} "
        f"({days_text(s.finish)})",
        "",
    ];
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for slot in open {
        start = cal.day(slot.early) if slot.days > 0 else cal.finish_of(slot.early, slot.early);
        end = cal.finish_of(slot.early, slot.finish());
        rows.append([
            "*" if slot.critical() else "",
            slot.item.name,
            slot.item.kind(),
            cal.label(start),
            cal.label(end),
            str(slot.slack()),
        ]);
    }
    lines.extend(columns(rows));
    lines.append("");
    lines.append("* on the longest chain: these items cannot slip without moving the finish");
    return lines;
}
