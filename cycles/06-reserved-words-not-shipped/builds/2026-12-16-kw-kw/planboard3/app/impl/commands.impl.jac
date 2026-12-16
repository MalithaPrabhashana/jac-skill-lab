impl checked_name(called: str, what: str) -> str {
    clean = called.strip();
    if not clean {
        raise UsageError(f"a {what} needs a name");
    }
    return clean;
}

impl checked_date(text: str, what: str) -> str {
    try {
        day = date.fromisoformat(text);
        if len(text) == 10 {
            return day.isoformat();
        }
    } except ValueError {}
    raise UsageError(f"the {what} '{text}' is not a date like 2027-01-04");
}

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

impl days(n: int) -> str {
    if n == 1 {
        return "1 working day";
    }
    return f"{n} working days";
}

impl status_of(it: Item) -> str {
    if is_done(it) {
        return "done";
    }
    return "open";
}

impl new_item_name(called: str) -> str {
    clean = checked_name(called, "work item");
    if item_named(clean) is not None {
        raise PlanError(f"there is an item named '{clean}' already");
    }
    return clean;
}

impl cmd_init(path: str, project: str, start: str) -> list[str] {
    name = checked_name(project, "project");
    day = checked_date(start, "start date");
    new_plan(path, name, day);
    return [f"started the plan '{name}' in {path}, starting {day}"];
}

impl cmd_add_person(called: str) -> list[str] {
    name = checked_name(called, "person");
    if person_named(name) is not None {
        raise PlanError(f"there is a person named '{name}' already");
    }
    root ++> Person(name=name);
    return [f"added person {name}"];
}

impl cmd_add_team(called: str) -> list[str] {
    name = checked_name(called, "team");
    if team_named(name) is not None {
        raise PlanError(f"there is a team named '{name}' already");
    }
    root ++> Team(name=name);
    return [f"added team {name}"];
}

impl cmd_join(who: str, team_names: list[str]) -> list[str] {
    person = find_person(who);
    lines: list[str] = [];
    for called in team_names {
        team = find_team(called);
        if person in [team ->:Member:->] {
            lines.append(f"{person.name} is in {team.name} already");
        } else {
            team +>:Member:+> person;
            lines.append(f"{person.name} joined {team.name}");
        }
    }
    return lines;
}

impl cmd_add_task(called: str, estimate: int) -> list[str] {
    name = new_item_name(called);
    if estimate < 0 {
        raise UsageError("an estimate is a whole number of working days, 0 or more");
    }
    root ++> Task(name=name, estimate=estimate);
    return [f"added task {name}, {days(estimate)}"];
}

impl cmd_add_approval(called: str, approver: str) -> list[str] {
    name = new_item_name(called);
    who = find_person(approver);
    it = root ++> Approval(name=name);
    who +>:Approves:+> it;
    return [f"added approval {name}, approved by {who.name}"];
}

impl cmd_add_milestone(called: str) -> list[str] {
    name = new_item_name(called);
    root ++> Milestone(name=name);
    return [f"added milestone {name}"];
}

impl cmd_done(called: str) -> list[str] {
    it = find_item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done {
        return [f"{it.name} was done already"];
    }
    it.done = True;
    return [f"marked {it.name} done"];
}

impl cmd_holiday(day: str) -> list[str] {
    when = checked_date(day, "holiday");
    plan = the_plan();
    if when in plan.holidays {
        return [f"{when} is a holiday already"];
    }
    plan.holidays.append(when);
    plan.holidays.sort();
    return [f"added the holiday {when}"];
}

impl cmd_items -> list[str] {
    rows: list[list[str]] = [];
    for it in items() {
        size = "-" if isinstance(it, Milestone) else f"{it.length()}d";
        who = "";
        owner = owner_of(it);
        if owner is not None {
            role = "approver" if isinstance(it, Approval) else "lead";
            who = f"{role} {owner.name}";
        }
        rows.append([it.name, it.kind(), size, status_of(it), who]);
    }
    if not rows {
        return ["no items yet"];
    }
    return table(rows);
}

impl cmd_people -> list[str] {
    rows: list[list[str]] = [];
    for p in people() {
        in_teams = [t.name for t in [p <-:Member:<-]];
        rows.append([p.name, ", ".join(in_teams) if in_teams else "(no team)"]);
    }
    if not rows {
        return ["no people yet"];
    }
    return table(rows);
}

impl cmd_teams -> list[str] {
    rows: list[list[str]] = [];
    for t in teams() {
        members = [m.name for m in [t ->:Member:->]];
        rows.append([t.name, ", ".join(members) if members else "(no members)"]);
    }
    if not rows {
        return ["no teams yet"];
    }
    return table(rows);
}

