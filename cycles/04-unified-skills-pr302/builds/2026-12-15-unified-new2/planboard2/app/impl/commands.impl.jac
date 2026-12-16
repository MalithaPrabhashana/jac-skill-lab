impl Outcome.say(line: str) {
    self.out.append(line);
}

impl run_cli(argv: list[str]) -> Outcome {
    o = Outcome();
    a = Args();
    try {
        a = parse_args(argv);
    } except UsageError as e {
        named = [t for t in argv if spec_named(t) is not None];
        where = f"planboard {named[0]}" if named else "planboard";
        o.err.append(f"{where}: {e}");
        o.err.append(f"Try '{where} --help'.");
        o.code = 2;
        return o;
    }
    if a.help or not a.command {
        found = spec_named(a.command);
        if found is not None {
            o.say(command_help(found));
        } else {
            o.say(main_help());
        }
        if not a.help {
            o.code = 2;
        }
        return o;
    }
    try {
        dispatch(a, o);
    } except UsageError as e {
        o.err.append(f"planboard {a.command}: {e}");
        o.err.append(f"Try 'planboard {a.command} --help'.");
        o.code = 2;
    } except PlanError as e {
        o.err.append(f"planboard {a.command}: {e}");
        o.code = 1;
    }
    return o;
}

impl dispatch(a: Args, o: Outcome) {
    match a.command {
        case "init":
            cmd_init(a, o);
        case "add":
            cmd_add(a, o);
        case "join":
            cmd_join(a, o);
        case "leave":
            cmd_leave(a, o);
        case "assign":
            cmd_assign(a, o);
        case "unassign":
            cmd_unassign(a, o);
        case "wait":
            cmd_wait(a, o);
        case "unwait":
            cmd_unwait(a, o);
        case "done":
            cmd_done(a, o);
        case "list":
            cmd_list(a, o);
        case "show":
            cmd_show(a, o);
        case "blocked-by":
            cmd_chain(a, o, True);
        case "impact":
            cmd_chain(a, o, False);
        case "ready":
            cmd_ready(a, o);
        case "unowned":
            cmd_unowned(a, o);
        case "schedule":
            cmd_schedule(a, o);
        case "check":
            cmd_check(a, o);
        case _:
            raise UsageError(f"unknown command '{a.command}'");
    }
}

impl open_plan(a: Args, o: Outcome, changing: bool) {
    problems = load_file(a.file) + loop_problems();
    if not problems {
        return;
    }
    count = f"{len(problems)} problem" + ("" if len(problems) == 1 else "s");
    count += ", first: " + problems[0];
    if changing {
        raise PlanError(
            f"{a.file} has {count}; fix them before changing the plan (see 'planboard check')"
        );
    }
    o.err.append(
        f"warning: {a.file} has {count}; answers may be incomplete (see 'planboard check')"
    );
}

impl check_name(what: str, called: str) -> str {
    clean = called.strip();
    if not clean {
        raise UsageError(f"a {what} needs a name");
    }
    if clean.startswith("-") {
        raise UsageError(f"a {what} name cannot start with '-': {clean}");
    }
    if "\n" in clean or "\t" in clean {
        raise UsageError(f"a {what} name must be on one line");
    }
    return clean;
}

