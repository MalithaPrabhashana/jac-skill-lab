impl build_parser -> any {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        help="the plan file to use (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what one command does.",
    );
    p.add_argument(
        "--file",
        default="plan.json",
        help="the plan file to use (default: plan.json in the current folder)",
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
    c.add_argument("--start", required=True, help="the first day of the project, YYYY-MM-DD");
    c = sub.add_parser(
        "add-person",
        parents=[common],
        help="add a person",
        description="Add a person who can work on items.",
    );
    c.add_argument("name");
    c = sub.add_parser(
        "add-team",
        parents=[common],
        help="add a team",
        description="Add a team. Put people in it with `planboard join`.",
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
        help="add a task",
        description="Add a task: work with an estimate in working days.",
    );
    c.add_argument("name");
    c.add_argument("--estimate", type=int, required=True, help="how many working days it takes");
    c.add_argument("--title", default="", help="a longer description");
    c = sub.add_parser(
        "add-approval",
        parents=[common],
        help="add an approval",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name");
    c.add_argument("--approver", required=True, help="the person who approves it");
    c.add_argument("--title", default="", help="a longer description");
    c = sub.add_parser(
        "add-milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone: it takes no time, has nobody on it, and is done when "
            "everything it waits for is done.",
    );
    c.add_argument("name");
    c.add_argument("--title", default="", help="a longer description");
    c = sub.add_parser(
        "add-holiday",
        parents=[common],
        help="add a holiday",
        description="Add a day that is not a working day.",
    );
    c.add_argument("day", help="the holiday, YYYY-MM-DD");
    c = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task",
        description="Put a person on a task as its lead (one at most) or as a helper (any number).",
    );
    c.add_argument("person");
    c.add_argument("item");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        default="helper",
        help="the person's role (default: helper)",
    );
    c = sub.add_parser(
        "wait",
        parents=[common],
        help="make an item wait for another",
        description="Say that ITEM cannot start until OTHER is done, with an optional gap in "
            "working days between them. Refuses a wait that would make a loop.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("other", help="the item it waits for");
    c.add_argument(
        "--gap", type=int, default=0, help="working days between OTHER finishing and ITEM starting"
    );
    c.add_argument("--reason", default="", help="why, e.g. \"needs 2 days to cure\"");
    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is done when everything it waits "
            "for is, and is never marked by hand.",
    );
    c.add_argument("item");
    sub.add_parser(
        "items",
        parents=[common],
        help="list the items",
        description="List every item: its kind, whether it is done, and its title.",
    );
    sub.add_parser(
        "people",
        parents=[common],
        help="list the people",
        description="List every person and their teams.",
    );
    sub.add_parser(
        "teams",
        parents=[common],
        help="list the teams",
        description="List every team and its members.",
    );
    c = sub.add_parser(
        "show",
        parents=[common],
        help="show everything known about an item",
        description="Show an item: its kind and state, who is on it, what it waits for and what "
            "waits for it.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "person",
        parents=[common],
        help="show a person",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("name");
    c = sub.add_parser(
        "team",
        parents=[common],
        help="show a team",
        description="Show a team: its members and how many open items each one leads.",
    );
    c.add_argument("name");
    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="what has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, with how many steps away each is.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "impact",
        parents=[common],
        help="what moves if an item slips",
        description="List every open item that moves if ITEM slips, however far forward, nearest "
            "first, with how many steps away each is.",
    );
    c.add_argument("item");
    sub.add_parser(
        "ready",
        parents=[common],
        help="open items that could start today",
        description="List the open tasks and approvals that could start today, because everything "
            "they wait for is done.",
    );
    c = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item an item waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has no lead (an approval: no approver). Stops at the first one found.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "schedule",
        parents=[common],
        help="earliest dates, the longest chain, and the finish date",
        description="Show the earliest start and finish date of every open item, given the start "
            "date, the estimates, the gaps and the working days (Monday to Friday, minus "
            "holidays), and the date the project finishes. Items marked * are on the longest "
            "chain: they have no room to slip. Slack is how many working days an item can slip "
            "without moving the finish.",
    );
    c.add_argument(
        "--if",
        dest="slip",
        metavar="ITEM+N",
        default=None,
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );
    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file",
        description="Read a plan file, perhaps edited by hand, and report every problem: loops of "
            "waiting, approvals with no approver or with an estimate, milestones with people on "
            "them, and names that do not exist. Exits 1 when there is any problem.",
    );
    return p;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        return 0 if e.code is None else int(e.code);
    }
    path: str = args.file;
    try {
        dispatch(args, path);
    } except UsageError as e {
        print(f"usage: planboard {args.command} [--file FILE] ...", file=sys.stderr);
        print(f"planboard {args.command}: error: {e}", file=sys.stderr);
        return 2;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    } except OSError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}

