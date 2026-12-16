impl Session.say(line: str) {
    self.out.append(line);
}

impl table(rows: list[list[str]]) -> list[str] {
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
        cells: list[str] = [];
        for (i, cell) in enumerate(row) {
            cells.append(cell if i == len(row) - 1 else cell.ljust(widths[i]));
        }
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl days(n: int) -> str {
    return "1 day" if n == 1 else f"{n} days";
}

impl length_of(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "no time";
    }
    return days(it.duration());
}

impl state_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl people_on(it: Item) -> str {
    parts: list[str] = [];
    lead = lead_of(it);
    if lead is not None {
        parts.append(f"lead {lead.name}");
    }
    helpers = helpers_of(it);
    if helpers {
        parts.append("helpers " + ", ".join([p.name for p in helpers]));
    }
    approver = approver_of(it);
    if approver is not None {
        parts.append(f"approver {approver.name}");
    }
    return "; ".join(parts);
}

impl cmd_init(args: any, s: Session) {
    if os.path.exists(s.path) and not args.force {
        raise PlanError(f"{s.path} is there already: give --force to replace it");
    }
    project: str = args.project;
    start: str = args.start;
    new_plan(project, start);
    save_plan(s.path);
    s.say(f"started plan '{project}' in {s.path}, starting {start}");
}

impl cmd_info(s: Session) {
    plan = the_plan();
    s.say(f"project: {plan.project}");
    s.say(f"start: {plan.start}");
    s.say("holidays: " + (", ".join(sorted(plan.holidays)) if plan.holidays else "none"));
    items = all_items();
    open_count = len([it for it in items if not is_done(it)]);
    s.say(f"items: {len(items)} ({open_count} open)");
    s.say(f"people: {len(all_people())}");
    s.say(f"teams: {len(all_teams())}");
}

impl cmd_add_person(args: any, s: Session) {
    name: str = args.name;
    if find_person(name) is not None {
        raise PlanError(f"there is a person named '{name}' already");
    }
    root ++> Person(name=name);
    s.say(f"added person {name}");
}

impl cmd_add_team(args: any, s: Session) {
    name: str = args.name;
    if find_team(name) is not None {
        raise PlanError(f"there is a team named '{name}' already");
    }
    root ++> Team(name=name);
    s.say(f"added team {name}");
}

impl cmd_join(args: any, s: Session) {
    p = need_person(args.person);
    t = need_team(args.team);
    if p in [t ->:Member:->] {
        s.say(f"{p.name} is in team {t.name} already");
        return;
    }
    t +>:Member:+> p;
    s.say(f"{p.name} is now in team {t.name}");
}

impl cmd_leave(args: any, s: Session) {
    p = need_person(args.person);
    t = need_team(args.team);
    if p not in [t ->:Member:->] {
        raise PlanError(f"{p.name} is not in team {t.name}");
    }
    t del ->:Member:-> p;
    s.say(f"{p.name} is no longer in team {t.name}");
}

impl fresh_name(name: str) -> str {
    if find_item(name) is not None {
        raise PlanError(f"there is an item named '{name}' already");
    }
    return name;
}

impl cmd_add_task(args: any, s: Session) {
    name = fresh_name(args.name);
    est: int = args.estimate;
    root ++> Task(name=name, seq=next_seq(), estimate=est);
    s.say(f"added task {name} ({days(est)})");
}

impl cmd_add_approval(args: any, s: Session) {
    name = fresh_name(args.name);
    approver = need_person(args.approver);
    it = root ++> Approval(name=name, seq=next_seq());
    approver +>:Approves:+> it;
    s.say(f"added approval {name}, approved by {approver.name}");
}

impl cmd_add_milestone(args: any, s: Session) {
    name = fresh_name(args.name);
    root ++> Milestone(name=name, seq=next_seq());
    s.say(f"added milestone {name}");
}

impl cmd_done(args: any, s: Session) {
    it = need_item(args.item);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done {
        s.say(f"{it.name} is done already");
        return;
    }
    it.done = True;
    s.say(f"{it.name} is done");
}

impl cmd_reopen(args: any, s: Session) {
    it = need_item(args.item);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is open while anything it waits for is open"
        );
    }
    if not it.done {
        s.say(f"{it.name} is open already");
        return;
    }
    it.done = False;
    s.say(f"{it.name} is open again");
}