impl whole_number(option: str, text: str, least: int) -> int {
    n = 0;
    try {
        n = int(text.strip());
    } except ValueError {
        raise UsageError(f"{option} must be a whole number, not '{text}'");
    }
    if n < least {
        raise UsageError(f"{option} must be {least} or more, not {n}");
    }
    if n > 10000 {
        raise UsageError(f"{option} must be 10000 or less, not {n}");
    }
    return n;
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

impl days_text(n: int) -> str {
    return f"{n} working day" + ("" if n == 1 else "s");
}

impl item_line(item: Item) -> list[str] {
    size = "";
    if isinstance(item, Task) {
        size = days_text(item.estimate);
    } elif isinstance(item, Approval) {
        size = days_text(1);
    }
    return [item.name, kind_of(item), "done" if is_done(item) else "open", size, people_text(item)];
}

impl people_text(item: Item) -> str {
    parts: list[str] = [];
    if isinstance(item, Approval) {
        approver = approver_of(item);
        parts.append(f"approver {approver.name}" if approver is not None else "no approver");
    } elif isinstance(item, Task) {
        lead = lead_of(item);
        parts.append(f"lead {lead.name}" if lead is not None else "no lead");
        helpers = helpers_of(item);
        if helpers {
            parts.append("helpers " + ", ".join([h.name for h in helpers]));
        }
    }
    return "; ".join(parts);
}

impl cmd_init(a: Args, o: Outcome) {
    title = check_name("project", a.positionals[0]);
    start = a.value("--start");
    if start is None {
        raise UsageError("init needs --start DATE");
    }
    try {
        parse_date(start);
    } except ValueError as e {
        raise UsageError(f"--start: {e}");
    }
    if os.path.exists(a.file) and not a.has_flag("--force") {
        raise PlanError(f"{a.file} already holds a plan; use --force to replace it");
    }
    new_plan(title, start);
    save_file(a.file);
    first = calendar_for(start, []).day(0);
    o.say(f"Started plan '{title}' in {a.file}: work starts {show_date(first)}.");
}

impl cmd_add(a: Args, o: Outcome) {
    kind = a.positionals[0];
    if kind not in ["person", "team", "task", "approval", "milestone", "holiday"] {
        raise UsageError(
            f"cannot add a '{kind}': KIND is person, team, task, approval, milestone or holiday"
        );
    }
    for option in ["--estimate", "--approver"] {
        wanted = (option == "--estimate" and kind == "task")
            or (option == "--approver" and kind == "approval");
        if a.value(option) is not None and not wanted {
            raise UsageError(f"a {kind} takes no {option}");
        }
    }
    estimate = 0;
    if kind == "task" {
        given = a.value("--estimate");
        if given is None {
            raise UsageError("a task needs --estimate DAYS");
        }
        estimate = whole_number("--estimate", given, 1);
    }
    if kind == "approval" and a.value("--approver") is None {
        raise UsageError("an approval needs --approver PERSON");
    }
    called = "";
    if kind == "holiday" {
        try {
            parse_date(a.positionals[1]);
        } except ValueError as e {
            raise UsageError(str(e));
        }
        called = a.positionals[1];
    } else {
        called = check_name(kind, a.positionals[1]);
    }
    open_plan(a, o, True);
    if kind == "person" {
        if person_named(called) is not None {
            raise PlanError(f"there is already a person named '{called}'");
        }
        root ++> Person(name=called);
        o.say(f"Added person {called}.");
    } elif kind == "team" {
        if team_named(called) is not None {
            raise PlanError(f"there is already a team named '{called}'");
        }
        root ++> Team(name=called);
        o.say(f"Added team {called}.");
    } elif kind == "holiday" {
        p = project();
        day = parse_date(called);
        if called in p.holidays {
            raise PlanError(f"{show_date(day)} is already a holiday");
        }
        p.holidays.append(called);
        p.holidays.sort();
        note = " (a weekend day, so nothing changes)" if day.weekday() >= 5 else "";
        o.say(f"Added holiday {show_date(day)}{note}.");
    } else {
        if item_named(called) is not None {
            raise PlanError(f"there is already an item named '{called}'");
        }
        if kind == "task" {
            root ++> Task(name=called, estimate=estimate);
            o.say(f"Added task {called} ({days_text(estimate)}).");
        } elif kind == "approval" {
            approver = find_person(str(a.value("--approver")));
            approval = root ++> Approval(name=called);
            approver +>:Approves:+> approval;
            o.say(f"Added approval {called} (approver {approver.name}, 1 working day).");
        } else {
            root ++> Milestone(name=called);
            o.say(f"Added milestone {called}.");
        }
    }
    save_file(a.file);
}

impl cmd_join(a: Args, o: Outcome) {
    open_plan(a, o, True);
    person = find_person(a.positionals[0]);
    team = find_team(a.positionals[1]);
    if team in [person ->:MemberOf:->] {
        o.say(f"{person.name} is already in team {team.name}.");
        return;
    }
    person +>:MemberOf:+> team;
    save_file(a.file);
    o.say(f"{person.name} is now in team {team.name}.");
}

impl cmd_leave(a: Args, o: Outcome) {
    open_plan(a, o, True);
    person = find_person(a.positionals[0]);
    team = find_team(a.positionals[1]);
    if team not in [person ->:MemberOf:->] {
        raise PlanError(f"{person.name} is not in team {team.name}");
    }
    person del ->:MemberOf:-> team;
    save_file(a.file);
    o.say(f"{person.name} has left team {team.name}.");
}

impl cmd_assign(a: Args, o: Outcome) {
    roles = [f for f in ["--lead", "--helper", "--approver"] if a.has_flag(f)];
    if len(roles) != 1 {
        raise UsageError("say the role with exactly one of --lead, --helper or --approver");
    }
    role = roles[0];
    open_plan(a, o, True);
    item = find_item(a.positionals[0]);
    person = find_person(a.positionals[1]);
    if isinstance(item, Milestone) {
        raise PlanError(f"{item.name} is a milestone: a milestone has nobody assigned");
    }
    if role == "--approver" {
        if not isinstance(item, Approval) {
            raise PlanError(f"{item.name} is a {kind_of(item)}: only an approval has an approver");
        }
        old = approver_of(item);
        if old is not None {
            if old is person {
                o.say(f"{person.name} is already the approver of {item.name}.");
                return;
            }
            old del ->:Approves:-> item;
        }
        person +>:Approves:+> item;
        save_file(a.file);
        o.say(f"{person.name} is now the approver of {item.name}.");
        return;
    }
    if not isinstance(item, Task) {
        raise PlanError(
            f"{item.name} is an approval: it has one approver and no lead or helpers (use "
            f"--approver)",
        );
    }
    lead = lead_of(item);
    if role == "--lead" {
        if lead is person {
            o.say(f"{person.name} already leads {item.name}.");
            return;
        }
        if lead is not None {
            raise PlanError(
                f"{item.name} already has a lead, {lead.name}; a task has one lead at most "
                f"(unassign {lead.name} first)",
            );
        }
        if person in [item <-:Helps:<-] {
            person del ->:Helps:-> item;
        }
        person +>:Leads:+> item;
        save_file(a.file);
        o.say(f"{person.name} now leads {item.name}.");
    } else {
        if lead is person {
            raise PlanError(
                f"{person.name} leads {item.name}; unassign them first to make them a helper"
            );
        }
        if person in [item <-:Helps:<-] {
            o.say(f"{person.name} already helps on {item.name}.");
            return;
        }
        person +>:Helps:+> item;
        save_file(a.file);
        o.say(f"{person.name} now helps on {item.name}.");
    }
}

impl cmd_unassign(a: Args, o: Outcome) {
    open_plan(a, o, True);
    item = find_item(a.positionals[0]);
    person = find_person(a.positionals[1]);
    if isinstance(item, Approval) and approver_of(item) is person {
        raise PlanError(
            f"{person.name} is the approver of {item.name}, and an approval keeps exactly one "
            f"approver: use 'assign {item.name} OTHER --approver' to change it",
        );
    }
    if isinstance(item, Task) and person in [item <-:Leads:<-] {
        person del ->:Leads:-> item;
        save_file(a.file);
        o.say(f"{person.name} no longer leads {item.name}.");
    } elif isinstance(item, Task) and person in [item <-:Helps:<-] {
        person del ->:Helps:-> item;
        save_file(a.file);
        o.say(f"{person.name} no longer helps on {item.name}.");
    } else {
        raise PlanError(f"{person.name} is not on {item.name}");
    }
}

impl cmd_wait(a: Args, o: Outcome) {
    gap = 0;
    given_gap = a.value("--gap");
    if given_gap is not None {
        gap = whole_number("--gap", given_gap, 0);
    }
    reason = a.value("--reason");
    open_plan(a, o, True);
    item = find_item(a.positionals[0]);
    on = find_item(a.positionals[1]);
    existing = [edge item ->:WaitsFor:-> on];
    if existing {
        link = existing[0];
        if given_gap is not None {
            link.gap = gap;
        }
        if reason is not None {
            link.reason = reason.strip();
        }
        save_file(a.file);
        o.say(f"{item.name} already waits for {on.name}; now {wait_text(link, on)}.");
        return;
    }
    loop = loop_if_waits(item, on);
    if loop {
        raise PlanError(
            f"{item.name} cannot wait for {on.name}: that would make a loop: {loop_text(loop)}"
        );
    }
    item +>:WaitsFor(gap=gap, reason=(reason or "").strip()):+> on;
    made = [edge item ->:WaitsFor:-> on][0];
    save_file(a.file);
    o.say(f"{item.name} now waits for {wait_text(made, on)}.");
}

impl cmd_unwait(a: Args, o: Outcome) {
    open_plan(a, o, True);
    item = find_item(a.positionals[0]);
    on = find_item(a.positionals[1]);
    if on not in [item ->:WaitsFor:->] {
        raise PlanError(f"{item.name} does not wait for {on.name}");
    }
    item del ->:WaitsFor:-> on;
    save_file(a.file);
    o.say(f"{item.name} no longer waits for {on.name}.");
}

impl cmd_done(a: Args, o: Outcome) {
    open_plan(a, o, True);
    item = find_item(a.positionals[0]);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"{item.name} is a milestone: it cannot be marked by hand, it is done as soon as "
            f"everything it waits for is done",
        );
    }
    if item.done {
        o.say(f"{item.name} was already done.");
        return;
    }
    item.done = True;
    save_file(a.file);
    o.say(f"Marked {item.name} done.");
    still = [wait_target(w).name for w in waits_out(item) if not is_done(wait_target(w))];
    if still {
        o.err.append(f"note: {item.name} waits for items still open: {', '.join(still)}");
    }
}

