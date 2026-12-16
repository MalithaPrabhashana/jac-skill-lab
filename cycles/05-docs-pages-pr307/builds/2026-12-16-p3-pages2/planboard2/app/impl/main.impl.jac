impl make_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        metavar="PATH",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan in a JSON file and answer questions about it: what holds "
            "an item up, what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for one command's arguments.",
        parents=[common],
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;

    c = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date. Refuses to "
            "overwrite a plan that is there.",
    );
    c.add_argument("project", help="the project's name");
    c.add_argument("--start", required=True, metavar="YYYY-MM-DD", help="the first day of work");
    c.add_argument("--force", action="store_true", help="replace a plan file that is there");

    c = sub.add_parser(
        "add-person", parents=[common], help="add a person", description="Add a person to the plan."
    );
    c.add_argument("name");

    c = sub.add_parser(
        "add-team", parents=[common], help="add a team", description="Add a team to the plan."
    );
    c.add_argument("name");

    c = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");

    c = sub.add_parser(
        "add-task",
        parents=[common],
        help="add a task with an estimate",
        description="Add a task, which takes an estimated number of working days.",
    );
    c.add_argument("name");
    c.add_argument("days", type=int, help="the estimate in working days");

    c = sub.add_parser(
        "add-approval",
        parents=[common],
        help="add an approval and its approver",
        description="Add an approval. It always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name");
    c.add_argument("approver", help="the person who approves");

    c = sub.add_parser(
        "add-milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone. It takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    c.add_argument("name");

    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval as done. A milestone cannot be marked by hand.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "holiday",
        parents=[common],
        help="add a holiday to the calendar",
        description="Add a day on which nobody works. Working days are Monday to Friday, minus "
            "holidays.",
    );
    c.add_argument("day", metavar="YYYY-MM-DD");

    sub.add_parser(
        "items",
        parents=[common],
        help="list the work items",
        description="List the work items, one a line: name, kind, status and who owns it.",
    );
    sub.add_parser(
        "people",
        parents=[common],
        help="list the people",
        description="List the people, one a line, with their teams.",
    );
    sub.add_parser(
        "teams",
        parents=[common],
        help="list the teams",
        description="List the teams, one a line, with their members.",
    );

    c = sub.add_parser(
        "show",
        parents=[common],
        help="show one item with everything known about it",
        description="Show one item: its kind and status, who is on it, what it waits for and what "
            "waits for it.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on an item as lead, helper or approver",
        description="Put a person on a task as its lead (one at most: a new lead replaces the old) "
            "or as a helper (any number), or make a person an approval's approver.",
    );
    c.add_argument("item");
    c.add_argument("person");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        default="lead",
        help="the person's role (default: lead)",
    );

    c = sub.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM cannot start until ON is finished, optionally with a gap in "
            "working days between them and a reason. Saying it again replaces the gap and reason.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", help="the item it waits for");
    c.add_argument("--gap", type=int, default=0, metavar="DAYS", help="working days between them");
    c.add_argument(
        "--reason", default="", metavar="TEXT", help="why, e.g. \"needs 2 days to cure\""
    );

    c = sub.add_parser(
        "person",
        parents=[common],
        help="show a person: their teams and open items",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("name");

    c = sub.add_parser(
        "team",
        parents=[common],
        help="show a team: its members and what each leads",
        description="Show a team: its members, and how many open items each one leads (as a task's "
            "lead or an approval's approver).",
    );
    c.add_argument("name");

    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if an item slips",
        description="List everything that waits on ITEM, however far forward, nearest first, each "
            "with how many steps away it is: what moves if ITEM slips.",
    );
    c.add_argument("item");

    sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open tasks and approvals that could start today, because everything "
            "they wait for is done.",
    );

    c = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item an item waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has no lead (for an approval: no approver). Milestones never have a lead and are "
            "passed through. Stops at the first one found.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "schedule",
        parents=[common],
        help="earliest dates of every open item, and the project finish",
        description="Give the earliest start and finish date of every open item, from the project "
            "start date, the estimates, the gaps and the calendar (Monday to Friday, minus "
            "holidays), and the date the project finishes. Items marked * are on the longest "
            "chain: they have no room to slip.",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        default="",
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );

    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file edited by hand",
        description="Read the plan file and report every problem, one a line: loops, approvals "
            "with no approver or with an estimate, milestones with people, names that do not "
            "exist, and values of the wrong kind. Exits 1 when there is any. Commands that change "
            "the plan refuse to while it has problems; the others warn and carry on.",
    );
    return p;
}

