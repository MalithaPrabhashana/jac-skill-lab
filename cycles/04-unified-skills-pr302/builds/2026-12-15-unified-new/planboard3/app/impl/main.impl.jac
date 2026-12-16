impl emit(line: str) {
    out.append(line);
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl valid_date(text: str) -> str {
    d = parse_date(text);
    if d is None {
        raise UsageError(f"'{text}' is not a date like 2026-01-05");
    }
    return d.isoformat();
}

impl cmd_init(path: str, name: str, start: str) {
    day = valid_date(start);
    if os.path.exists(path) {
        raise PlanError(f"{path} already exists; planboard will not overwrite a plan");
    }
    new_plan(name, day);
    save(path);
    emit(f"started plan '{name}' in {path}, starting {day}");
}

impl cmd_add_person(path: str, name: str) {
    load(path);
    if person_named(name) is not None {
        raise PlanError(f"there is already a person named '{name}'");
    }
    root ++> Person(name=name);
    save(path);
    emit(f"added person {name}");
}

impl cmd_add_team(path: str, name: str) {
    load(path);
    if team_named(name) is not None {
        raise PlanError(f"there is already a team named '{name}'");
    }
    root ++> Team(name=name);
    save(path);
    emit(f"added team {name}");
}

impl cmd_join(path: str, who: str, team: str) {
    load(path);
    p = find_person(who);
    t = find_team(team);
    if p in members_of(t) {
        emit(f"{who} is already in {team}");
        return;
    }
    t +>:Member:+> p;
    save(path);
    emit(f"{who} joined {team}");
}

impl check_new_item(name: str) {
    if item_named(name) is not None {
        raise PlanError(f"there is already an item named '{name}'");
    }
}

impl cmd_add_task(path: str, name: str, estimate: int) {
    load(path);
    check_new_item(name);
    root ++> Task(name=name, estimate=estimate);
    save(path);
    emit(f"added task {name} ({plural(estimate, 'working day')})");
}

impl cmd_add_approval(path: str, name: str, approver: str) {
    load(path);
    check_new_item(name);
    p = find_person(approver);
    it = root ++> Approval(name=name);
    add_role(p, it, "approver");
    save(path);
    emit(f"added approval {name}, approved by {approver}");
}

impl cmd_add_milestone(path: str, name: str) {
    load(path);
    check_new_item(name);
    root ++> Milestone(name=name);
    save(path);
    emit(f"added milestone {name}");
}

impl cmd_done(path: str, name: str) {
    load(path);
    it = find_item(name);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{name}' is a milestone; it is done when everything it waits for is done, and cannot "
            f"be marked by hand",
        );
    }
    if it.done {
        emit(f"{name} is already done");
        return;
    }
    it.done = True;
    save(path);
    emit(f"marked {name} done");
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl item_line(it: Item) -> str {
    parts = [kind_of(it)];
    if isinstance(it, Task) {
        est = it.estimate;
        parts.append(plural(est, "working day") if est is not None else "no estimate");
    } elif isinstance(it, Approval) {
        parts.append("1 working day");
    }
    parts.append(status_of(it));
    lead = lead_of(it);
    if lead is not None {
        parts.append(f"lead {lead.name}");
    }
    approver = approver_of(it);
    if approver is not None {
        parts.append(f"approver {approver.name}");
    }
    return f"{it.name}  ({', '.join(parts)})";
}

impl cmd_list(path: str, what: str) {
    proj = load(path);
    if what == "items" {
        all_items = items();
        if not all_items {
            emit("no items yet");
        }
        for it in all_items {
            emit(item_line(it));
        }
    } elif what == "people" {
        ps = people();
        if not ps {
            emit("no people yet");
        }
        for p in ps {
            ts = [t.name for t in teams_of(p)];
            emit(f"{p.name}  (teams: {', '.join(ts) if ts else 'none'})");
        }
    } elif what == "teams" {
        all_teams = teams();
        if not all_teams {
            emit("no teams yet");
        }
        for t in all_teams {
            emit(f"{t.name}  ({plural(len(members_of(t)), 'member')})");
        }
    } else {
        if not proj.holidays {
            emit("no holidays");
        }
        for h in sorted(proj.holidays) {
            emit(h);
        }
    }
}