impl cmd_list(a: Args, o: Outcome) {
    what = a.positionals[0] if a.positionals else "items";
    if what not in ["items", "people", "teams", "holidays"] {
        raise UsageError(f"cannot list '{what}': choose items, people, teams or holidays");
    }
    open_plan(a, o, False);
    rows: list[list[str]] = [];
    if what == "items" {
        rows = [item_line(i) for i in all_items()];
    } elif what == "people" {
        for p in all_people() {
            teams = ", ".join([t.name for t in teams_of(p)]);
            rows.append([p.name, f"teams: {teams}" if teams else "no team"]);
        }
    } elif what == "teams" {
        for t in all_teams() {
            members = members_of(t);
            rows.append([
                t.name,
                f"{len(members)} member"
                    + ("" if len(members) == 1 else "s")
                    + (": " + ", ".join([m.name for m in members]) if members else ""),
            ]);
        }
    } else {
        for h in sorted(project().holidays) {
            rows.append([show_date(parse_date(h))]);
        }
    }
    if not rows {
        o.say(f"No {what} yet.");
        return;
    }
    o.out.extend(table(rows));
}

impl cmd_show(a: Args, o: Outcome) {
    kind = "item";
    called = a.positionals[0];
    if len(a.positionals) == 2 {
        kind = a.positionals[0];
        called = a.positionals[1];
        if kind not in ["item", "person", "team"] {
            raise UsageError(f"cannot show a '{kind}': choose item, person or team");
        }
    }
    open_plan(a, o, False);
    if kind == "person" {
        show_person(find_person(called), o);
    } elif kind == "team" {
        show_team(find_team(called), o);
    } else {
        show_item(find_item(called), o);
    }
}