impl cmd_show(called: str) -> list[str] {
    it = find_item(called);
    lines = [f"{it.name}"];
    lines.append(f"kind: {it.kind()}");
    if not isinstance(it, Milestone) {
        lines.append(f"takes: {days(it.length())}");
    }
    lines.append(f"status: {status_of(it)}");
    approver = approver_of(it);
    if approver is not None {
        lines.append(f"approver: {approver.name}");
    }
    lead = lead_of(it);
    if isinstance(it, Task) {
        lines.append(f"lead: {lead.name if lead is not None else '(none)'}");
        helpers = [h.name for h in helpers_of(it)];
        lines.append(f"helpers: {', '.join(helpers) if helpers else '(none)'}");
    }
    before = waits_for(it);
    lines.append(f"waits for: {'(nothing)' if not before else ''}".rstrip());
    for other in before {
        e = wait_on(it, other);
        if e is not None {
            lines.append(f"  {wait_line(other, e)}");
        }
    }
    after = waited_by(it);
    lines.append(f"waited on by: {'(nothing)' if not after else ''}".rstrip());
    for other in after {
        e = wait_on(other, it);
        if e is not None {
            lines.append(f"  {wait_line(other, e)}");
        }
    }
    return lines;
}

impl wait_line(it: Item, e: Waits) -> str {
    line = f"{it.name} ({it.kind()}, {status_of(it)})";
    if e.gap > 0 {
        line += f", gap {days(e.gap)}";
    }
    if e.reason {
        line += f": {e.reason}";
    }
    return line;
}

impl cmd_assign(called: str, who: str, role: str) -> list[str] {
    it = find_item(called);
    person = find_person(who);
    if isinstance(it, Approval) {
        raise PlanError(f"'{it.name}' is an approval: its only person is its approver");
    }
    if isinstance(it, Milestone) {
        raise PlanError(f"'{it.name}' is a milestone: nobody is assigned to a milestone");
    }
    lead = lead_of(it);
    if role == "lead" {
        if lead is person {
            return [f"{person.name} leads {it.name} already"];
        }
        if lead is not None {
            raise PlanError(
                f"'{it.name}' is led by {lead.name} already: a task has one lead at most"
            );
        }
        if person in helpers_of(it) {
            person del ->:Helps:-> it;
        }
        person +>:Leads:+> it;
        return [f"{person.name} leads {it.name}"];
    }
    if lead is person {
        raise PlanError(f"{person.name} leads '{it.name}' already, and cannot also help on it");
    }
    if person in helpers_of(it) {
        return [f"{person.name} helps on {it.name} already"];
    }
    person +>:Helps:+> it;
    return [f"{person.name} helps on {it.name}"];
}

impl cmd_wait(called: str, on: str, gap: int, reason: str) -> list[str] {
    it = find_item(called);
    target = find_item(on);
    if gap < 0 {
        raise UsageError("a gap is a whole number of working days, 0 or more");
    }
    if it is target {
        raise PlanError(
            f"'{it.name}' cannot wait for itself: that would make the loop {it.name} -> {it.name}"
        );
    }
    made_loop = loop_through(it, target);
    if made_loop {
        raise PlanError(
            f"'{it.name}' cannot wait for '{target.name}': that would make the loop "
            f"{loop_text(made_loop)} (each waits for the next)",
        );
    }
    e = wait_on(it, target);
    if e is not None {
        e.gap = gap;
        e.reason = reason;
        return [f"{it.name} waits for {target.name}, now with {wait_line(target, e)}"];
    }
    it +>:Waits(gap=gap, reason=reason):+> target;
    made = wait_on(it, target);
    if made is None {
        raise PlanError(f"could not record that '{it.name}' waits for '{target.name}'");
    }
    return [f"{it.name} waits for {wait_line(target, made)}"];
}

impl cmd_person(called: str) -> list[str] {
    person = find_person(called);
    in_teams = [t.name for t in [person <-:Member:<-]];
    lines = [person.name, f"teams: {', '.join(in_teams) if in_teams else '(none)'}"];
    rows: list[list[str]] = [];
    for it in items() {
        if not is_open(it) {
            continue;
        }
        role = "";
        if lead_of(it) is person {
            role = "lead";
        } elif person in helpers_of(it) {
            role = "helper";
        } elif approver_of(it) is person {
            role = "approver";
        }
        if role {
            rows.append([f"  {it.name}", it.kind(), role]);
        }
    }
    lines.append(f"open items: {'(none)' if not rows else ''}".rstrip());
    lines.extend(table(rows));
    return lines;
}

