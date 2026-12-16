impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl table(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [];
    for row in rows {
        for (k, cell) in enumerate(row) {
            if k >= len(widths) {
                widths.append(0);
            }
            widths[k] = max(widths[k], len(cell));
        }
    }
    lines: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[k]) for (k, cell) in enumerate(row)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl state_of(i: Item) -> str {
    return "done" if is_done(i) else "open";
}

impl size_of(i: Item) -> str {
    if isinstance(i, Milestone) {
        return "-";
    }
    return plural(duration(i), "day");
}

impl item_rows(items: list[Item]) -> list[list[str]] {
    rows: list[list[str]] = [];
    for i in items {
        who = lead_of(i);
        role = "approver" if isinstance(i, Approval) else "lead";
        rows.append([
            i.name,
            kind_of(i),
            size_of(i),
            state_of(i),
            f"{role} {who.name}" if who is not None else "",
        ]);
    }
    return rows;
}

impl list_items(plan: Plan) -> list[str] {
    items = items_of(plan);
    if not items {
        return ["no items yet"];
    }
    return table(item_rows(items));
}

impl list_people(plan: Plan) -> list[str] {
    people = people_of(plan);
    if not people {
        return ["no people yet"];
    }
    rows: list[list[str]] = [];
    for p in people {
        teams = [t.name for t in [p <-:Member:<-]];
        rows.append([p.name, ", ".join(teams)]);
    }
    return table(rows);
}

impl list_teams(plan: Plan) -> list[str] {
    teams = teams_of(plan);
    if not teams {
        return ["no teams yet"];
    }
    rows: list[list[str]] = [];
    for t in teams {
        members = [p.name for p in [t ->:Member:->]];
        rows.append([t.name, plural(len(members), "member"), ", ".join(members)]);
    }
    return table(rows);
}

impl wait_rows(i: Item, forward: bool) -> list[list[str]] {
    rows: list[list[str]] = [];
    edges = [edge i ->:Waits:->] if forward else [edge i <-:Waits:<-];
    for e in edges {
        other: Item = [e -->][0] if forward else [e <--][0];
        notes: list[str] = [];
        if e.gap {
            notes.append(f"gap {plural(e.gap, 'working day')}");
        }
        if e.reason {
            notes.append(e.reason);
        }
        rows.append([other.name, kind_of(other), state_of(other), "; ".join(notes)]);
    }
    return rows;
}

impl show_item(plan: Plan, called: str) -> list[str] {
    i = find_item(plan, called);
    lines = [f"{i.name}: {kind_of(i)}, {state_of(i)}"];
    if isinstance(i, Task) {
        lines.append(f"  estimate: {plural(i.estimate, 'working day')}");
        who = lead_of(i);
        lines.append(f"  lead: {who.name if who is not None else '(none)'}");
        helpers = [h.name for h in helpers_of(i)];
        lines.append(f"  helpers: {', '.join(helpers) if helpers else '(none)'}");
    } elif isinstance(i, Approval) {
        lines.append("  takes: 1 working day");
        who = lead_of(i);
        lines.append(f"  approver: {who.name if who is not None else '(none)'}");
    } else {
        lines.append("  takes no time; done when everything it waits for is done");
    }
    before = wait_rows(i, True);
    lines.append("  waits for:" if before else "  waits for: nothing");
    lines.extend(["    " + row for row in table(before)]);
    after = wait_rows(i, False);
    lines.append("  waited on by:" if after else "  waited on by: nothing");
    lines.extend(["    " + row for row in table(after)]);
    return lines;
}

impl show_person(plan: Plan, called: str) -> list[str] {
    p = find_person(plan, called);
    teams = [t.name for t in [p <-:Member:<-]];
    lines = [p.name, f"  teams: {', '.join(teams) if teams else '(none)'}"];
    rows: list[list[str]] = [];
    for i in items_of(plan) {
        if is_done(i) {
            continue;
        }
        role = "";
        if isinstance(i, Task) {
            if p in [i <-:Leads:<-] {
                role = "lead";
            } elif p in [i <-:Helps:<-] {
                role = "helper";
            }
        } elif isinstance(i, Approval) and p in [i <-:Approves:<-] {
            role = "approver";
        }
        if role {
            rows.append([i.name, kind_of(i), role]);
        }
    }
    lines.append("  open items:" if rows else "  open items: none");
    lines.extend(["    " + row for row in table(rows)]);
    return lines;
}

impl show_team(plan: Plan, called: str) -> list[str] {
    t = find_team(plan, called);
    members = [t ->:Member:->];
    lines = [f"{t.name}: {plural(len(members), 'member')}"];
    rows: list[list[str]] = [];
    for p in members {
        leading = [i for i in [p ->:Leads:->] if not is_done(i)];
        rows.append([p.name, f"leads {plural(len(leading), 'open item')}"]);
    }
    lines.extend(["    " + row for row in table(rows)]);
    return lines;
}

impl step_lines(steps: list[Step], empty: str) -> list[str] {
    if not steps {
        return [empty];
    }
    return table([
        [s.item.name, plural(s.steps, "step"), kind_of(s.item), state_of(s.item)]
        for s in steps
    ]);
}

impl ready_lines(items: list[Item]) -> list[str] {
    if not items {
        return ["nothing can start: every open item waits for something open"];
    }
    return table(item_rows(items));
}

impl unowned_lines(called: str, found: Step | None) -> list[str] {
    if found is None {
        return [f"nothing {called} waits on is open and without a lead"];
    }
    return table([[found.item.name, plural(found.steps, "step"), kind_of(found.item), "no lead"]]);
}

impl when(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_lines(plan: Plan, sched: Schedule) -> list[str] {
    if not sched.slots {
        return [f"{plan.project}: every item is done"];
    }
    lines = [
        f"{plan.project}: starts {when(sched.cal.day(0))}, finishes {when(end_date(sched))} "
        f"({plural(sched.end, 'working day')})",
    ];
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if critical(s) else "",
            s.item.name,
            kind_of(s.item),
            when(start_date(sched, s)),
            when(finish_date(sched, s)),
            plural(s.slack, "day"),
        ]);
    }
    lines.extend(table(rows));
    lines.append("* on the longest chain: no room to slip");
    return lines;
}

impl what_if_lines(
    plan: Plan, called: str, more: int, before: Schedule, after: Schedule
) -> list[str] {
    lines = [f"as if {called} took {plural(more, 'more working day')}:"];
    lines.extend(schedule_lines(plan, after));
    moved = after.end - before.end;
    if moved == 0 {
        lines.append(
            f"the project still finishes {when(end_date(before))}: {called} has room to slip"
        );
    } else {
        lines.append(
            f"the project finishes {when(end_date(after))} instead of {when(end_date(before))}: "
            f"{plural(moved, 'working day')} later",
        );
    }
    return lines;
}
