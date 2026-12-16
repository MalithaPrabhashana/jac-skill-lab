impl make_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(prog="planboard", description=DESCRIPTION, epilog=EPILOG);
    p.add_argument(
        "--file",
        default="plan.json",
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");

    s = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date. Refuses to "
            "overwrite a plan that is there.",
    );
    s.add_argument("name", help="the project's name");
    s.add_argument(
        "--start", required=True, metavar="DATE", help="the project's start date, YYYY-MM-DD"
    );

    s = sub.add_parser(
        "add-person", parents=[common], help="add a person", description="Add a person to the plan."
    );
    s.add_argument("name", help="the person's name");

    s = sub.add_parser(
        "add-team", parents=[common], help="add a team", description="Add a team to the plan."
    );
    s.add_argument("name", help="the team's name");

    s = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    s.add_argument("person", help="the person's name");
    s.add_argument("team", help="the team's name");

    s = sub.add_parser(
        "add-task",
        parents=[common],
        help="add a task",
        description="Add a task: work that takes an estimated number of working days.",
    );
    s.add_argument("name", help="the task's name");
    s.add_argument(
        "--estimate",
        required=True,
        type=int,
        metavar="DAYS",
        help="working days the task takes, 1 or more",
    );

    s = sub.add_parser(
        "add-approval",
        parents=[common],
        help="add an approval",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    s.add_argument("name", help="the approval's name");
    s.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");

    s = sub.add_parser(
        "add-milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone: it takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    s.add_argument("name", help="the milestone's name");

    s = sub.add_parser(
        "holiday",
        parents=[common],
        help="add a holiday",
        description="Add a holiday: a weekday that is not a working day.",
    );
    s.add_argument("date", help="the day, YYYY-MM-DD");

    s = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or approval done",
        description="Mark a task or an approval as done. A milestone cannot be marked: it is done "
            "when everything it waits for is done.",
    );
    s.add_argument("item", help="the item's name");

    s = sub.add_parser(
        "reopen",
        parents=[common],
        help="mark a task or approval not done",
        description="Mark a task or an approval that was marked done as open again.",
    );
    s.add_argument("item", help="the item's name");

    sub.add_parser(
        "items",
        parents=[common],
        help="list the work items",
        description="List the work items, one a line: name, kind, open or done, and who owns it.",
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
    sub.add_parser(
        "holidays",
        parents=[common],
        help="list the holidays",
        description="List the holidays, one a line.",
    );

    s = sub.add_parser(
        "show",
        parents=[common],
        help="show one item",
        description="Show an item: its kind, whether it is done, who is on it, what it waits for "
            "directly and what waits for it directly.",
    );
    s.add_argument("item", help="the item's name");

    s = sub.add_parser(
        "person",
        parents=[common],
        help="show one person",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    s.add_argument("name", help="the person's name");

    s = sub.add_parser(
        "team",
        parents=[common],
        help="show one team",
        description="Show a team: its members, and how many open items each one leads.",
    );
    s.add_argument("name", help="the team's name");

    s = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task",
        description="Put a person on a task as its lead or as a helper. A task has one lead at "
            "most and any number of helpers.",
    );
    s.add_argument("person", help="the person's name");
    s.add_argument("item", help="the task's name");
    s.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        default="helper",
        help="the person's role on the task (default: helper)",
    );

    s = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task, whether they lead it or help on it.",
    );
    s.add_argument("person", help="the person's name");
    s.add_argument("item", help="the task's name");

    s = sub.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM cannot start until ON is done, and optionally GAP more working "
            "days after that, for a reason. Refused when it would make a loop.",
    );
    s.add_argument("item", help="the item that waits");
    s.add_argument("on", help="the item it waits for");
    s.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days between ON finishing and ITEM starting (default: 0)",
    );
    s.add_argument(
        "--reason", default="", metavar="TEXT", help="why it waits, as \"needs 2 days to cure\""
    );

    s = sub.add_parser(
        "unwait",
        parents=[common],
        help="say that an item no longer waits for another",
        description="Take away the wait of ITEM for ON.",
    );
    s.add_argument("item", help="the item that waits");
    s.add_argument("on", help="the item it waits for");

    s = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps of waiting away it is. An item reached by "
            "many paths is listed once, at its nearest.",
    );
    s.add_argument("item", help="the item's name");

    s = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if an item slips",
        description="List everything that moves if ITEM slips, however far forward, nearest first, "
            "each with how many steps of waiting away it is. An item reached by many paths is "
            "listed once, at its nearest.",
    );
    s.add_argument("item", help="the item's name");

    sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open items that could start today, because everything they wait for "
            "is done.",
    );

    s = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest item an item waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has nobody owning it: a task with no lead, or an approval with no approver. "
            "Milestones have nobody by design, so the search passes through them. It stops at the "
            "first one found.",
    );
    s.add_argument("item", help="the item's name");

    s = sub.add_parser(
        "schedule",
        parents=[common],
        help="when each open item can start and finish, and when the project finishes",
        description="Give the earliest start and finish date of every open item, from the project "
            "start date, the estimates, the gaps and the working days (Monday to Friday, without "
            "the plan's holidays), and the date the project finishes. Items on the longest chain, "
            "with no room to slip, are marked; the others show how many working days they can "
            "slip.",
    );
    s.add_argument(
        "--if",
        dest="slip",
        default=None,
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the project finish "
            "moves",
    );
    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file",
        description="Read the plan file, which may have been edited by hand, and report every "
            "problem, one a line: loops of waits, approvals with no approver or with an estimate, "
            "milestones with people, names that do not exist, and values of the wrong kind. Exits "
            "0 when there are none, and 1 when there are.",
    );
    return p;
}