impl show_item(item: Item, o: Outcome) {
    size = "";
    if isinstance(item, Task) {
        size = f", {days_text(item.estimate)}";
    } elif isinstance(item, Approval) {
        size = f", {days_text(1)}";
    } else {
        size = ", takes no time";
    }
    o.say(f"{item.name} ({kind_of(item)}{size})");
    status = "done" if is_done(item) else "open";
    if isinstance(item, Milestone) {
        status += " (done when everything it waits for is done)";
    }
    o.say(f"  status: {status}");
    if isinstance(item, Task) {
        lead = lead_of(item);
        o.say(f"  lead: {lead.name if lead is not None else '(none)'}");
        helpers = helpers_of(item);
        o.say(f"  helpers: {', '.join([h.name for h in helpers]) if helpers else '(none)'}");
    } elif isinstance(item, Approval) {
        approver = approver_of(item);
        o.say(f"  approver: {approver.name if approver is not None else '(none)'}");
    }
    before = waits_out(item);
    o.say("  waits for:" + ("" if before else " nothing"));
    for w in before {
        o.say("    " + wait_text(w, wait_target(w)));
    }
    after = waits_in(item);
    o.say("  waited on by:" + ("" if after else " nothing"));
    for w in after {
        o.say("    " + wait_text(w, wait_source(w)));
    }
}