impl wait_text(e: WaitsFor, other: Item) -> str {
    extra: list[str] = [];
    if e.gap != 0 {
        extra.append(f"gap {plural(e.gap, 'working day')}");
    }
    if e.reason {
        extra.append(f"reason: {e.reason}");
    }
    tail = f"  ({'; '.join(extra)})" if extra else "";
    return f"    {other.name} [{status_of(other)}]{tail}";
}

impl cmd_show(path: str, name: str) {
    load(path);
    it = find_item(name);
    emit(it.name);
    emit(f"  kind: {kind_of(it)}");
    if isinstance(it, Task) {
        est = it.estimate;
        emit(f"  estimate: {plural(est, 'working day') if est is not None else 'none'}");
    } elif isinstance(it, Approval) {
        emit("  takes: 1 working day");
    } else {
        emit("  takes: no time");
    }
    if isinstance(it, Milestone) {
        emit(
            f"  status: {status_of(it)} (a milestone is done when everything it waits for is done)"
        );
    } else {
        emit(f"  status: {status_of(it)}");
    }
    roles = roles_on(it);
    if isinstance(it, Approval) {
        approvers = [p.name for (p, r) in roles if r == "approver"];
        emit(f"  approver: {', '.join(approvers) if approvers else 'none'}");
    } elif isinstance(it, Task) {
        leads = [p.name for (p, r) in roles if r == "lead"];
        helpers = [p.name for (p, r) in roles if r == "helper"];
        emit(f"  lead: {', '.join(leads) if leads else 'none'}");
        emit(f"  helpers: {', '.join(helpers) if helpers else 'none'}");
    }
    others = [f"{p.name} ({r})" for (p, r) in roles if isinstance(it, Milestone)];
    if others {
        emit(f"  people: {', '.join(others)}");
    }
    ws = waits(it);
    emit("  waits for:" if ws else "  waits for: nothing");
    for e in ws {
        emit(wait_text(e, edge_target(e)));
    }
    wb = waited_by(it);
    emit("  waited on by:" if wb else "  waited on by: nothing");
    for e in wb {
        emit(wait_text(e, edge_source(e)));
    }
}

impl cmd_person(path: str, name: str) {
    load(path);
    p = find_person(name);
    emit(p.name);
    ts = [t.name for t in teams_of(p)];
    emit(f"  teams: {', '.join(ts) if ts else 'none'}");
    open_roles = [(it, r) for (it, r) in roles_of(p) if not is_done(it)];
    emit("  open items:" if open_roles else "  open items: none");
    for (it, r) in open_roles {
        emit(f"    {it.name} ({kind_of(it)}, {r})");
    }
}

impl open_leads(p: Person) -> int {
    return len([it for (it, r) in roles_of(p) if r == "lead" and not is_done(it)]);
}

impl cmd_team(path: str, name: str) {
    load(path);
    t = find_team(name);
    emit(t.name);
    ms = members_of(t);
    emit("  members:" if ms else "  members: none");
    for p in ms {
        emit(f"    {p.name}  (leads {plural(open_leads(p), 'open item')})");
    }
}

impl cmd_holiday(path: str, day: str) {
    d = valid_date(day);
    proj = load(path);
    if d in proj.holidays {
        emit(f"{d} is already a holiday");
        return;
    }
    proj.holidays = sorted(proj.holidays + [d]);
    save(path);
    emit(f"added holiday {d}");
}

