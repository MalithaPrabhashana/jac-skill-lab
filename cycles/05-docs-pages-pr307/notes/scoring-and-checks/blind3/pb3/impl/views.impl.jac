impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl size_of(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "-";
    }
    return f"{duration_of(it)}d";
}

impl names(people: list[Person]) -> str {
    return ", ".join([p.name for p in people]) if people else "(none)";
}

impl people_of(it: Item) -> str {
    parts: list[str] = [];
    if isinstance(it, Approval) {
        who = approver_of(it);
        parts.append(f"approver: {who.name if who is not None else '(none)'}");
    }
    if isinstance(it, Task) {
        lead = lead_of(it);
        parts.append(f"lead: {lead.name if lead is not None else '(none)'}");
        helpers = helpers_of(it);
        if helpers {
            parts.append("helpers: " + names(helpers));
        }
    }
    return "  ".join(parts);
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
        lines.append("  ".join([cell.ljust(widths[i]) for (i, cell) in enumerate(r)]).rstrip());
    }
    return lines;
}

impl list_items -> list[str] {
    items = all_items();
    if not items {
        return ["no items yet"];
    }
    return columns([
        [it.name, kind_of(it), size_of(it), status_of(it), people_of(it)]
        for it in items
    ]);
}

impl list_people -> list[str] {
    people = all_people();
    if not people {
        return ["no people yet"];
    }
    return columns([
        [p.name, "teams: " + (", ".join([t.name for t in teams_of(p)]) or "(none)")]
        for p in people
    ]);
}

impl list_teams -> list[str] {
    teams = all_teams();
    if not teams {
        return ["no teams yet"];
    }
    return columns([[t.name, "members: " + names(members_of(t))] for t in teams]);
}

impl wait_text(other: Item, e: WaitsFor) -> str {
    extra: list[str] = [];
    if e.gap {
        extra.append(f"gap {plural(e.gap, 'working day')}");
    }
    if e.reason {
        extra.append(e.reason);
    }
    tail = f"  ({'; '.join(extra)})" if extra else "";
    return f"  {other.name}  [{kind_of(other)}, {status_of(other)}]{tail}";
}

impl show_item(it: Item) -> list[str] {
    out = [f"{it.name}: {kind_of(it)}, {status_of(it)}"];
    if isinstance(it, Task) {
        out.append(f"estimate: {plural(it.estimate, 'working day')}");
        lead = lead_of(it);
        out.append(f"lead: {lead.name if lead is not None else '(none)'}");
        out.append("helpers: " + names(helpers_of(it)));
    } elif isinstance(it, Approval) {
        out.append("takes: 1 working day");
        who = approver_of(it);
        out.append(f"approver: {who.name if who is not None else '(none)'}");
    } else {
        out.append("takes: no time; done as soon as everything it waits for is done");
    }
    waits = waits_of(it);
    out.append("waits for:" + ("" if waits else " nothing"));
    for (on, e) in waits {
        out.append(wait_text(on, e));
    }
    waiters = waiters_of(it);
    out.append("waited on by:" + ("" if waiters else " nothing"));
    for (w, e) in waiters {
        out.append(wait_text(w, e));
    }
    return out;
}

impl role_of(p: Person, it: Item) -> str {
    if isinstance(it, Approval) {
        return "approver" if approver_of(it) is p else "";
    }
    if lead_of(it) is p {
        return "lead";
    }
    if p in helpers_of(it) {
        return "helper";
    }
    return "";
}

impl show_person(p: Person) -> list[str] {
    out = [p.name, "teams: " + (", ".join([t.name for t in teams_of(p)]) or "(none)")];
    rows: list[list[str]] = [];
    for it in all_items() {
        role = role_of(p, it);
        if role and not is_done(it) {
            rows.append([f"  {it.name}", kind_of(it), role]);
        }
    }
    out.append("open items:" + ("" if rows else " none"));
    out.extend(columns(rows));
    return out;
}

impl open_leads(p: Person) -> int {
    return len([it for it in all_items() if lead_of(it) is p and not is_done(it)]);
}

impl show_team(t: Team) -> list[str] {
    members = members_of(t);
    out = [t.name, "members:" + ("" if members else " none")];
    out.extend(
        columns([[f"  {p.name}", "leads " + plural(open_leads(p), "open item")] for p in members])
    );
    return out;
}

impl step_lines(found: list[Step], none: str) -> list[str] {
    if not found {
        return [none];
    }
    return columns([
        [s.item.name, plural(s.steps, "step"), kind_of(s.item), status_of(s.item)]
        for s in found
    ]);
}

impl ready_lines(items: list[Item]) -> list[str] {
    if not items {
        return ["nothing can start today"];
    }
    return columns([[it.name, kind_of(it), size_of(it), people_of(it)] for it in items]);
}

impl unowned_line(found: Step) -> str {
    missing = "no approver" if isinstance(found.item, Approval) else "no lead";
    return "  ".join([
        found.item.name,
        plural(found.steps, "step"),
        kind_of(found.item),
        "open",
        missing,
    ]);
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_lines(sched: Schedule) -> list[str] {
    proj = the_project();
    if not sched.slots {
        return [f"{proj.name}: every item is done"];
    }
    out = [
        f"{proj.name}: starts {day_text(sched.calendar.day(0))}, finishes "
        f"{day_text(end_date(sched))}, {plural(sched.finish, 'working day')}",
    ];
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "days", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if s.slack == 0 else "",
            s.item.name,
            kind_of(s.item),
            day_text(start_date(sched, s)),
            day_text(finish_date(sched, s)),
            str(s.length),
            str(s.slack),
        ]);
    }
    out.extend(columns(rows));
    out.append("* on the longest chain: no room to slip");
    return out;
}

impl slip_lines(before: Schedule, after: Schedule, called: str, more: int) -> list[str] {
    moved = after.finish - before.finish;
    was = end_date(before);
    now = end_date(after);
    if moved == 0 {
        verdict = f"the project still finishes {day_text(now)}: {called} has room to slip "
            f"{plural(more, 'working day')}";
    } else {
        verdict = f"the project finish moves {plural(moved, 'working day')} "
            f"({plural((now - was).days, 'calendar day')}), from {day_text(was)} to "
            f"{day_text(now)}";
    }
    return [f"if {called} took {plural(more, 'more working day')}:"]
        + schedule_lines(after)
        + [verdict];
}