impl cmd_items(s: Session) {
    items = all_items();
    if not items {
        s.say("no items yet");
        return;
    }
    rows: list[list[str]] = [];
    for it in items {
        rows.append([it.name, it.kind(), length_of(it), state_of(it), people_on(it)]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl cmd_people(s: Session) {
    people = all_people();
    if not people {
        s.say("no people yet");
        return;
    }
    rows: list[list[str]] = [];
    for p in people {
        teams = teams_of(p);
        rows.append([
            p.name,
            ("teams " + ", ".join([t.name for t in teams])) if teams else "no team",
        ]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl cmd_teams(s: Session) {
    teams = all_teams();
    if not teams {
        s.say("no teams yet");
        return;
    }
    rows: list[list[str]] = [];
    for t in teams {
        members = members_of(t);
        rows.append([
            t.name,
            ("members " + ", ".join([p.name for p in members])) if members else "no members",
        ]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl link_rows(links: list[Link]) -> list[str] {
    rows: list[list[str]] = [];
    for l in links {
        rows.append([
            l.other.name,
            l.other.kind(),
            state_of(l.other),
            f"gap {days(l.gap)}" if l.gap else "no gap",
            l.reason,
        ]);
    }
    return ["  " + line for line in table(rows)];
}

impl cmd_show(args: any, s: Session) {
    it = need_item(args.item);
    s.say(f"{it.name}: {it.kind()}, {length_of(it)}, {state_of(it)}");
    if isinstance(it, Milestone) {
        s.say("people: nobody (a milestone has nobody assigned)");
    } elif isinstance(it, Approval) {
        approver = approver_of(it);
        s.say("approver: " + (approver.name if approver is not None else "none"));
    } else {
        lead = lead_of(it);
        s.say("lead: " + (lead.name if lead is not None else "none"));
        helpers = helpers_of(it);
        s.say("helpers: " + (", ".join([p.name for p in helpers]) if helpers else "none"));
    }
    before = waits_for(it);
    if before {
        s.say("waits for:");
        for line in link_rows(before) {
            s.say(line);
        }
    } else {
        s.say("waits for: nothing");
    }
    after = waited_on_by(it);
    if after {
        s.say("waited on by:");
        for line in link_rows(after) {
            s.say(line);
        }
    } else {
        s.say("waited on by: nothing");
    }
}

impl need_task(it: Item) -> Task {
    if isinstance(it, Task) {
        return it;
    }
    if isinstance(it, Approval) {
        raise PlanError(
            f"{it.name} is an approval: it has one approver and nobody else (set it with "
            f"`planboard approver`)",
        );
    }
    raise PlanError(f"{it.name} is a milestone: a milestone has nobody assigned");
}

impl cmd_assign(args: any, s: Session) {
    task = need_task(need_item(args.item));
    p = need_person(args.person);
    role: str = args.role;
    lead = lead_of(task);
    if role == "lead" {
        if lead is p {
            s.say(f"{p.name} leads {task.name} already");
            return;
        }
        if p in [task <-:Helps:<-] {
            p del ->:Helps:-> task;
        }
        if lead is not None {
            lead del ->:Leads:-> task;
            s.say(f"{p.name} replaces {lead.name} as lead of {task.name}");
        } else {
            s.say(f"{p.name} leads {task.name}");
        }
        p +>:Leads:+> task;
        return;
    }
    if lead is p {
        raise PlanError(
            f"{p.name} leads {task.name}: a person is its lead or a helper, not both (`planboard "
            f"unassign` first)",
        );
    }
    if p in [task <-:Helps:<-] {
        s.say(f"{p.name} helps on {task.name} already");
        return;
    }
    p +>:Helps:+> task;
    s.say(f"{p.name} helps on {task.name}");
}

impl cmd_unassign(args: any, s: Session) {
    it = need_item(args.item);
    p = need_person(args.person);
    if p in [it <-:Leads:<-] {
        p del ->:Leads:-> it;
        s.say(f"{p.name} no longer leads {it.name}");
    } elif p in [it <-:Helps:<-] {
        p del ->:Helps:-> it;
        s.say(f"{p.name} no longer helps on {it.name}");
    } elif p in [it <-:Approves:<-] {
        raise PlanError(
            f"{p.name} approves {it.name}: an approval always has one approver, so name another "
            f"with `planboard approver`",
        );
    } else {
        raise PlanError(f"{p.name} is not on {it.name}");
    }
}

impl cmd_approver(args: any, s: Session) {
    it = need_item(args.item);
    if not isinstance(it, Approval) {
        raise PlanError(f"{it.name} is a {it.kind()}: only an approval has an approver");
    }
    p = need_person(args.person);
    old = approver_of(it);
    if old is p {
        s.say(f"{p.name} approves {it.name} already");
        return;
    }
    if old is not None {
        old del ->:Approves:-> it;
    }
    p +>:Approves:+> it;
    s.say(f"{p.name} approves {it.name}");
}

impl cmd_wait(args: any, s: Session) {
    it = need_item(args.item);
    on = need_item(args.on);
    gap: int = args.gap;
    reason: str = args.reason;
    for e in [edge it ->:Waits:-> on] {
        e.gap = gap;
        e.reason = reason;
        s.say(f"{it.name} waits for {on.name}, now with {'gap ' + days(gap) if gap else 'no gap'}");
        return;
    }
    cyc = wait_would_loop(it, on);
    if cyc {
        raise PlanError(
            f"{it.name} cannot wait for {on.name}: that would make a loop: {loop_text(cyc)}"
        );
    }
    it +>:Waits(gap=gap, reason=reason):+> on;
    s.say(f"{it.name} waits for {on.name}" + (f" with gap {days(gap)}" if gap else ""));
}

impl cmd_unwait(args: any, s: Session) {
    it = need_item(args.item);
    on = need_item(args.on);
    if on not in [it ->:Waits:->] {
        raise PlanError(f"{it.name} does not wait for {on.name}");
    }
    it del ->:Waits:-> on;
    s.say(f"{it.name} no longer waits for {on.name}");
}

impl roles_of(p: Person) -> list[list[str]] {
    rows: list[list[str]] = [];
    for it in all_items() {
        if is_done(it) {
            continue;
        }
        role = "";
        if p in [it <-:Leads:<-] {
            role = "lead";
        } elif p in [it <-:Helps:<-] {
            role = "helper";
        } elif p in [it <-:Approves:<-] {
            role = "approver";
        }
        if role {
            rows.append([it.name, it.kind(), role]);
        }
    }
    return rows;
}

impl cmd_person(args: any, s: Session) {
    p = need_person(args.name);
    s.say(p.name);
    teams = teams_of(p);
    s.say("teams: " + (", ".join([t.name for t in teams]) if teams else "none"));
    rows = roles_of(p);
    if not rows {
        s.say("open items: none");
        return;
    }
    s.say("open items:");
    for line in table(rows) {
        s.say("  " + line);
    }
}

impl open_leads(p: Person) -> int {
    return len([it for it in [p ->:Leads:->] if not is_done(it)]);
}

impl cmd_team(args: any, s: Session) {
    t = need_team(args.name);
    s.say(t.name);
    members = members_of(t);
    if not members {
        s.say("members: none");
        return;
    }
    s.say("members:");
    rows: list[list[str]] = [];
    for p in members {
        n = open_leads(p);
        rows.append([p.name, "leads 1 open item" if n == 1 else f"leads {n} open items"]);
    }
    for line in table(rows) {
        s.say("  " + line);
    }
}

impl cmd_add_holiday(args: any, s: Session) {
    plan = the_plan();
    day: str = args.date;
    if day in plan.holidays {
        s.say(f"{day} is a holiday already");
        return;
    }
    plan.holidays.append(day);
    plan.holidays.sort();
    weekend = date.fromisoformat(day).weekday() >= 5;
    s.say(
        f"{day} is a holiday"
            + (" (it is a weekend day, so no working day is lost)" if weekend else ""),
    );
}

impl cmd_remove_holiday(args: any, s: Session) {
    plan = the_plan();
    day: str = args.date;
    if day not in plan.holidays {
        raise PlanError(f"{day} is not a holiday in the plan");
    }
    plan.holidays.remove(day);
    s.say(f"{day} is no longer a holiday");
}
