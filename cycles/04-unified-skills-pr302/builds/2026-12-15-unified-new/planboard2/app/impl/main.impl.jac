impl table(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths = [0] * max([len(r) for r in rows]);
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

impl days_text(n: int) -> str {
    return "1 working day" if n == 1 else f"{n} working days";
}

impl steps_text(n: int) -> str {
    return "1 step" if n == 1 else f"{n} steps";
}

impl state_of(it: Item) -> str {
    return "done" if is_finished(it) else "open";
}

impl item_size(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "-";
    }
    return f"{it.duration()}d";
}

impl names(people: list[Person]) -> str {
    return ", ".join([x.name for x in people]) or "-";
}

impl wait_rows(waits: list[Waits], forward: bool) -> list[str] {
    rows: list[list[str]] = [];
    for e in waits {
        other: Item = [e -->][0] if forward else [e <--][0];
        rows.append([
            other.name,
            other.kind(),
            state_of(other),
            f"gap {days_text(e.gap)}" if e.gap > 0 else "no gap",
            e.reason,
        ]);
    }
    return ["    " + line for line in table(rows)] or ["    nothing"];
}

impl link_lines(links: list[Link], empty: str) -> list[str] {
    rows = [[l.it.name, steps_text(l.steps), l.it.kind(), state_of(l.it)] for l in links];
    return table(rows) or [empty];
}

impl cmd_init(args: any) -> list[str] {
    path: str = args.file;
    if os.path.exists(path) {
        raise PlanError(f"{path} exists already; a new plan needs a file of its own");
    }
    p = new_project(args.name, args.start);
    write_raw(path, to_raw());
    return [f"started plan '{p.name}' in {path}, beginning {p.start}"];
}

impl cmd_add_person(args: any) -> list[str] {
    who = add_person(args.name);
    return [f"added person {who.name}"];
}

impl cmd_add_team(args: any) -> list[str] {
    t = add_team(args.name);
    return [f"added team {t.name}"];
}

impl cmd_join(args: any) -> list[str] {
    who = find_person(args.person);
    t = find_team(args.team);
    join_team(who, t);
    return [f"{who.name} is now in team {t.name}"];
}

impl cmd_leave(args: any) -> list[str] {
    who = find_person(args.person);
    t = find_team(args.team);
    leave_team(who, t);
    return [f"{who.name} is no longer in team {t.name}"];
}

impl cmd_add_task(args: any) -> list[str] {
    t = add_task(args.name, args.days);
    return [f"added task {t.name}, {days_text(t.duration())}"];
}

impl cmd_add_approval(args: any) -> list[str] {
    who = find_person(args.approver);
    a = add_approval(args.name, who);
    return [f"added approval {a.name}, approved by {who.name}"];
}

impl cmd_add_milestone(args: any) -> list[str] {
    m = add_milestone(args.name);
    return [f"added milestone {m.name}"];
}

impl cmd_add_holiday(args: any) -> list[str] {
    add_holiday(args.day);
    return [f"{parse_day(args.day).isoformat()} is a holiday"];
}

impl cmd_done(args: any) -> list[str] {
    it = find_item(args.item);
    mark_done(it);
    return [f"{it.name} is done"];
}

impl cmd_list(args: any) -> list[str] {
    what: str = args.what;
    if what == "people" {
        rows: list[list[str]] = [];
        for who in all_people() {
            teams = [t.name for t in [who <-:Member:<-]];
            rows.append([who.name, "teams: " + (", ".join(teams) or "-")]);
        }
        return table(rows) or ["no people"];
    }
    if what == "teams" {
        rows2: list[list[str]] = [];
        for t in all_teams() {
            rows2.append([t.name, "members: " + names([t ->:Member:->])]);
        }
        return table(rows2) or ["no teams"];
    }
    rows3: list[list[str]] = [];
    for it in all_items() {
        who = owner_of(it);
        role = "approver" if isinstance(it, Approval) else "lead";
        rows3.append([
            it.name,
            it.kind(),
            item_size(it),
            state_of(it),
            f"{role} {who.name}" if who is not None else "",
        ]);
    }
    return table(rows3) or ["no items"];
}

