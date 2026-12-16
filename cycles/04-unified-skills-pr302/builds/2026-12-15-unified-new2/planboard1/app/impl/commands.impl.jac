impl columns(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [];
    for row in rows {
        for (n, cell) in enumerate(row) {
            if n >= len(widths) {
                widths.append(0);
            }
            widths[n] = max(widths[n], len(cell));
        }
    }
    out: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[n]) for (n, cell) in enumerate(row)];
        out.append("  ".join(cells).rstrip());
    }
    return out;
}

impl days_text(n: int) -> str {
    return "1 working day" if n == 1 else f"{n} working days";
}

impl size_text(i: Item) -> str {
    if isinstance(i, Milestone) {
        return "-";
    }
    return f"{duration_of(i)}d";
}

impl who_text(i: Item) -> str {
    if isinstance(i, Approval) {
        who = approver_of(i);
        return f"approver {who.name}" if who is not None else "no approver";
    }
    if isinstance(i, Task) {
        lead = lead_of(i);
        return f"lead {lead.name}" if lead is not None else "no lead";
    }
    return "";
}

impl ensure_new_item(plan: Plan, called: str) {
    if item_named(plan, called) is not None {
        raise PlanError(f"there is already an item named '{called}'");
    }
}

impl add_task(plan: Plan, called: str, estimate: int, title: str) -> list[str] {
    ensure_new_item(plan, called);
    plan +>:HasItem:+> Task(name=called, title=title, estimate=estimate);
    return [f"added task {called} ({days_text(estimate)})"];
}

impl add_approval(plan: Plan, called: str, approver: str, title: str) -> list[str] {
    ensure_new_item(plan, called);
    who = find_person(plan, approver);
    a = plan +>:HasItem:+> Approval(name=called, title=title);
    who +>:Approves:+> a;
    return [f"added approval {called} (approver {approver}, 1 working day)"];
}

impl add_milestone(plan: Plan, called: str, title: str) -> list[str] {
    ensure_new_item(plan, called);
    plan +>:HasItem:+> Milestone(name=called, title=title);
    return [f"added milestone {called}"];
}

impl add_person(plan: Plan, called: str) -> list[str] {
    if person_named(plan, called) is not None {
        raise PlanError(f"there is already a person named '{called}'");
    }
    plan +>:HasPerson:+> Person(name=called);
    return [f"added person {called}"];
}

impl add_team(plan: Plan, called: str) -> list[str] {
    if team_named(plan, called) is not None {
        raise PlanError(f"there is already a team named '{called}'");
    }
    plan +>:HasTeam:+> Team(name=called);
    return [f"added team {called}"];
}

impl join_team(plan: Plan, who: str, team_name: str) -> list[str] {
    p = find_person(plan, who);
    t = find_team(plan, team_name);
    if p in [t ->:Member:->] {
        return [f"{who} is already in {team_name}"];
    }
    t +>:Member:+> p;
    return [f"{who} joined {team_name}"];
}

impl leave_team(plan: Plan, who: str, team_name: str) -> list[str] {
    p = find_person(plan, who);
    t = find_team(plan, team_name);
    if p not in [t ->:Member:->] {
        raise PlanError(f"{who} is not in {team_name}");
    }
    t del ->:Member:-> p;
    return [f"{who} left {team_name}"];
}

impl mark_done(plan: Plan, called: str, done: bool) -> list[str] {
    i = find_item(plan, called);
    if isinstance(i, Milestone) {
        raise PlanError(
            f"{called} is a milestone: it is done when everything it waits for is done, and cannot "
            f"be marked by hand",
        );
    }
    if i.marked == done {
        return [f"{called} is already {'done' if done else 'open'}"];
    }
    i.marked = done;
    return [f"{called} is now {'done' if done else 'open'}"];
}

impl add_holidays(plan: Plan, days: list[str]) -> list[str] {
    out: list[str] = [];
    for d in days {
        if d in plan.holidays {
            out.append(f"{d} is already a holiday");
        } else {
            plan.holidays.append(d);
            out.append(f"added holiday {d}");
        }
    }
    plan.holidays.sort();
    return out;
}