impl run_command(argv: list[str]) -> Outcome {
    o = Outcome();
    parser = make_parser();
    ns: any = None;
    try {
        ns = parser.parse_args(argv);
    } except SystemExit as e {
        o.status = 0 if e.code is None or e.code == 0 else 2;
        return o;
    }
    command: any = ns.command;
    if command is None {
        o.err.append(parser.format_usage().rstrip());
        o.err.append("planboard: error: name a command; `planboard --help` lists them");
        o.status = 2;
        return o;
    }
    o.path = ns.file;
    handlers: dict[str, Callable[[any, Outcome], None]] = {
        "init": cmd_init,
        "add-person": cmd_add_person,
        "add-team": cmd_add_team,
        "join": cmd_join,
        "add-task": cmd_add_task,
        "add-approval": cmd_add_approval,
        "add-milestone": cmd_add_milestone,
        "holiday": cmd_holiday,
        "done": cmd_done,
        "reopen": cmd_reopen,
        "items": cmd_items,
        "people": cmd_people,
        "teams": cmd_teams,
        "holidays": cmd_holidays,
        "show": cmd_show,
        "person": cmd_person,
        "team": cmd_team,
        "assign": cmd_assign,
        "unassign": cmd_unassign,
        "wait": cmd_wait,
        "unwait": cmd_unwait,
        "blocked-by": cmd_blocked_by,
        "impact": cmd_impact,
        "ready": cmd_ready,
        "unowned": cmd_unowned,
        "schedule": cmd_schedule,
        "check": cmd_check,
    };
    try {
        handlers[command](ns, o);
    } except UsageError as e {
        o.err.append(f"planboard {command}: error: {e}");
        o.status = 2;
    } except PlanError as e {
        o.err.append(f"planboard: {e}");
        o.status = 1;
    }
    return o;
}