impl cmd_assign(args: any) -> list[str] {
    it = find_item(args.item);
    who = find_person(args.person);
    role: str = args.role;
    assign(it, who, role);
    if role == "helper" {
        return [f"{who.name} now helps on {it.name}"];
    }
    return [f"{who.name} is now the {role} of {it.name}"];
}

impl cmd_unassign(args: any) -> list[str] {
    it = find_item(args.item);
    who = find_person(args.person);
    unassign(it, who);
    return [f"{who.name} is no longer on {it.name}"];
}

impl cmd_wait(args: any) -> list[str] {
    it = find_item(args.item);
    before = find_item(args.before);
    gap: int = args.gap;
    reason: str = args.reason;
    add_wait(it, before, gap, reason.strip());
    line = f"{it.name} now waits for {before.name}";
    if gap > 0 {
        line += f", with a gap of {days_text(gap)}";
    }
    if reason.strip() {
        line += f" ({reason.strip()})";
    }
    return [line];
}

impl cmd_unwait(args: any) -> list[str] {
    it = find_item(args.item);
    before = find_item(args.before);
    remove_wait(it, before);
    return [f"{it.name} no longer waits for {before.name}"];
}

impl cmd_show(args: any) -> list[str] {
    it = find_item(args.item);
    lines = [f"{it.name} ({it.kind()}, {state_of(it)})"];
    if isinstance(it, Task) {
        lines.append(f"  estimate: {days_text(it.duration())}");
        lead = lead_of(it);
        lines.append(f"  lead: {lead.name if lead is not None else '-'}");
        lines.append(f"  helpers: {names(helpers_of(it))}");
    } elif isinstance(it, Approval) {
        lines.append(f"  takes: {days_text(1)}");
        appr = approver_of(it);
        lines.append(f"  approver: {appr.name if appr is not None else '-'}");
    } else {
        lines.append("  takes no time; done when everything it waits for is done");
    }
    lines.append("  waits for:");
    lines.extend(wait_rows([edge it ->:Waits:->], True));
    lines.append("  waited on by:");
    lines.extend(wait_rows([edge it <-:Waits:<-], False));
    return lines;
}

impl cmd_show_person(args: any) -> list[str] {
    who = find_person(args.person);
    teams = [t.name for t in [who <-:Member:<-]];
    lines = [who.name, "  teams: " + (", ".join(teams) or "-"), "  open items:"];
    rows = [[it.name, it.kind(), role] for (it, role) in open_roles(who)];
    lines.extend(["    " + line for line in table(rows)] or ["    none"]);
    return lines;
}

impl cmd_show_team(args: any) -> list[str] {
    t = find_team(args.team);
    lines = [t.name, "  members:"];
    rows: list[list[str]] = [];
    for who in [t ->:Member:->] {
        n = len([it for (it, role) in open_roles(who) if role == "lead"]);
        rows.append([who.name, "leads 1 open item" if n == 1 else f"leads {n} open items"]);
    }
    lines.extend(["    " + line for line in table(rows)] or ["    none"]);
    return lines;
}

impl cmd_blocked_by(args: any) -> list[str] {
    it = find_item(args.item);
    return link_lines(blocked_by(it), f"{it.name} waits for nothing");
}

impl cmd_impact(args: any) -> list[str] {
    it = find_item(args.item);
    return link_lines(impact(it), f"nothing waits for {it.name}");
}

impl cmd_ready(args: any) -> list[str] {
    rows: list[list[str]] = [];
    for it in ready_items() {
        who = owner_of(it);
        role = "approver" if isinstance(it, Approval) else "lead";
        rows.append([
            it.name,
            it.kind(),
            item_size(it),
            f"{role} {who.name}" if who is not None else "no lead",
        ]);
    }
    return table(rows) or ["nothing is ready to start"];
}

impl cmd_unowned(args: any) -> list[str] {
    it = find_item(args.item);
    found = unowned(it);
    if found is None {
        return [f"every open item {it.name} waits on has a lead"];
    }
    return [f"{found.it.name}  {steps_text(found.steps)} back  {found.it.kind()}, open, no lead"];
}