impl link_line(it: Item, e: WaitsFor, width: int) -> str {
    parts = [it.name.ljust(width), f"{it.kind().ljust(9)}", status_of(it)];
    if e.gap {
        parts.append(f"gap {e.gap} working day" + ("" if e.gap == 1 else "s"));
    }
    if e.reason {
        parts.append(f"\"{e.reason}\"");
    }
    return "    " + "  ".join(parts);
}

impl cmd_assign(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    it = item_named(args.item);
    who = person_named(args.person);
    msg = assign(it, who, args.role);
    save_plan(plan, path);
    return [msg];
}

impl cmd_wait(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    gap: int = args.gap;
    if gap < 0 {
        raise UsageError("--gap: a gap is 0 or more working days");
    }
    waiter = item_named(args.item);
    on = item_named(args.on);
    loop = loop_if_waits(waiter, on);
    if loop {
        raise PlanError(
            f"refused: if {waiter.name} waited for {on.name} there would be a loop: "
            f"{loop_text(loop)}",
        );
    }
    e = add_wait(waiter, on, gap, args.reason);
    save_plan(plan, path);
    tail = (f" with a gap of {e.gap} working day" + ("" if e.gap == 1 else "s")) if e.gap else "";
    return [
        f"{waiter.name} now waits for {on.name}{tail}" + (f" ({e.reason})" if e.reason else ""),
    ];
}

impl cmd_person(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    who = person_named(args.name);
    teams = [t.name for t in [who ->:Member:->]];
    lines = [who.name, "  teams: " + (", ".join(teams) if teams else "none")];
    roles: list[tuple[Item, str]] = [];
    for it in [who ->:Leads:->] {
        roles.append((it, "lead"));
    }
    for it in [who ->:Helps:->] {
        roles.append((it, "helper"));
    }
    for a in [who ->:Approves:->] {
        roles.append((a, "approver"));
    }
    open_roles = [(it, role) for (it, role) in roles if is_open(it)];
    if not open_roles {
        lines.append("  open items: none");
        return lines;
    }
    lines.append("  open items:");
    width = max([len(it.name) for (it, _) in open_roles]);
    for (it, role) in open_roles {
        lines.append(f"    {it.name.ljust(width)}  {it.kind().ljust(9)}  {role}");
    }
    return lines;
}

impl reach_lines(found: list[Reach]) -> list[str] {
    width = max([len(r.item.name) for r in found] + [1]);
    return [
        f"{r.steps:>3} step"
            + (" " if r.steps == 1 else "s")
            + f"  {r.item.name.ljust(width)}  {r.item.kind().ljust(9)}  {status_of(r.item)}"
        for r in found
    ];
}

impl cmd_blocked_by(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    it = item_named(args.item);
    found = blocked_by(it);
    if not found {
        return [f"{it.name} waits for nothing"];
    }
    return reach_lines(found);
}

impl cmd_impact(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    it = item_named(args.item);
    found = impact(it);
    if not found {
        return [f"nothing waits on {it.name}"];
    }
    return reach_lines(found);
}

impl cmd_ready(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    items = ready_items();
    if not items {
        return ["nothing is ready to start"];
    }
    width = max([len(it.name) for it in items]);
    return [item_line(it, width) for it in items];
}

impl cmd_unowned(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    it = item_named(args.item);
    if not waits_of(it) {
        return [f"{it.name} waits for nothing"];
    }
    found = first_unowned(it);
    if found is None {
        return [f"every open item {it.name} waits on has a lead"];
    }
    return reach_lines([found]);
}