impl remove_holidays(plan: Plan, days: list[str]) -> list[str] {
    for d in days {
        if d not in plan.holidays {
            raise PlanError(f"{d} is not a holiday of this plan");
        }
    }
    for d in days {
        plan.holidays.remove(d);
    }
    return [f"removed holiday {d}" for d in days];
}

impl list_items(plan: Plan, open_only: bool) -> list[str] {
    rows: list[list[str]] = [];
    for i in items_of(plan) {
        if open_only and is_done(i) {
            continue;
        }
        rows.append([i.name, kind_of(i), size_text(i), status_of(i), who_text(i), i.title]);
    }
    if not rows {
        return ["no items"];
    }
    return columns(rows);
}

impl list_people(plan: Plan) -> list[str] {
    rows: list[list[str]] = [];
    for p in people_of(plan) {
        teams = [t.name for t in teams_of(plan) if p in [t ->:Member:->]];
        rows.append([p.name, ", ".join(teams) if teams else "no team"]);
    }
    if not rows {
        return ["no people"];
    }
    return columns(rows);
}

impl list_teams(plan: Plan) -> list[str] {
    rows: list[list[str]] = [];
    for t in teams_of(plan) {
        members = sorted([p.name for p in [t ->:Member:->]]);
        rows.append([t.name, ", ".join(members) if members else "no members"]);
    }
    if not rows {
        return ["no teams"];
    }
    return columns(rows);
}

impl list_holidays(plan: Plan) -> list[str] {
    if not plan.holidays {
        return ["no holidays"];
    }
    return list(plan.holidays);
}

impl show_item(plan: Plan, called: str) -> list[str] {
    i = find_item(plan, called);
    out: list[str] = [];
    if isinstance(i, Milestone) {
        out.append(f"{i.name}: milestone, takes no time, {status_of(i)}");
    } else {
        out.append(f"{i.name}: {kind_of(i)}, {days_text(duration_of(i))}, {status_of(i)}");
    }
    if i.title {
        out.append(f"title: {i.title}");
    }
    if isinstance(i, Task) {
        lead = lead_of(i);
        out.append(f"lead: {lead.name if lead is not None else 'nobody'}");
        helpers = [p.name for p in helpers_of(i)];
        out.append(f"helpers: {', '.join(helpers) if helpers else 'none'}");
    } elif isinstance(i, Approval) {
        who = approver_of(i);
        out.append(f"approver: {who.name if who is not None else 'nobody'}");
    } else {
        out.append("people: nobody (a milestone has nobody assigned)");
    }
    waits = waits_of(i);
    if waits {
        out.append("waits for:");
        out.extend(wait_rows([(wait_target(e), e) for e in waits]));
    } else {
        out.append("waits for: nothing");
    }
    waiters = waiters_of(i);
    if waiters {
        out.append("waited on by:");
        out.extend(wait_rows([(wait_source(e), e) for e in waiters]));
    } else {
        out.append("waited on by: nothing");
    }
    return out;
}

impl show_person(plan: Plan, who: str) -> list[str] {
    p = find_person(plan, who);
    out: list[str] = [p.name];
    teams = [t.name for t in teams_of(plan) if p in [t ->:Member:->]];
    out.append(f"teams: {', '.join(teams) if teams else 'none'}");
    rows: list[list[str]] = [];
    for i in items_of(plan) {
        if is_done(i) {
            continue;
        }
        role = role_of(p, i);
        if role {
            rows.append(["  " + i.name, kind_of(i), role]);
        }
    }
    if rows {
        out.append("open items:");
        out.extend(columns(rows));
    } else {
        out.append("open items: none");
    }
    return out;
}

impl role_of(p: Person, i: Item) -> str {
    if isinstance(i, Task) {
        if i in [p ->:Leads:->] {
            return "lead";
        }
        if i in [p ->:Helps:->] {
            return "helper";
        }
    }
    if isinstance(i, Approval) and i in [p ->:Approves:->] {
        return "approver";
    }
    return "";
}

impl show_team(plan: Plan, team_name: str) -> list[str] {
    t = find_team(plan, team_name);
    out: list[str] = [t.name];
    members = sorted([t ->:Member:->], key=lambda (p: Person) -> str { p.name });
    if not members {
        out.append("members: none");
        return out;
    }
    out.append("members:");
    rows: list[list[str]] = [];
    for p in members {
        leads = len([i for i in [p ->:Leads:->] if not is_done(i)]);
        rows.append(["  " + p.name, f"leads {leads} open item{'' if leads == 1 else 's'}"]);
    }
    out.extend(columns(rows));
    return out;
}