impl cmd_assign(path: str, who: str, name: str, role: str) {
    load(path);
    p = find_person(who);
    it = find_item(name);
    if not isinstance(it, Task) {
        raise PlanError(
            f"'{name}' is {'an approval' if isinstance(it, Approval) else 'a milestone'}; only "
            f"tasks take a lead or helpers",
        );
    }
    current = [r for (q, r) in roles_on(it) if q == p];
    if role in current {
        emit(f"{who} is already {role} on {name}");
        return;
    }
    if role == "lead" {
        lead = lead_of(it);
        if lead is not None {
            raise PlanError(
                f"'{name}' already has a lead, {lead.name}; a task has one lead at most"
            );
        }
    }
    p del ->:Role:-> it;
    add_role(p, it, role);
    save(path);
    was = f" (was {current[0]})" if current else "";
    emit(f"{who} is now {role} on {name}{was}");
}

impl cmd_unassign(path: str, who: str, name: str) {
    load(path);
    p = find_person(who);
    it = find_item(name);
    current = [r for (q, r) in roles_on(it) if q == p];
    if not current {
        raise PlanError(f"{who} is not on '{name}'");
    }
    if "approver" in current {
        raise PlanError(
            f"{who} is the approver of '{name}'; an approval keeps exactly one approver"
        );
    }
    p del ->:Role:-> it;
    save(path);
    emit(f"{who} is no longer {current[0]} on {name}");
}

impl cmd_wait(path: str, name: str, on: str, gap: int, reason: str) {
    load(path);
    it = find_item(name);
    other = find_item(on);
    existing = [e for e in waits(it) if edge_target(e) == other];
    if existing {
        e = existing[0];
        e.gap = gap;
        e.reason = reason;
        save(path);
        emit(f"{name} already waits for {on}; set its gap to {plural(gap, 'working day')}");
        return;
    }
    cycle = loop_if_waits(it, other);
    if cycle {
        raise PlanError(
            f"refused: if {name} waited for {on} the plan would have a loop: {loop_text(cycle)} "
            f"(each waits for the next)",
        );
    }
    add_wait(it, other, gap, reason);
    save(path);
    extra = f" with a gap of {plural(gap, 'working day')}" if gap else "";
    because = f" ({reason})" if reason else "";
    emit(f"{name} now waits for {on}{extra}{because}");
}

impl reached_line(r: Reached) -> str {
    return f"{r.item.name}  ({plural(r.steps, 'step')} away, {kind_of(r.item)}, "
        f"{status_of(r.item)})";
}

impl cmd_blocked_by(path: str, name: str) {
    load(path);
    it = find_item(name);
    found = blocked_by(it);
    if not found {
        emit(f"nothing holds {name} up: it waits for no items");
    }
    for r in found {
        emit(reached_line(r));
    }
}

impl cmd_impact(path: str, name: str) {
    load(path);
    it = find_item(name);
    found = impact(it);
    if not found {
        emit(f"nothing moves if {name} slips: no item waits for it");
    }
    for r in found {
        emit(reached_line(r));
    }
}

impl cmd_ready(path: str) {
    load(path);
    found = ready();
    if not found {
        emit("no open item can start today");
    }
    for it in found {
        emit(item_line(it));
    }
}

impl cmd_unowned(path: str, name: str) {
    load(path);
    it = find_item(name);
    r = unowned(it);
    if r is None {
        emit(f"every open item that {name} waits on has an owner");
        return;
    }
    who = "approver" if isinstance(r.item, Approval) else "lead";
    emit(f"{r.item.name}  ({plural(r.steps, 'step')} away, {kind_of(r.item)}, open, no {who})");
}