impl fail(message: str) {
    raise PlanError(message);
}

impl dispatch(args: any, path: str) {
    command: str = args.command;
    if command == "init" {
        cmd_init(args, path);
        return;
    }
    problems = load(path);
    for loop in find_loops(all_items()) {
        problems.append(f"loop: {loop_text(loop)}");
    }
    if command == "check" {
        cmd_check(path, problems);
        return;
    }
    if problems {
        if command in MUTATING {
            fail(
                f"{path} has {plural(len(problems), 'problem')}; see `planboard check` and fix it "
                f"by hand first",
            );
        }
        print(
            f"planboard: warning: {path} has {plural(len(problems), 'problem')}; see `planboard "
            f"check`",
            file=sys.stderr,
        );
    }
    match command {
        case "add-person":
            cmd_add_person(args);
        case "add-team":
            cmd_add_team(args);
        case "join":
            cmd_join(args);
        case "add-task" | "add-approval" | "add-milestone":
            cmd_add_item(args);
        case "add-holiday":
            cmd_add_holiday(args);
        case "assign":
            cmd_assign(args);
        case "wait":
            cmd_wait(args);
        case "done":
            cmd_done(args);
        case "items":
            cmd_items();
        case "people":
            cmd_people();
        case "teams":
            cmd_teams();
        case "show":
            cmd_show(args);
        case "person":
            cmd_person(args);
        case "team":
            cmd_team(args);
        case "blocked-by":
            cmd_blocked_by(args);
        case "impact":
            cmd_impact(args);
        case "ready":
            cmd_ready();
        case "unowned":
            cmd_unowned(args);
        case "schedule":
            cmd_schedule(args);
    }
    if command in MUTATING {
        save(path);
    }
}

impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl table(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths = [0] * max(len(r) for r in rows);
    for r in rows {
        for (k, cell) in enumerate(r) {
            widths[k] = max(widths[k], len(cell));
        }
    }
    return ["  ".join(cell.ljust(widths[k]) for (k, cell) in enumerate(r)).rstrip() for r in rows];
}

impl check_name(text: str, what: str) -> str {
    name = text.strip();
    if name == "" or any(ch.isspace() for ch in name) or "+" in name {
        fail(
            f"{json.dumps(text)} is not a {what} name: use letters, digits, '-', '_' or '.', with "
            f"no spaces or '+'",
        );
    }
    return name;
}

impl status_of(i: Item) -> str {
    return "done" if is_done(i) else "open";
}

impl describe(i: Item) -> str {
    if isinstance(i, Task) {
        return f"task, {plural(i.estimate, 'working day')}";
    }
    if isinstance(i, Approval) {
        return "approval, 1 working day";
    }
    return "milestone";
}

impl cmd_init(args: any, path: str) {
    project: str = args.project;
    start: str = args.start;
    if project.strip() == "" {
        fail("the project needs a name");
    }
    if not valid_date(start) {
        fail(f"{start} is not a date: write it as YYYY-MM-DD");
    }
    if os.path.exists(path) {
        fail(f"{path} is there already; remove it or pick another with --file");
    }
    start_plan(path, project.strip(), start);
    print(f"Started plan {project.strip()} in {path}, beginning {start}.");
}

impl cmd_add_person(args: any) {
    name = check_name(args.name, "person");
    if find_person(name) is not None {
        fail(f"there is a person called {name} already");
    }
    root ++> Person(name=name);
    print(f"Added person {name}.");
}