impl wait_rows(pairs: list[tuple[Item, WaitsFor]]) -> list[str] {
    rows: list[list[str]] = [];
    for (other, e) in pairs {
        gap = f"gap {e.gap}" if e.gap else "no gap";
        reason = f"\"{e.reason}\"" if e.reason else "";
        rows.append(["  " + other.name, kind_of(other), status_of(other), gap, reason]);
    }
    return columns(rows);
}

impl assign(plan: Plan, called: str, who: str, role: str | None) -> list[str] {
    i = find_item(plan, called);
    p = find_person(plan, who);
    if isinstance(i, Milestone) {
        raise PlanError(f"{called} is a milestone: a milestone has nobody assigned");
    }
    if isinstance(i, Approval) {
        if role is not None and role != "approver" {
            raise PlanError(f"{called} is an approval: it has one approver, not a {role}");
        }
        old = approver_of(i);
        if old is p {
            return [f"{who} is already the approver of {called}"];
        }
        if old is not None {
            old del ->:Approves:-> i;
        }
        p +>:Approves:+> i;
        if old is not None {
            return [f"{who} is now the approver of {called} (was {old.name})"];
        }
        return [f"{who} is now the approver of {called}"];
    }
    if not isinstance(i, Task) {
        raise PlanError(f"{called} cannot have people assigned");
    }
    if role == "approver" {
        raise PlanError(f"{called} is a task: it has a lead and helpers, not an approver");
    }
    if role == "helper" {
        if i in [p ->:Helps:->] {
            return [f"{who} is already a helper on {called}"];
        }
        moved = i in [p ->:Leads:->];
        if moved {
            p del ->:Leads:-> i;
        }
        p +>:Helps:+> i;
        if moved {
            return [f"{who} is now a helper on {called} (was its lead; it has no lead now)"];
        }
        return [f"{who} is now a helper on {called}"];
    }
    lead = lead_of(i);
    if lead is p {
        return [f"{who} is already the lead on {called}"];
    }
    if lead is not None {
        raise PlanError(
            f"{called} already has a lead, {lead.name}; a task has one lead at most (unassign "
            f"{lead.name} first)",
        );
    }
    moved = i in [p ->:Helps:->];
    if moved {
        p del ->:Helps:-> i;
    }
    p +>:Leads:+> i;
    if moved {
        return [f"{who} is now the lead on {called} (was a helper)"];
    }
    return [f"{who} is now the lead on {called}"];
}

impl unassign(plan: Plan, called: str, who: str) -> list[str] {
    i = find_item(plan, called);
    p = find_person(plan, who);
    if isinstance(i, Approval) {
        raise PlanError(
            f"{called} is an approval and must keep exactly one approver; assign another person to "
            f"replace {who}",
        );
    }
    if isinstance(i, Task) {
        if i in [p ->:Leads:->] {
            p del ->:Leads:-> i;
            return [f"{who} is no longer the lead on {called}"];
        }
        if i in [p ->:Helps:->] {
            p del ->:Helps:-> i;
            return [f"{who} is no longer a helper on {called}"];
        }
    }
    raise PlanError(f"{who} is not on {called}");
}

impl add_wait(plan: Plan, called: str, on: str, gap: int, reason: str) -> list[str] {
    a = find_item(plan, called);
    b = find_item(plan, on);
    for e in waits_of(a) {
        if wait_target(e) is b {
            e.gap = gap;
            e.reason = reason;
            return [f"{called} already waits for {on}; gap and reason updated"];
        }
    }
    loop = loop_if_waits(a, b);
    if loop {
        raise PlanError(
            f"refused: if {called} waited for {on} there would be a loop: {loop_text(loop)} (each "
            f"waits for the next)",
        );
    }
    a +>:WaitsFor(gap=gap, reason=reason):+> b;
    note = f" with a gap of {days_text(gap)}" if gap else "";
    return [f"{called} now waits for {on}{note}"];
}