impl wait_text(link: WaitsFor, other: Item) -> str {
    text = f"{other.name} [{'done' if is_done(other) else 'open'}]";
    if link.gap {
        text += f", gap {days_text(link.gap)}";
    }
    if link.reason {
        text += f", reason: {link.reason}";
    }
    return text;
}

impl show_person(person: Person, o: Outcome) {
    o.say(person.name);
    teams = teams_of(person);
    o.say(f"  teams: {', '.join([t.name for t in teams]) if teams else '(none)'}");
    rows: list[list[str]] = [];
    for item in all_items() {
        if is_done(item) {
            continue;
        }
        role = "";
        if person in [item <-:Leads:<-] {
            role = "lead";
        } elif person in [item <-:Helps:<-] {
            role = "helper";
        } elif person in [item <-:Approves:<-] {
            role = "approver";
        }
        if role {
            rows.append([item.name, kind_of(item), role]);
        }
    }
    o.say("  open items:" + ("" if rows else " none"));
    for line in table(rows) {
        o.say("    " + line);
    }
}

impl show_team(team: Team, o: Outcome) {
    o.say(team.name);
    members = members_of(team);
    o.say("  members:" + ("" if members else " none"));
    rows: list[list[str]] = [];
    for m in members {
        leads = len([t for t in [m ->:Leads:->] if not is_done(t)]);
        rows.append([m.name, f"leads {leads} open item" + ("" if leads == 1 else "s")]);
    }
    for line in table(rows) {
        o.say("    " + line);
    }
}

impl reached_rows(found: list[Reached]) -> list[list[str]] {
    rows: list[list[str]] = [];
    for r in found {
        rows.append([
            f"{r.steps} step" + ("" if r.steps == 1 else "s"),
            r.item.name,
            kind_of(r.item),
            "done" if is_done(r.item) else "open",
        ]);
    }
    return rows;
}

impl cmd_chain(a: Args, o: Outcome, backward: bool) {
    open_plan(a, o, False);
    item = find_item(a.positionals[0]);
    found = blocked_by(item) if backward else impact_of(item);
    if not found {
        if backward {
            o.say(f"Nothing: {item.name} waits for nothing.");
        } else {
            o.say(f"Nothing: no item waits for {item.name}.");
        }
        return;
    }
    o.out.extend(table(reached_rows(found)));
}

impl cmd_ready(a: Args, o: Outcome) {
    open_plan(a, o, False);
    found = ready_items();
    if not found {
        o.say("Nothing is ready: every open item waits for something still open.");
        return;
    }
    o.out.extend(table([[i.name, kind_of(i), people_text(i)] for i in found]));
}