impl cmd_add_team(args: any) {
    name = check_name(args.name, "team");
    if find_team(name) is not None {
        fail(f"there is a team called {name} already");
    }
    root ++> Team(name=name);
    print(f"Added team {name}.");
}

impl cmd_join(args: any) {
    who = person_named(args.person);
    team = team_named(args.team);
    if who in [team ->:Member:->] {
        fail(f"{who.name} is in {team.name} already");
    }
    team +>:Member:+> who;
    print(f"{who.name} is now in {team.name}.");
}

impl cmd_add_item(args: any) {
    command: str = args.command;
    name = check_name(args.name, "item");
    title: str = args.title;
    if find_item(name) is not None {
        fail(f"there is an item called {name} already");
    }
    if command == "add-task" {
        est: int = args.estimate;
        if est < 0 {
            fail("an estimate is a number of working days, 0 or more");
        }
        root ++> Task(name=name, title=title, estimate=est);
        print(f"Added task {name} ({plural(est, 'working day')}).");
    } elif command == "add-approval" {
        approver = person_named(args.approver);
        a = root ++> Approval(name=name, title=title);
        approver +>:Approves:+> a;
        print(f"Added approval {name}, approved by {approver.name}.");
    } else {
        root ++> Milestone(name=name, title=title);
        print(f"Added milestone {name}.");
    }
}

impl cmd_add_holiday(args: any) {
    day: str = args.day;
    if not valid_date(day) {
        fail(f"{day} is not a date: write it as YYYY-MM-DD");
    }
    p = the_plan();
    if day in p.holidays {
        fail(f"{day} is a holiday already");
    }
    p.holidays.append(day);
    print(f"Added holiday {day}.");
}

impl cmd_assign(args: any) {
    who = person_named(args.person);
    i = item_named(args.item);
    role: str = args.role;
    if not isinstance(i, Task) {
        fail(
            f"{i.name} is {'an approval' if isinstance(i, Approval) else 'a milestone'}: only "
            f"tasks take a lead or helpers",
        );
    }
    if isinstance(i, Task) {
        if role == "lead" {
            current = lead_of(i);
            if current is not None and current.name == who.name {
                fail(f"{who.name} leads {i.name} already");
            }
            if current is not None {
                fail(f"{i.name} is led by {current.name} already: a task has one lead at most");
            }
            if who in helpers_of(i) {
                who del ->:Helps:-> i;
            }
            who +>:Leads:+> i;
        } else {
            if who in helpers_of(i) {
                fail(f"{who.name} helps on {i.name} already");
            }
            lead = lead_of(i);
            if lead is not None and lead.name == who.name {
                fail(f"{who.name} leads {i.name} already");
            }
            who +>:Helps:+> i;
        }
        print(f"{who.name} is now {role} on {i.name}.");
    }
}

impl cmd_wait(args: any) {
    i = item_named(args.item);
    other = item_named(args.other);
    gap: int = args.gap;
    reason: str = args.reason;
    if gap < 0 {
        fail("a gap is a number of working days, 0 or more");
    }
    if other in [i ->:Waits:->] {
        fail(f"{i.name} waits for {other.name} already");
    }
    loop = loop_if_waits(i, other);
    if loop {
        fail(f"{i.name} cannot wait for {other.name}: that would make a loop: {loop_text(loop)}");
    }
    i +>:Waits(gap=gap, reason=reason):+> other;
    extra = f" with a gap of {plural(gap, 'working day')}" if gap else "";
    print(f"{i.name} now waits for {other.name}{extra}.");
}

impl cmd_done(args: any) {
    i = item_named(args.item);
    if isinstance(i, Milestone) {
        fail(
            f"{i.name} is a milestone: it is done when everything it waits for is done, and cannot "
            f"be marked by hand",
        );
    }
    if i.done {
        fail(f"{i.name} is done already");
    }
    i.done = True;
    print(f"Marked {i.name} done.");
}