impl cmd_team(called: str) -> list[str] {
    team = find_team(called);
    members = [team ->:Member:->];
    lines = [team.name, f"members: {len(members)}"];
    rows: list[list[str]] = [];
    for m in members {
        leads = len([it for it in [m ->:Leads:->] if is_open(it)]);
        rows.append([f"  {m.name}", f"leads {leads} open item{'' if leads == 1 else 's'}"]);
    }
    lines.extend(table(rows));
    return lines;
}

impl steps_text(n: int) -> str {
    if n == 1 {
        return "1 step away";
    }
    return f"{n} steps away";
}

impl cmd_blocked_by(called: str) -> list[str] {
    it = find_item(called);
    rows: list[list[str]] = [];
    for r in blocked_by(it) {
        rows.append([r.item.name, r.item.kind(), status_of(r.item), steps_text(r.steps)]);
    }
    if not rows {
        return [f"nothing holds up {it.name}: it waits for nothing"];
    }
    return table(rows);
}

impl cmd_impact(called: str) -> list[str] {
    it = find_item(called);
    rows: list[list[str]] = [];
    for r in impact_of(it) {
        if is_open(r.item) {
            rows.append([r.item.name, r.item.kind(), steps_text(r.steps)]);
        }
    }
    if not rows {
        return [f"nothing moves if {it.name} slips"];
    }
    return table(rows);
}

impl cmd_ready -> list[str] {
    rows: list[list[str]] = [];
    for it in ready_items() {
        owner = owner_of(it);
        who = "";
        if owner is not None {
            who = f"{'approver' if isinstance(it, Approval) else 'lead'} {owner.name}";
        } else {
            who = "no lead";
        }
        rows.append([it.name, it.kind(), days(it.length()), who]);
    }
    if not rows {
        return ["nothing is ready to start"];
    }
    return table(rows);
}

impl cmd_unowned(called: str) -> list[str] {
    it = find_item(called);
    found = nearest_unowned(it);
    if found is None {
        return [f"every open item {it.name} waits on has a lead"];
    }
    return table([[found.item.name, found.item.kind(), steps_text(found.steps), "open, no lead"]]);
}

impl parse_slip(text: str) -> tuple[str, int] {
    (called, plus, count) = text.rpartition("+");
    if not plus or not called.strip() or not count.strip().isdigit() {
        raise UsageError(f"--if takes ITEM+N, such as design+3, not '{text}'");
    }
    return (called.strip(), int(count.strip()));
}

impl schedule_lines(sched: Schedule) -> list[str] {
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "days", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            s.item.kind(),
            day_text(sched.start_date(s)),
            day_text(sched.end_date(s)),
            str(s.length),
            str(s.slack()),
        ]);
    }
    return table(rows);
}

impl cmd_schedule(what_if: str) -> list[str] {
    plan = the_plan();
    base = build_schedule({});
    if not base.slots {
        return [f"every item of {plan.project} is done: there is nothing left to schedule"];
    }
    start = day_text(base.calendar.day(0));
    if not what_if {
        lines = [
            f"{plan.project} starts {start} and finishes {day_text(base.finish_date())}, after "
            f"{days(base.finish)}",
        ];
        lines.extend(schedule_lines(base));
        lines.append("* on the longest chain: no room to slip");
        return lines;
    }
    (called, more) = parse_slip(what_if);
    it = find_item(called);
    if is_done(it) {
        raise PlanError(f"'{it.name}' is done: it cannot slip any more");
    }
    changed = build_schedule({it.name: more});
    lines = [f"as if {it.name} took {days(more)} more:"];
    lines.append(
        f"{plan.project} starts {start} and finishes {day_text(changed.finish_date())}, after "
        f"{days(changed.finish)}",
    );
    lines.extend(schedule_lines(changed));
    lines.append("* on the longest chain: no room to slip");
    moved = changed.finish - base.finish;
    if moved == 0 {
        lines.append(f"the finish does not move: it stays {day_text(base.finish_date())}");
    } else {
        lines.append(
            f"the finish moves by {days(moved)}, from {day_text(base.finish_date())} to "
            f"{day_text(changed.finish_date())}",
        );
    }
    return lines;
}

impl plan_findings(path: str) -> list[str] {
    doc = read_doc(path);
    found = doc_problems(doc);
    build(doc);
    for lp in find_loops() {
        found.append(f"loop: {loop_text(lp)} (each waits for the next)");
    }
    return found;
}