impl parse_what_if(text: str) -> tuple[str, int] {
    (name, plus, days) = text.rpartition("+");
    if not plus or not name {
        raise UsageError(f"--if: '{text}' is not of the form ITEM+N");
    }
    n = 0;
    try {
        n = int(days);
    } except ValueError {
        raise UsageError(f"--if: '{days}' is not a whole number of working days");
    }
    if n < 0 {
        raise UsageError("--if: N is 0 or more working days");
    }
    return (name, n);
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_lines(plan: Plan, sch: Schedule) -> list[str] {
    if not sch.slots {
        return [f"{plan.project}: everything is done, nothing left to schedule"];
    }
    lines = [
        f"{plan.project}: starts {day_text(sch.cal.day(0))}, finishes "
        f"{day_text(sch.finish_date())} ({sch.end} working day"
            + ("" if sch.end == 1 else "s")
            + ")",
        "  (* = on the longest chain, no room to slip)",
    ];
    width = max([len(sl.item.name) for sl in sch.slots]);
    for sl in sch.slots {
        mark = "*" if sl.critical() else " ";
        room = "" if sl.critical() else f"  slack {sl.slack}d";
        lines.append(
            f"{mark} {sl.item.name.ljust(width)}  {sl.item.kind().ljust(9)}  "
            f"{day_text(sch.first_date(sl))}  {day_text(sch.last_date(sl))}{room}",
        );
    }
    return lines;
}

impl cmd_schedule(args: any) -> list[str] {
    plan = open_plan(plan_path(args), False);
    what_if: str = args.what_if;
    if not what_if {
        return schedule_lines(plan, schedule_plan(plan, {}));
    }
    (name, n) = parse_what_if(what_if);
    it = item_named(name);
    if is_done(it) {
        raise PlanError(f"'{it.name}' is done: it cannot slip");
    }
    before = schedule_plan(plan, {});
    after = schedule_plan(plan, {it.name: n});
    lines = [f"as if {it.name} took {n} more working day" + ("" if n == 1 else "s") + ":"];
    lines.extend(schedule_lines(plan, after));
    moved = after.end - before.end;
    if moved == 0 {
        lines.append(f"the project finish does not move: still {day_text(before.finish_date())}");
    } else {
        lines.append(
            f"the project finish moves {moved} working day"
                + ("" if moved == 1 else "s")
                + f": from {day_text(before.finish_date())} to {day_text(after.finish_date())}",
        );
    }
    return lines;
}

impl open_plan(path: str, changing: bool) -> Plan {
    data = read_plan_file(path);
    problems = plan_problems(data);
    if problems and changing {
        raise PlanError(
            f"{path} has {len(problems)} problem"
                + ("" if len(problems) == 1 else "s")
                + " (run `planboard check`): fix them by hand before changing the plan",
        );
    }
    plan = build_plan(data);
    if problems {
        print(
            f"planboard: warning: {path} has {len(problems)} problem"
                + ("" if len(problems) == 1 else "s")
                + "; what cannot be read is left out (run `planboard check`)",
            file=sys.stderr,
        );
    }
    return plan;
}

impl cmd_check(args: any) -> list[str] {
    path = plan_path(args);
    problems = plan_problems(read_plan_file(path));
    if not problems {
        return [f"{path}: no problems found"];
    }
    raise CheckFailed("\n".join(problems));
}

impl cmd_team(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    team = team_named(args.name);
    members = [team <-:Member:<-];
    lines = [team.name];
    if not members {
        lines.append("  members: none");
        return lines;
    }
    lines.append("  members:");
    width = max([len(p.name) for p in members]);
    for p in members {
        owned = [it for it in [p ->:Leads:->] if is_open(it)];
        owned_approvals = [a for a in [p ->:Approves:->] if is_open(a)];
        n = len(owned) + len(owned_approvals);
        lines.append(f"    {p.name.ljust(width)}  leads {n} open item" + ("" if n == 1 else "s"));
    }
    return lines;
}

impl plan_path(args: any) -> str {
    if hasattr(args, "file") {
        f: str = args.file;
        return f;
    }
    return "plan.json";
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl item_line(it: Item, width: int) -> str {
    extra = "";
    if isinstance(it, Task) {
        lead = lead_of(it);
        extra = f"{it.estimate}d" + (f"  lead {lead.name}" if lead is not None else "  no lead");
    } elif isinstance(it, Approval) {
        who = approver_of(it);
        extra = "1d" + (f"  approver {who.name}" if who is not None else "  no approver");
    }
    return f"{it.name.ljust(width)}  {it.kind().ljust(9)}  {status_of(it)}  {extra}".rstrip();
}

impl cmd_init(args: any) -> list[str] {
    path = plan_path(args);
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} is there already: use --force to replace it");
    }
    start: str = args.start;
    try {
        parse_date(start);
    } except PlanError as e {
        raise UsageError(f"--start: {e}");
    }
    project: str = args.project;
    plan = new_plan(project, start);
    save_plan(plan, path);
    return [f"started plan '{plan.project}' in {path}, beginning {plan.start}"];
}

impl cmd_add_person(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    who = add_person(args.name);
    save_plan(plan, path);
    return [f"added person {who.name}"];
}

impl cmd_add_team(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    team = add_team(args.name);
    save_plan(plan, path);
    return [f"added team {team.name}"];
}

impl cmd_join(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    who = person_named(args.person);
    team = team_named(args.team);
    if not join_team(who, team) {
        return [f"{who.name} is in {team.name} already"];
    }
    save_plan(plan, path);
    return [f"{who.name} is now in {team.name}"];
}

impl cmd_add_task(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    days: int = args.days;
    if days < 0 {
        raise UsageError("days: an estimate is 0 or more working days");
    }
    it = add_task(args.name, days);
    save_plan(plan, path);
    return [
        f"added task {it.name} ({it.estimate} working day"
            + ("" if it.estimate == 1 else "s")
            + ")",
    ];
}

impl cmd_add_approval(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    who = person_named(args.approver);
    it = add_approval(args.name, who);
    save_plan(plan, path);
    return [f"added approval {it.name} (approver {who.name})"];
}