impl cmd_items {
    rows: list[list[str]] = [];
    for i in all_items() {
        rows.append([i.name, i.kind(), status_of(i), i.title]);
    }
    if not rows {
        print("No items yet.");
    }
    for line in table(rows) {
        print(line);
    }
}

impl cmd_people {
    rows: list[list[str]] = [];
    for p in all_people() {
        teams = [t.name for t in [p <-:Member:<-]];
        rows.append([p.name, ", ".join(teams) if teams else "(no team)"]);
    }
    if not rows {
        print("No people yet.");
    }
    for line in table(rows) {
        print(line);
    }
}

impl cmd_teams {
    rows: list[list[str]] = [];
    for t in all_teams() {
        members = [m.name for m in [t ->:Member:->]];
        rows.append([t.name, ", ".join(members) if members else "(nobody)"]);
    }
    if not rows {
        print("No teams yet.");
    }
    for line in table(rows) {
        print(line);
    }
}

impl cmd_show(args: any) {
    i = item_named(args.item);
    print(f"{i.name} ({describe(i)})" + (f": {i.title}" if i.title else ""));
    print(f"  state: {status_of(i)}");
    on = people_on(i);
    if isinstance(i, Milestone) {
        print("  people: nobody (a milestone)");
    } elif on {
        for (who, role) in on {
            print(f"  {role}: {who.name}");
        }
    } else {
        print("  people: nobody yet");
    }
    waits = [edge i ->:Waits:->];
    print("  waits for:" if waits else "  waits for: nothing");
    for e in waits {
        target = [e -->][0];
        if isinstance(target, Item) {
            print(f"    {target.name} ({status_of(target)}){wait_note(e)}");
        }
    }
    waiters = [edge i <-:Waits:<-];
    print("  waited on by:" if waiters else "  waited on by: nothing");
    for e in waiters {
        source = [e <--][0];
        if isinstance(source, Item) {
            print(f"    {source.name} ({status_of(source)}){wait_note(e)}");
        }
    }
}

impl wait_note(e: Waits) -> str {
    parts: list[str] = [];
    if e.gap {
        parts.append(f"gap {plural(e.gap, 'working day')}");
    }
    if e.reason {
        parts.append(e.reason);
    }
    return f" - {'; '.join(parts)}" if parts else "";
}

impl cmd_person(args: any) {
    who = person_named(args.name);
    print(who.name);
    teams = [t.name for t in [who <-:Member:<-]];
    print(f"  teams: {', '.join(teams) if teams else 'none'}");
    rows: list[list[str]] = [];
    for i in all_items() {
        if is_done(i) {
            continue;
        }
        for (p, role) in people_on(i) {
            if p.name == who.name {
                rows.append(["  ", i.name, i.kind(), role]);
            }
        }
    }
    print("  open items:" if rows else "  open items: none");
    for line in table(rows) {
        print(line);
    }
}

impl cmd_team(args: any) {
    team = team_named(args.name);
    print(team.name);
    members = [team ->:Member:->];
    print("  members:" if members else "  members: none");
    rows: list[list[str]] = [];
    for m in members {
        n = len([i for i in [m ->:Leads:->] if not is_done(i)]);
        rows.append(["  ", m.name, f"leads {plural(n, 'open item')}"]);
    }
    for line in table(rows) {
        print(line);
    }
}

impl chain_rows(found: list[tuple[Item, int]]) -> list[str] {
    rows: list[list[str]] = [];
    for (i, n) in found {
        rows.append([plural(n, "step"), i.name, i.kind(), status_of(i)]);
    }
    return table(rows);
}

impl cmd_blocked_by(args: any) {
    i = item_named(args.item);
    found = blocked_by(i);
    if not found {
        print(f"{i.name} waits for nothing.");
        return;
    }
    left = len([x for (x, _) in found if not is_done(x)]);
    print(f"{i.name} waits for {plural(len(found), 'item')} ({left} still open), nearest first:");
    for line in chain_rows(found) {
        print(line);
    }
}