impl remove_wait(plan: Plan, called: str, on: str) -> list[str] {
    a = find_item(plan, called);
    b = find_item(plan, on);
    if b not in [a ->:WaitsFor:->] {
        raise PlanError(f"{called} does not wait for {on}");
    }
    a del ->:WaitsFor:-> b;
    return [f"{called} no longer waits for {on}"];
}

impl steps_text(n: int) -> str {
    return "1 step" if n == 1 else f"{n} steps";
}

impl chain_rows(found: list[tuple[Item, int]]) -> list[str] {
    return columns([[i.name, kind_of(i), status_of(i), steps_text(n)] for (i, n) in found]);
}

impl show_blocked_by(plan: Plan, called: str) -> list[str] {
    i = find_item(plan, called);
    found = blocked_by(i);
    if not found {
        return [f"{called} waits for nothing: it can start as soon as the project does"];
    }
    return chain_rows(found);
}

impl show_impact(plan: Plan, called: str) -> list[str] {
    i = find_item(plan, called);
    found = impact(i);
    if not found {
        return [f"nothing moves if {called} slips"];
    }
    return chain_rows(found);
}

impl show_ready(plan: Plan) -> list[str] {
    found = ready_items(plan);
    if not found {
        return ["nothing is ready: every open item waits for something still open"];
    }
    return columns([[i.name, kind_of(i), size_text(i), who_text(i)] for i in found]);
}

impl show_unowned(plan: Plan, called: str) -> list[str] {
    i = find_item(plan, called);
    hit = nearest_unowned(i);
    if hit is None {
        return [f"every open item that {called} waits on has someone on it"];
    }
    (item, n) = hit;
    missing = "no approver" if isinstance(item, Approval) else "no lead";
    return columns([[item.name, kind_of(item), status_of(item), steps_text(n), missing]]);
}

impl show_schedule(plan: Plan, what_if: str | None, extra: int) -> list[str] {
    start = parse_day(plan.start);
    if start is None {
        raise PlanError(
            f"the plan's start date '{plan.start}' is not a date (run: planboard check)"
        );
    }
    cal = calendar_from(start, plan.holidays);
    slower: Item | None = None;
    if what_if is not None {
        slower = find_item(plan, what_if);
        if isinstance(slower, Milestone) {
            raise PlanError(
                f"{what_if} is a milestone: it takes no time, so it cannot take longer"
            );
        }
        if is_done(slower) {
            raise PlanError(f"{what_if} is done already: it cannot take longer");
        }
    }
    sched = schedule_of(plan, slower, extra);
    out: list[str] = [];
    if slower is not None {
        out.append(
            f"what if {slower.name} took {extra} more working day{'' if extra == 1 else 's'} "
            f"({duration_of(slower) + extra} instead of {duration_of(slower)}):",
        );
    }
    out.append(f"{plan.project}: starts {day_text(cal.day(0))}");
    if not sched.slots {
        out.append("every item is done: nothing left to schedule");
        return out;
    }
    rows: list[list[str]] = [["", "item", "kind", "days", "start", "finish", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if s.slack == 0 else "",
            s.item.name,
            kind_of(s.item),
            str(s.length),
            day_text(start_day(cal, s)),
            day_text(finish_day(cal, s)),
            str(s.slack),
        ]);
    }
    out.extend(columns(rows));
    out.append(f"project finishes {day_text(end_day(cal, sched))}, after {days_text(sched.end)}");
    if slower is not None {
        base = schedule_of(plan);
        moved = sched.end - base.end;
        was = day_text(end_day(cal, base));
        if moved == 0 {
            out.append(f"the finish does not move: still {was} ({slower.name} has room to slip)");
        } else {
            later = (end_day(cal, sched) - end_day(cal, base)).days;
            out.append(
                f"the finish moves by {days_text(moved)} ({later} calendar days): from {was} to "
                f"{day_text(end_day(cal, sched))}",
            );
        }
    }
    out.append("* on the longest chain: no room to slip (slack is in working days)");
    return out;
}

impl problems_in(loaded: Loaded) -> list[str] {
    out = list(loaded.problems);
    for loop in loops_in(loaded.plan) {
        out.append(f"loop: {loop_text(loop)} (each waits for the next)");
    }
    return out;
}