impl parse_slip(text: str) -> tuple[str, int] {
    (name, plus, count) = text.rpartition("+");
    if not plus or not name {
        raise UsageError(f"--if takes ITEM+N, such as design+2, not '{text}'");
    }
    try {
        n = int(count);
    } except ValueError {
        raise UsageError(f"--if takes ITEM+N with N a whole number of working days, not '{text}'");
    }
    if n < 0 {
        raise UsageError(f"--if takes ITEM+N with N of 0 or more, not '{text}'");
    }
    return (name, n);
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_lines(sched: Schedule) {
    if not sched.slots {
        emit("every item is done: nothing left to schedule");
        return;
    }
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            kind_of(s.item),
            day_text(sched.start_date(s)),
            day_text(sched.finish_date(s)),
            str(s.slack),
        ]);
    }
    widths = [max(len(r[i]) for r in rows) for i in range(6)];
    for r in rows {
        cells = [r[i].ljust(widths[i]) for i in range(6)];
        emit("  ".join(cells).rstrip());
    }
    emit("* is the longest chain: those items have no room to slip (slack is in working days)");
}

impl cmd_schedule(path: str, slip: str | None) {
    extra: dict[str, int] = {};
    if slip is not None {
        (name, n) = parse_slip(slip);
        load(path);
        it = find_item(name);
        if is_done(it) {
            raise PlanError(f"'{name}' is done, so it cannot slip");
        }
        extra[name] = n;
    } else {
        load(path);
    }
    proj = project();
    base = make_schedule({});
    sched = make_schedule(extra) if extra else base;
    hols = len(proj.holidays);
    emit(
        f"schedule for {proj.name}, from {day_text(sched.calendar.day(0))}, working Monday to "
        f"Friday less {plural(hols, 'holiday')}",
    );
    if slip is not None {
        (name, n) = parse_slip(slip);
        emit(f"as if {name} took {plural(n, 'more working day')}");
    }
    schedule_lines(sched);
    if not sched.slots {
        return;
    }
    emit(f"project finishes {day_text(sched.end_date())} ({plural(sched.end, 'working day')})");
    if slip is not None {
        moved = sched.end - base.end;
        if moved == 0 {
            emit(f"the project finish does not move: it stays {day_text(base.end_date())}");
        } else {
            emit(
                f"the project finish moves {plural(moved, 'working day')} later, from "
                f"{day_text(base.end_date())} to {day_text(sched.end_date())}",
            );
        }
    }
}

impl plan_problems -> list[str] {
    found = list(problems) + structure_problems();
    for cycle in all_loops() {
        found.append(f"loop: {loop_text(cycle)} (each waits for the next, so none can start)");
    }
    return found;
}

impl cmd_check(path: str) {
    load(path);
    found = plan_problems();
    if not found {
        emit(f"{path}: no problems found");
        return;
    }
    for p in found {
        emit(p);
    }
    raise PlanError(f"{path} has {plural(len(found), 'problem')}");
}

impl days_arg(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"'{text}' is negative; use 0 or more working days");
    }
    return n;
}