impl cmd_unowned(a: Args, o: Outcome) {
    open_plan(a, o, False);
    item = find_item(a.positionals[0]);
    found = unowned_before(item);
    if found is None {
        o.say(f"None: every open item that {item.name} waits on has a lead.");
        return;
    }
    what = "approver" if isinstance(found.item, Approval) else "lead";
    steps = f"{found.steps} step" + ("" if found.steps == 1 else "s");
    o.say(f"{found.item.name} ({kind_of(found.item)}, {steps} away) is open and has no {what}.");
}

impl slot_dates(cal: Calendar, s: Slot) -> tuple[str, str] {
    if s.days == 0 {
        d = show_date(cal.day(s.start - 1 if s.start > 0 else 0));
        return (d, d);
    }
    return (show_date(cal.day(s.start)), show_date(cal.day(s.end - 1)));
}

impl finish_date(cal: Calendar, end: int) -> str {
    return show_date(cal.day(end - 1 if end > 0 else 0));
}

impl cmd_schedule(a: Args, o: Outcome) {
    longer = "";
    extra = 0;
    given = a.value("--if");
    if given is not None {
        (called, plus, amount) = given.rpartition("+");
        if not plus or not called.strip() {
            raise UsageError(f"--if takes ITEM+N, such as design+3, not '{given}'");
        }
        extra = whole_number("--if N", amount, 0);
        longer = called.strip();
    }
    open_plan(a, o, False);
    p = project();
    cal = calendar_for("2000-01-03", []);
    try {
        cal = calendar_for(p.start, p.holidays);
    } except ValueError {
        raise PlanError(f"the plan's start date '{p.start}' is not a date like 2027-01-04");
    }
    base = build_timeline();
    if given is not None {
        item = find_item(longer);
        if is_done(item) {
            raise PlanError(f"{item.name} is done, so it cannot slip");
        }
    }
    if not base.slots {
        o.say(f"Nothing to schedule: every item in {p.title} is done.");
        return;
    }
    shown = base;
    if given is not None {
        shown = build_timeline(longer, extra);
        item = find_item(longer);
        was = duration_of(item);
        o.say(
            f"Schedule for {p.title} as if {item.name} took {days_text(extra)} more ({was + extra} "
            f"instead of {was}):",
        );
    } else {
        o.say(f"Schedule for {p.title}, work starting {show_date(cal.day(0))}:");
    }
    rows: list[list[str]] = [["", "ITEM", "KIND", "START", "FINISH", "DAYS", "SLACK"]];
    for s in shown.slots {
        (first, last) = slot_dates(cal, s);
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            kind_of(s.item),
            first,
            last,
            str(s.days),
            str(s.slack),
        ]);
    }
    o.out.extend(table(rows));
    o.say(f"Project finishes {finish_date(cal, shown.end)}, after {days_text(shown.end)}.");
    o.say(
        "* on the longest chain: no room to slip. SLACK: working days an item can slip without "
        "moving the finish.",
    );
    if given is not None {
        moved = shown.end - base.end;
        if moved == 0 {
            room = base.slot_of(longer);
            spare = room.slack if room is not None else 0;
            o.say(
                f"The project finish does not move: still {finish_date(cal, base.end)} ({longer} "
                f"had {days_text(spare)} of slack).",
            );
        } else {
            o.say(
                f"The project finish moves {days_text(moved)} later: from "
                f"{finish_date(cal, base.end)} to {finish_date(cal, shown.end)}.",
            );
        }
    }
}

impl cmd_check(a: Args, o: Outcome) {
    problems = load_file(a.file) + loop_problems();
    if not problems {
        o.say(f"{a.file}: no problems found.");
        return;
    }
    o.out.extend(problems);
    o.say(f"{a.file}: {len(problems)} problem" + ("" if len(problems) == 1 else "s") + ".");
    o.code = 1;
}