impl cmd_add_milestone(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    it = add_milestone(args.name);
    save_plan(plan, path);
    return [f"added milestone {it.name}"];
}

impl cmd_done(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    it = item_named(args.item);
    if not mark_done(it) {
        return [f"{it.name} is done already"];
    }
    save_plan(plan, path);
    return [f"marked {it.name} done"];
}

impl cmd_holiday(args: any) -> list[str] {
    path = plan_path(args);
    plan = open_plan(path, True);
    day: str = args.day;
    try {
        parse_date(day);
    } except PlanError as e {
        raise UsageError(f"day: {e}");
    }
    if not add_holiday(plan, day) {
        return [f"{day} is a holiday already"];
    }
    save_plan(plan, path);
    return [f"added holiday {parse_date(day).isoformat()}"];
}

impl cmd_items(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    items = all_items();
    if not items {
        return ["no items"];
    }
    width = max([len(it.name) for it in items]);
    return [item_line(it, width) for it in items];
}

impl cmd_people(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    people = all_people();
    if not people {
        return ["no people"];
    }
    width = max([len(p.name) for p in people]);
    lines: list[str] = [];
    for p in people {
        teams = [t.name for t in [p ->:Member:->]];
        lines.append(f"{p.name.ljust(width)}  " + (", ".join(teams) if teams else "no team"));
    }
    return [ln.rstrip() for ln in lines];
}

impl cmd_teams(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    teams = all_teams();
    if not teams {
        return ["no teams"];
    }
    width = max([len(t.name) for t in teams]);
    lines: list[str] = [];
    for t in teams {
        members = [p.name for p in [t <-:Member:<-]];
        lines.append(
            f"{t.name.ljust(width)}  " + (", ".join(members) if members else "no members")
        );
    }
    return lines;
}

impl cmd_show(args: any) -> list[str] {
    open_plan(plan_path(args), False);
    it = item_named(args.item);
    lines = [f"{it.name} ({it.kind()}, {status_of(it)})"];
    if isinstance(it, Task) {
        lines.append(f"  estimate: {it.estimate} working day" + ("" if it.estimate == 1 else "s"));
    } elif isinstance(it, Approval) {
        lines.append("  takes: 1 working day");
    } else {
        lines.append("  takes no time; done when everything it waits for is done");
    }
    if isinstance(it, Task) {
        lead = lead_of(it);
        helpers = [p.name for p in helpers_of(it)];
        lines.append("  lead: " + (lead.name if lead is not None else "none"));
        lines.append("  helpers: " + (", ".join(helpers) if helpers else "none"));
    } elif isinstance(it, Approval) {
        who = approver_of(it);
        lines.append("  approver: " + (who.name if who is not None else "none"));
    }
    waits = waits_of(it);
    waiters = waiters_of(it);
    width = max([len(o.name) for (o, _) in waits + waiters] + [1]);
    if waits {
        lines.append("  waits for:");
        lines.extend([link_line(o, e, width) for (o, e) in waits]);
    } else {
        lines.append("  waits for: nothing");
    }
    if waiters {
        lines.append("  waited on by:");
        lines.extend([link_line(o, e, width) for (o, e) in waiters]);
    } else {
        lines.append("  waited on by: nothing");
    }
    return lines;
}

impl run_command(args: any) -> list[str] {
    command: str = args.command;
    handlers: dict[str, Callable[[any], list[str]]] = {
        "init": cmd_init,
        "add-person": cmd_add_person,
        "add-team": cmd_add_team,
        "join": cmd_join,
        "add-task": cmd_add_task,
        "add-approval": cmd_add_approval,
        "add-milestone": cmd_add_milestone,
        "done": cmd_done,
        "holiday": cmd_holiday,
        "items": cmd_items,
        "people": cmd_people,
        "teams": cmd_teams,
        "show": cmd_show,
        "assign": cmd_assign,
        "wait": cmd_wait,
        "person": cmd_person,
        "team": cmd_team,
        "blocked-by": cmd_blocked_by,
        "impact": cmd_impact,
        "ready": cmd_ready,
        "unowned": cmd_unowned,
        "schedule": cmd_schedule,
        "check": cmd_check,
    };
    return handlers[command](args);
}

impl main(argv: list[str]) -> int {
    parser = make_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code: int = e.code if isinstance(e.code, int) else 2;
        return code;
    }
    try {
        for line in run_command(args) {
            print(line);
        }
    } except UsageError as e {
        print(parser.format_usage(), end="", file=sys.stderr);
        print(f"planboard: error: {e}", file=sys.stderr);
        return 2;
    } except CheckFailed as e {
        print(str(e));
        return 1;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}