impl add_command(
    subs: any, name: str, summary: str, details: str, usage_example: str
) -> argparse.ArgumentParser {
    sp: argparse.ArgumentParser = subs.add_parser(
        name,
        help=summary,
        description=f"{summary}. {details}".strip(),
        epilog=f"example: {usage_example}",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sp.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    return sp;
}

impl build_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="planboard",
        description="Planboard keeps a project plan in one JSON file and answers questions about "
            "it: what holds an item up, what slips if it slips, and when the whole thing can "
            "finish.",
        epilog="Run 'planboard COMMAND --help' for what each command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    parser.add_argument(
        "--file",
        default="plan.json",
        help="the plan file (default: plan.json in the current folder)",
    );
    subs = parser.add_subparsers(dest="command", metavar="COMMAND", required=True);
    sp = add_command(
        subs,
        "init",
        "Start an empty plan",
        "Writes a new plan file with a project name and a start date; refuses to overwrite one.",
        "planboard init Apollo --start 2026-01-05",
    );
    sp.add_argument("name", help="the project's name");
    sp.add_argument("--start", required=True, help="the project's start date, YYYY-MM-DD");
    sp = add_command(subs, "add-person", "Add a person", "", "planboard add-person ann");
    sp.add_argument("name", help="the person's name");
    sp = add_command(subs, "add-team", "Add a team", "", "planboard add-team eng");
    sp.add_argument("name", help="the team's name");
    sp = add_command(
        subs,
        "join",
        "Put a person in a team",
        "A person can be in several teams.",
        "planboard join ann eng",
    );
    sp.add_argument("person", help="the person");
    sp.add_argument("team", help="the team");
    sp = add_command(
        subs,
        "add-task",
        "Add a task",
        "A task takes its estimate in working days.",
        "planboard add-task design --estimate 3",
    );
    sp.add_argument("name", help="the task's name");
    sp.add_argument("--estimate", type=days_arg, required=True, help="working days the task takes");
    sp = add_command(
        subs,
        "add-approval",
        "Add an approval",
        "An approval always takes 1 working day and has exactly one approver.",
        "planboard add-approval signoff --approver ann",
    );
    sp.add_argument("name", help="the approval's name");
    sp.add_argument("--approver", required=True, help="the person who approves");
    sp = add_command(
        subs,
        "add-milestone",
        "Add a milestone",
        "A milestone takes no time, has nobody assigned, and is done as soon as everything it "
        "waits for is done.",
        "planboard add-milestone launch",
    );
    sp.add_argument("name", help="the milestone's name");
    sp = add_command(
        subs,
        "done",
        "Mark a task or an approval done",
        "A milestone cannot be marked by hand.",
        "planboard done design",
    );
    sp.add_argument("item", help="the task or approval");
    sp = add_command(
        subs, "list", "List items, people, teams or holidays", "One a line.", "planboard list items"
    );
    sp.add_argument(
        "what",
        choices=["items", "people", "teams", "holidays"],
        help="what to list: items, people, teams or holidays",
    );
    sp = add_command(
        subs,
        "show",
        "Show an item with everything known about it",
        "Its kind, status, who is on it, what it waits for and what waits for it, each with its "
        "gap and reason.",
        "planboard show design",
    );
    sp.add_argument("item", help="the item");
    sp = add_command(
        subs,
        "person",
        "Show a person",
        "Their teams, and their open items with their role on each.",
        "planboard person ann",
    );
    sp.add_argument("name", help="the person");
    sp = add_command(
        subs,
        "team",
        "Show a team",
        "Its members, and how many open items each one leads.",
        "planboard team eng",
    );
    sp.add_argument("name", help="the team");
    sp = add_command(
        subs,
        "holiday",
        "Add a holiday",
        "Holidays are not working days.",
        "planboard holiday 2026-12-25",
    );
    sp.add_argument("date", help="the date, YYYY-MM-DD");
    sp = add_command(
        subs,
        "assign",
        "Put a person on a task as lead or helper",
        "A task has one lead at most and any number of helpers. Assigning someone already on the "
        "task changes their role.",
        "planboard assign ann design --as lead",
    );
    sp.add_argument("person", help="the person");
    sp.add_argument("item", help="the task");
    sp.add_argument(
        "--as", dest="role", choices=["lead", "helper"], required=True, help="lead or helper"
    );
    sp = add_command(
        subs, "unassign", "Take a person off a task", "", "planboard unassign bo design"
    );
    sp.add_argument("person", help="the person");
    sp.add_argument("item", help="the task");
    sp = add_command(
        subs,
        "wait",
        "Say that one item waits for another",
        "ITEM cannot start until OTHER is done, plus an optional gap in working days. A wait that "
        "would make a loop is refused, and the loop named.",
        "planboard wait paint --for plaster --gap 2 --reason \"needs 2 days to cure\"",
    );
    sp.add_argument("item", help="the item that waits");
    sp.add_argument(
        "--for", dest="other", required=True, metavar="OTHER", help="the item it waits for"
    );
    sp.add_argument(
        "--gap",
        type=days_arg,
        default=0,
        help="working days to leave after OTHER finishes (default 0)",
    );
    sp.add_argument("--reason", default="", help="why it waits, in words");
    sp = add_command(
        subs,
        "blocked-by",
        "List everything that has to finish before ITEM can start",
        "However far back, nearest first, each with how many steps away it is. Done items are "
        "listed too, marked done.",
        "planboard blocked-by paint",
    );
    sp.add_argument("item", help="the item");
    sp = add_command(
        subs,
        "impact",
        "List everything that moves if ITEM slips",
        "However far forward, nearest first, each with how many steps away it is.",
        "planboard impact build",
    );
    sp.add_argument("item", help="the item");
    sp = add_command(
        subs,
        "ready",
        "List the open items that could start today",
        "An item is ready when everything it waits for is done.",
        "planboard ready",
    );
    sp = add_command(
        subs,
        "unowned",
        "Find the nearest open item ITEM waits on that has no owner",
        "Looks back through what ITEM waits for, directly or not, nearest first, and stops at the "
        "first open task with no lead (or approval with no approver). Milestones need no owner.",
        "planboard unowned launch",
    );
    sp.add_argument("item", help="the item");
    sp = add_command(
        subs,
        "schedule",
        "Show the earliest start and finish of every open item, and when the project finishes",
        "Counts working days, Monday to Friday less the plan's holidays, from the project's start "
        "date, with each item's estimate (approvals 1 day, milestones none) and each wait's gap. "
        "Items marked * are on the longest chain: they have no room to slip. With --if ITEM+N, "
        "shows the schedule as if ITEM took N more working days, and how far the project finish "
        "moves.",
        "planboard schedule --if design+2",
    );
    sp.add_argument(
        "--if",
        dest="slip",
        default=None,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );
    sp = add_command(
        subs,
        "check",
        "Report every problem in a plan file",
        "For a plan edited by hand: loops, approvals with no approver or with an estimate, "
        "milestones with people, tasks with no estimate, names that do not exist, and entries that "
        "are not what they should be. Exits 1 if it finds any.",
        "planboard check --file edited.json",
    );
    return parser;
}