impl open_plan(o: Outcome, writing: bool) -> Loaded {
    loaded = load_plan(o.path);
    if writing {
        require_sound(loaded);
    } elif loaded.problems {
        n = len(loaded.problems);
        word = "problem" if n == 1 else "problems";
        o.err.append(
            f"planboard: warning: {o.path} has {n} {word}; `planboard check` lists them. What does "
            f"not fit is left out of this answer",
        );
    }
    return loaded;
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

impl days(n: int) -> str {
    return f"{n} working day" if n == 1 else f"{n} working days";
}

impl item_row(i: Item) -> list[str] {
    kind = kind_of(i);
    if isinstance(i, Task) {
        kind = f"task, {days(i.estimate)}";
    }
    who = "";
    lead = lead_of(i);
    if lead is not None {
        who = f"lead {lead.name}";
    }
    approver = approver_of(i);
    if approver is not None {
        who = f"approver {approver.name}";
    }
    return [i.name, kind, "done" if is_done(i) else "open", who];
}

impl cmd_init(ns: any, o: Outcome) {
    if os.path.exists(o.path) {
        raise PlanError(f"there is already a plan at {o.path}; it is left as it is");
    }
    loaded = new_plan(ns.name, ns.start, o.path);
    save_plan(loaded);
    o.out.append(
        f"started plan '{loaded.project.name}' in {o.path}, starting {loaded.project.start}"
    );
}

impl cmd_add_person(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    p = add_person(ns.name);
    save_plan(loaded);
    o.out.append(f"added person {p.name}");
}

impl cmd_add_team(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    t = add_team(ns.name);
    save_plan(loaded);
    o.out.append(f"added team {t.name}");
}

impl cmd_join(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    join_team(ns.person, ns.team);
    save_plan(loaded);
    o.out.append(f"{ns.person} is in team {ns.team}");
}

impl cmd_add_task(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    t = add_task(ns.name, ns.estimate);
    save_plan(loaded);
    o.out.append(f"added task {t.name}, {days(t.estimate)}");
}

impl cmd_add_approval(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    a = add_approval(ns.name, ns.approver);
    save_plan(loaded);
    o.out.append(f"added approval {a.name}, approved by {ns.approver}");
}

impl cmd_add_milestone(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    m = add_milestone(ns.name);
    save_plan(loaded);
    o.out.append(f"added milestone {m.name}");
}

impl cmd_holiday(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    add_holiday(loaded.project, ns.date);
    save_plan(loaded);
    o.out.append(f"added holiday {parse_date(ns.date).isoformat()}");
}

impl cmd_done(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    i = set_done(ns.item, True);
    save_plan(loaded);
    o.out.append(f"{i.name} is done");
}

impl cmd_reopen(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    i = set_done(ns.item, False);
    save_plan(loaded);
    o.out.append(f"{i.name} is open");
}

impl cmd_items(ns: any, o: Outcome) {
    open_plan(o, False);
    found = items();
    if not found {
        o.out.append("no items yet");
        return;
    }
    o.out.extend(table([item_row(i) for i in found]));
}

impl cmd_people(ns: any, o: Outcome) {
    open_plan(o, False);
    found = people();
    if not found {
        o.out.append("no people yet");
        return;
    }
    rows: list[list[str]] = [];
    for p in found {
        names = [t.name for t in teams_of(p)];
        rows.append([p.name, "teams: " + ", ".join(names) if names else "no team"]);
    }
    o.out.extend(table(rows));
}

impl cmd_teams(ns: any, o: Outcome) {
    open_plan(o, False);
    found = teams();
    if not found {
        o.out.append("no teams yet");
        return;
    }
    rows: list[list[str]] = [];
    for t in found {
        names = [p.name for p in members_of(t)];
        rows.append([t.name, "members: " + ", ".join(names) if names else "no members"]);
    }
    o.out.extend(table(rows));
}

impl cmd_holidays(ns: any, o: Outcome) {
    loaded = open_plan(o, False);
    if not loaded.project.holidays {
        o.out.append("no holidays");
        return;
    }
    for h in loaded.project.holidays {
        o.out.append(f"{h}  {parse_date(h).strftime('%A')}");
    }
}

impl cmd_show(ns: any, o: Outcome) {
    open_plan(o, False);
    i = find_item(ns.item);
    state = "done" if is_done(i) else "open";
    if isinstance(i, Task) {
        o.out.append(f"{i.name}: task, {days(i.estimate)}, {state}");
        lead = lead_of(i);
        o.out.append(f"lead: {lead.name}" if lead is not None else "lead: nobody");
        helpers = [h.name for h in helpers_of(i)];
        o.out.append("helpers: " + (", ".join(helpers) if helpers else "none"));
    } elif isinstance(i, Approval) {
        o.out.append(f"{i.name}: approval, 1 working day, {state}");
        approver = approver_of(i);
        o.out.append(f"approver: {approver.name}" if approver is not None else "approver: nobody");
    } else {
        o.out.append(f"{i.name}: milestone, takes no time, {state}");
    }
    waits = waits_of(i);
    o.out.append("waits for:" if waits else "waits for: nothing");
    for w in waits {
        t = wait_target(w);
        row = [
            f"  {t.name}",
            "done" if is_done(t) else "open",
            f"gap {days(w.gap)}" if w.gap else "no gap",
        ];
        if w.reason {
            row.append(f"({w.reason})");
        }
        o.out.append("  ".join(row));
    }
    waiters = waiters_of(i);
    o.out.append("waited on by:" if waiters else "waited on by: nothing");
    for w in waiters {
        s = wait_source(w);
        row = [
            f"  {s.name}",
            "done" if is_done(s) else "open",
            f"gap {days(w.gap)}" if w.gap else "no gap",
        ];
        if w.reason {
            row.append(f"({w.reason})");
        }
        o.out.append("  ".join(row));
    }
}

impl cmd_person(ns: any, o: Outcome) {
    open_plan(o, False);
    p = find_person(ns.name);
    o.out.append(p.name);
    names = [t.name for t in teams_of(p)];
    o.out.append("teams: " + (", ".join(names) if names else "none"));
    rows: list[list[str]] = [];
    for i in items() {
        if is_done(i) {
            continue;
        }
        role = "";
        if lead_of(i) is p {
            role = "lead";
        } elif p in helpers_of(i) {
            role = "helper";
        } elif approver_of(i) is p {
            role = "approver";
        }
        if role {
            rows.append([f"  {i.name}", role]);
        }
    }
    o.out.append("open items:" if rows else "open items: none");
    o.out.extend(table(rows));
}

impl cmd_team(ns: any, o: Outcome) {
    open_plan(o, False);
    t = find_team(ns.name);
    o.out.append(t.name);
    members = members_of(t);
    o.out.append("members:" if members else "members: none");
    rows: list[list[str]] = [];
    for p in members {
        n = len([i for i in items() if not is_done(i) and lead_of(i) is p]);
        rows.append([f"  {p.name}", f"leads {n} open item" if n == 1 else f"leads {n} open items"]);
    }
    o.out.extend(table(rows));
}

impl cmd_assign(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    assign(ns.person, ns.item, ns.role);
    save_plan(loaded);
    o.out.append(
        f"{ns.person} is the {ns.role} on {ns.item}"
            if ns.role == "lead"
            else f"{ns.person} helps on {ns.item}",
    );
}

impl cmd_unassign(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    unassign(ns.person, ns.item);
    save_plan(loaded);
    o.out.append(f"{ns.person} is off {ns.item}");
}

impl cmd_wait(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    w = add_wait(ns.item, ns.on, ns.gap, ns.reason);
    save_plan(loaded);
    line = f"{ns.item} waits for {ns.on}";
    if w.gap {
        line += f", then {days(w.gap)}";
    }
    if w.reason {
        line += f" ({w.reason})";
    }
    o.out.append(line);
}

impl cmd_unwait(ns: any, o: Outcome) {
    loaded = open_plan(o, True);
    remove_wait(ns.item, ns.on);
    save_plan(loaded);
    o.out.append(f"{ns.item} no longer waits for {ns.on}");
}

impl link_rows(found: list[Link]) -> list[str] {
    rows: list[list[str]] = [];
    for l in found {
        rows.append([
            l.item.name,
            f"{l.steps} step" if l.steps == 1 else f"{l.steps} steps",
            "done" if is_done(l.item) else "open",
        ]);
    }
    return table(rows);
}

impl cmd_blocked_by(ns: any, o: Outcome) {
    open_plan(o, False);
    i = find_item(ns.item);
    found = blocked_by(i);
    if not found {
        o.out.append(f"nothing has to finish before {i.name} can start");
        return;
    }
    o.out.extend(link_rows(found));
}

impl cmd_impact(ns: any, o: Outcome) {
    open_plan(o, False);
    i = find_item(ns.item);
    found = impact(i);
    if not found {
        o.out.append(f"nothing moves if {i.name} slips");
        return;
    }
    o.out.extend(link_rows(found));
}

impl cmd_ready(ns: any, o: Outcome) {
    open_plan(o, False);
    found = ready_items();
    if not found {
        o.out.append("nothing open can start today");
        return;
    }
    o.out.extend(table([item_row(i) for i in found]));
}

impl cmd_unowned(ns: any, o: Outcome) {
    open_plan(o, False);
    i = find_item(ns.item);
    hit = first_unowned(i);
    if hit is None {
        o.out.append(f"every open item {i.name} waits on has an owner");
        return;
    }
    steps = [l.steps for l in blocked_by(i) if l.item is hit][0];
    who = "approver" if isinstance(hit, Approval) else "lead";
    o.out.append(
        f"{hit.name}  {kind_of(hit)}, open, no {who}, {steps} step{'' if steps == 1 else 's'} back "
        f"from {i.name}",
    );
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl parse_slip(text: str) -> tuple[str, int] {
    (name, sep, num) = text.rpartition("+");
    if not sep or not name or not num.isdigit() {
        raise UsageError(f"--if takes ITEM+N, as design+3, not '{text}'");
    }
    return (name, int(num));
}

impl schedule_lines(project: Project, cal: Calendar, plan: Schedule) -> list[str] {
    if not plan.slots {
        return [f"{project.name}: every item is done"];
    }
    lines = [
        f"{project.name}: starts {day_text(cal.at(0))}, finishes "
        f"{day_text(cal.at(plan.finish - 1))}, after {days(plan.finish)}",
    ];
    rows: list[list[str]] = [];
    for s in plan.slots {
        if s.length {
            span = [
                f"start {day_text(cal.at(s.start))}",
                f"finish {day_text(cal.at(s.finish - 1))}",
            ];
        } else {
            span = ["", f"reached {day_text(cal.at(max(s.start - 1, 0)))}"];
        }
        mark = "* longest chain" if s.slack == 0 else f"  slack {days(s.slack)}";
        rows.append([s.item.name, kind_of(s.item)] + span + [mark]);
    }
    lines.extend(table(rows));
    lines.append("* on the longest chain: no room to slip");
    return lines;
}

impl cmd_schedule(ns: any, o: Outcome) {
    loaded = open_plan(o, False);
    cal = calendar_of(loaded.project);
    slip: any = ns.slip;
    if slip is None {
        o.out.extend(schedule_lines(loaded.project, cal, make_schedule({})));
        return;
    }
    (name, more) = parse_slip(slip);
    i = find_item(name);
    if is_done(i) {
        raise PlanError(f"'{name}' is done: it cannot slip any more");
    }
    before = make_schedule({});
    after = make_schedule({name: more});
    o.out.append(f"as if {name} took {days(more)} more:");
    o.out.extend(schedule_lines(loaded.project, cal, after));
    moved = after.finish - before.finish;
    was = day_text(cal.at(before.finish - 1));
    if moved == 0 {
        o.out.append(f"the project finish does not move: it stays {was}");
    } else {
        o.out.append(
            f"the project finish moves {days(moved)} later, from {was} to "
            f"{day_text(cal.at(after.finish - 1))}",
        );
    }
}

impl cmd_check(ns: any, o: Outcome) {
    loaded = load_plan(o.path);
    found = list(loaded.problems);
    for l in find_loops() {
        found.append(f"loop of waits, each waiting for the next: {loop_text(l)}");
    }
    if not found {
        o.out.append(f"{o.path}: no problems");
        return;
    }
    o.out.extend(found);
    n = len(found);
    raise PlanError(f"{o.path} has {n} problem{'' if n == 1 else 's'}");
}