impl execute(argv: list[str]) -> Outcome {
    result = Outcome();
    p = build_parser();
    try {
        args: any = p.parse_args(argv);
    } except SystemExit as e {
        result.code = 0 if e.code == 0 or e.code is None else 2;
        return result;
    }
    command: str | None = args.command;
    if command is None {
        result.err = [
            p.format_usage().rstrip(),
            "planboard: error: name a command; `planboard --help` lists them",
        ];
        result.code = 2;
        return result;
    }
    path: str = args.file;
    try {
        clear_plan();
        if command not in ["init", "check"] {
            open_plan(path);
        }
        result.out = handlers[command](args);
        if command in changing {
            write_raw(path, to_raw());
        }
    } except Findings as e {
        result.out = e.lines;
        result.code = 1;
    } except PlanError as e {
        result.err = [f"planboard: error: {e}"];
        result.code = 1;
    }
    return result;
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl timeline_lines(line: Timeline, slipped: str) -> list[str] {
    rows: list[list[str]] = [];
    for s in line.slots {
        size = "-" if isinstance(s.it, Milestone) and s.length == 0 else f"{s.length}d";
        if s.it.name == slipped {
            size += " (slipped)";
        }
        room = "no room to slip" if s.slack() == 0 else f"{days_text(s.slack())} of room";
        rows.append([
            "*" if s.slack() == 0 else " ",
            s.it.name,
            s.it.kind(),
            day_text(line.cal.day(s.shown_start())),
            day_text(line.cal.day(s.shown_finish())),
            size,
            room,
        ]);
    }
    return table(rows);
}

impl cmd_schedule(args: any) -> list[str] {
    slip: tuple[str, int] | None = args.slip;
    p = project();
    extra: dict[str, int] = {};
    slipped = "";
    if slip is not None {
        (called, n) = slip;
        it = find_item(called);
        if is_finished(it) {
            raise PlanError(f"{it.name} is done already; only an open item can slip");
        }
        extra[it.name] = n;
        slipped = it.name;
    }
    base = plan_schedule({});
    cal = base.cal;
    holidays = len(cal.holidays);
    lines = [
        f"{p.name}: starts {day_text(cal.day(0))}; working days are Monday to Friday"
            + (f", less {holidays} holiday" + ("" if holidays == 1 else "s") if holidays else ""),
    ];
    if not base.slots {
        lines.append("everything is done: nothing is left to schedule");
        return lines;
    }
    line = plan_schedule(extra) if slipped else base;
    if slipped {
        lines.append(f"as if {slipped} took {days_text(extra[slipped])} more:");
    }
    lines.extend(timeline_lines(line, slipped));
    finish = line.finish_day();
    lines.append(f"project finishes {day_text(cal.day(finish))}, after {days_text(finish + 1)}");
    if slipped {
        before = base.finish_day();
        moved = finish - before;
        if moved == 0 {
            lines.append(f"the finish does not move: it stays {day_text(cal.day(before))}");
        } else {
            calendar_days = (cal.day(finish) - cal.day(before)).days;
            lines.append(
                f"the finish moves {days_text(moved)} later ("
                    + ("1 calendar day" if calendar_days == 1 else f"{calendar_days} calendar days")
                    + f"): from {day_text(cal.day(before))} to {day_text(cal.day(finish))}",
            );
        }
    }
    lines.append("* marks the longest chain: items with no room to slip");
    return lines;
}

impl open_plan(path: str) {
    raw = read_raw(path);
    bad = blocking_problems(raw);
    if bad {
        count = "a problem" if len(bad) == 1 else f"{len(bad)} problems";
        raise PlanError(
            f"{path} has {count} that planboard cannot work around, starting with: {bad[0].text}. "
            f"`planboard check` lists them all",
        );
    }
    build(raw);
}

impl cmd_check(args: any) -> list[str] {
    path: str = args.file;
    found = audit_plan(read_raw(path));
    if not found {
        return [f"{path}: no problems found"];
    }
    lines = [x.text for x in found];
    lines.append(f"{path}: " + ("1 problem" if len(found) == 1 else f"{len(found)} problems"));
    raise Findings(lines=lines);
}