impl cmd_impact(args: any) {
    i = item_named(args.item);
    found = [(x, n) for (x, n) in impact(i) if not is_done(x)];
    if not found {
        print(f"Nothing moves if {i.name} slips.");
        return;
    }
    print(f"If {i.name} slips, {plural(len(found), 'open item')} move, nearest first:");
    for line in chain_rows(found) {
        print(line);
    }
}

impl cmd_ready {
    found = ready_items(all_items());
    if not found {
        print("Nothing is ready to start.");
        return;
    }
    rows: list[list[str]] = [];
    for i in found {
        lead = lead_of(i);
        who = f"lead {lead.name}" if lead is not None else "";
        if isinstance(i, Approval) {
            who = ", ".join(f"approver {p.name}" for (p, r) in people_on(i) if r == "approver")
                or "no approver";
        }
        rows.append([i.name, describe(i), who or "no lead"]);
    }
    for line in table(rows) {
        print(line);
    }
}

impl cmd_unowned(args: any) {
    i = item_named(args.item);
    hit = unowned(i);
    if hit is None {
        print(f"Every open item {i.name} waits on has a lead.");
        return;
    }
    (found, n) = hit;
    print(
        f"{found.name} ({found.kind()}, {plural(n, 'step')} away) is open and has no "
        f"{'approver' if isinstance(found, Approval) else 'lead'}.",
    );
}

impl parse_slip(text: str) -> tuple[str, int] {
    (name, plus, amount) = text.rpartition("+");
    if plus == "" or name == "" or not amount.isdigit() {
        raise UsageError(f"--if takes ITEM+N, such as walls+3, not {json.dumps(text)}");
    }
    return (name, int(amount));
}

impl schedule_lines(plan: Schedule) -> list[str] {
    cal = plan.calendar;
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "days", "slack"]];
    for s in plan.slots {
        rows.append([
            "*" if s.critical() else " ",
            s.item.name,
            s.item.kind(),
            s.start_day(cal).isoformat(),
            s.finish_day(cal).isoformat(),
            str(s.length),
            str(s.slack),
        ]);
    }
    return table(rows);
}

impl cmd_schedule(args: any) {
    p = the_plan();
    extra: dict[str, int] = {};
    slip_text: str | None = args.slip;
    slipped = "";
    if slip_text is not None {
        (name, more) = parse_slip(slip_text);
        i = item_named(name);
        if is_done(i) {
            fail(f"{i.name} is done: it cannot slip any more");
        }
        extra[i.name] = more;
        slipped = i.name;
    }
    base = make_schedule(p, all_items(), {});
    plan = make_schedule(p, all_items(), extra) if slipped else base;
    holidays = len(p.holidays);
    days_off = f", less {plural(holidays, 'holiday')}" if holidays else "";
    print(
        f"Schedule for {p.project}, from {plan.calendar.day(0).isoformat()} (working days are "
        f"Monday to Friday{days_off})",
    );
    if slipped {
        print(f"As if {slipped} took {plural(extra[slipped], 'more working day')}:");
    }
    if not plan.slots {
        print("Every item is done.");
        return;
    }
    print(
        "* = on the longest chain, no room to slip; slack = working days an item can slip without "
        "moving the finish",
    );
    for line in schedule_lines(plan) {
        print(line);
    }
    print(
        f"The project finishes on {plan.finish_day().isoformat()}, after "
        f"{plural(plan.end, 'working day')}.",
    );
    if slipped {
        moved = plan.end - base.end;
        if moved == 0 {
            print(
                f"The finish does not move: {slipped} has room to slip that far (it was "
                f"{base.finish_day().isoformat()}).",
            );
        } else {
            print(
                f"The finish moves by {plural(moved, 'working day')}, from "
                f"{base.finish_day().isoformat()} to {plan.finish_day().isoformat()}.",
            );
        }
    }
}

impl cmd_check(path: str, problems: list[str]) {
    found = list(problems);
    if not found {
        print(f"{path}: no problems.");
        return;
    }
    print(f"{path}: {plural(len(found), 'problem')}:");
    for line in found {
        print(f"  {line}");
    }
    raise PlanError(f"{path} has {plural(len(found), 'problem')}");
}