impl dispatch(args: any) {
    path: str = args.file;
    command: str = args.command;
    if command == "init" {
        cmd_init(path, args.name, args.start);
    } elif command == "add-person" {
        cmd_add_person(path, args.name);
    } elif command == "add-team" {
        cmd_add_team(path, args.name);
    } elif command == "join" {
        cmd_join(path, args.person, args.team);
    } elif command == "add-task" {
        cmd_add_task(path, args.name, args.estimate);
    } elif command == "add-approval" {
        cmd_add_approval(path, args.name, args.approver);
    } elif command == "add-milestone" {
        cmd_add_milestone(path, args.name);
    } elif command == "done" {
        cmd_done(path, args.item);
    } elif command == "list" {
        cmd_list(path, args.what);
    } elif command == "show" {
        cmd_show(path, args.item);
    } elif command == "person" {
        cmd_person(path, args.name);
    } elif command == "team" {
        cmd_team(path, args.name);
    } elif command == "holiday" {
        cmd_holiday(path, args.date);
    } elif command == "assign" {
        cmd_assign(path, args.person, args.item, args.role);
    } elif command == "unassign" {
        cmd_unassign(path, args.person, args.item);
    } elif command == "blocked-by" {
        cmd_blocked_by(path, args.item);
    } elif command == "impact" {
        cmd_impact(path, args.item);
    } elif command == "ready" {
        cmd_ready(path);
    } elif command == "unowned" {
        cmd_unowned(path, args.item);
    } elif command == "schedule" {
        cmd_schedule(path, args.slip);
    } elif command == "check" {
        cmd_check(path);
    } elif command == "wait" {
        cmd_wait(path, args.item, args.other, args.gap, args.reason);
    }
}

impl execute(argv: list[str]) -> int {
    out = [];
    errors = [];
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
        dispatch(args);
    } except SystemExit as e {
        code = e.code;
        return code if isinstance(code, int) else 2;
    } except UsageError as e {
        errors.append(f"planboard: error: {e}");
        return 2;
    } except PlanError as e {
        errors.append(f"planboard: error: {e}");
        return 1;
    }
    return 0;
}
