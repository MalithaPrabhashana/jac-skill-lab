impl build_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in this folder)",
    );
    ap = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and ask it questions: what holds an item up, what slips "
            "if it slips, and when the whole thing can finish.",
        epilog="Run `planboard COMMAND --help` to see what a command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    ap.add_argument(
        "--file",
        dest="top_file",
        default="plan.json",
        metavar="PATH",
        help="the plan file (default: plan.json in this folder)",
    );
    sub = ap.add_subparsers(dest="command", metavar="COMMAND", required=True);
    p = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date.",
    );
    p.add_argument("name", help="the project's name");
    p.add_argument(
        "--start", required=True, metavar="DATE", help="the first day of work, YYYY-MM-DD"
    );
    p.add_argument("--force", action="store_true", help="replace a plan that is there already");
    add = sub.add_parser(
        "add",
        help="add an item, a person, a team or a holiday",
        description="Add a work item (task, approval, milestone), a person, a team or a holiday.",
    );
    adds = add.add_subparsers(dest="what", metavar="WHAT", required=True);
    p = adds.add_parser(
        "task",
        parents=[common],
        help="a task, with an estimate in working days",
        description="Add a task: work with an estimate in working days, one lead at most and any "
            "number of helpers.",
    );
    p.add_argument("name", help="the task's name, unique among items");
    p.add_argument(
        "--estimate",
        type=int,
        required=True,
        metavar="DAYS",
        help="working days it takes, 1 or more",
    );
    p.add_argument("--title", default="", help="a longer description");
    p = adds.add_parser(
        "approval",
        parents=[common],
        help="an approval, which takes 1 working day and has one approver",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    p.add_argument("name", help="the approval's name, unique among items");
    p.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");
    p.add_argument("--title", default="", help="a longer description");
    p = adds.add_parser(
        "milestone",
        parents=[common],
        help="a milestone, which takes no time and has nobody on it",
        description="Add a milestone: it takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    p.add_argument("name", help="the milestone's name, unique among items");
    p.add_argument("--title", default="", help="a longer description");
    p = adds.add_parser("person", parents=[common], help="a person", description="Add a person.");
    p.add_argument("name", help="the person's name, unique among people");
    p = adds.add_parser("team", parents=[common], help="a team", description="Add a team.");
    p.add_argument("name", help="the team's name, unique among teams");
    p = adds.add_parser(
        "holiday",
        parents=[common],
        help="a day off that is not a working day",
        description="Add a holiday: a day the schedule does not count as a working day.",
    );
    p.add_argument("day", metavar="DATE", help="the day, YYYY-MM-DD");
    p = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    p.add_argument("person", help="the person");
    p.add_argument("team", help="the team");
    p = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is done by itself, as soon as "
            "everything it waits for is.",
    );
    p.add_argument("item", help="the task or approval");
    p = sub.add_parser(
        "list",
        parents=[common],
        help="list items, people, teams or holidays",
        description="List the plan's items, people, teams or holidays, one a line.",
    );
    p.add_argument("what", choices=["items", "people", "teams", "holidays"], help="what to list");
    show = sub.add_parser(
        "show",
        help="show one item, person or team",
        description="Show one item, person or team with everything known about it.",
    );
    shows = show.add_subparsers(dest="what", metavar="WHAT", required=True);
    p = shows.add_parser(
        "item",
        parents=[common],
        help="an item: what it waits for, what waits for it, who is on it",
        description="Show an item: its kind and state, what it waits for and what waits for it "
            "directly (each with gap and reason), and who is on it.",
    );
    p.add_argument("name", help="the item");
    p = shows.add_parser(
        "person",
        parents=[common],
        help="a person: their teams and open items",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    p.add_argument("name", help="the person");
    p = shows.add_parser(
        "team",
        parents=[common],
        help="a team: its members and what each leads",
        description="Show a team: its members, and how many open items each one leads.",
    );
    p.add_argument("name", help="the team");
    p = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task (lead or helper) or an approval (approver)",
        description="Put a person on an item: on a task as its lead (one at most) or as a helper "
            "(any number), on an approval as its approver, which replaces the one before. Nobody "
            "is assigned to a milestone.",
    );
    p.add_argument("item", help="the task or approval");
    p.add_argument("person", help="the person");
    p.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        default=None,
        help="the person's role (default: lead on a task, approver on an approval)",
    );
    p = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off an item",
        description="Take a person off an item, whatever their role on it.",
    );
    p.add_argument("item", help="the item");
    p.add_argument("person", help="the person");
    p = sub.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM waits for ON: ITEM cannot start until ON is finished, and GAP "
            "more working days have passed. Saying it again changes the gap and reason. A wait "
            "that would make a loop is refused.",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("on", help="the item it waits for");
    p.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days to leave between them (default: 0)",
    );
    p.add_argument("--reason", default="", help="why, e.g. \"needs 2 days to cure\"");
    p = sub.add_parser(
        "unwait",
        parents=[common],
        help="say that an item no longer waits for another",
        description="Remove the wait of ITEM for ON.",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("on", help="the item it waits for");
    p = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is.",
    );
    p.add_argument("item", help="the item");
    p = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if an item slips",
        description="List every open item that moves if ITEM slips, however far forward, nearest "
            "first, each with how many steps away it is.",
    );
    p.add_argument("item", help="the item");
    sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open items that could start today, because everything they wait for "
            "is done.",
    );
    p = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item an item waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has nobody to answer for it: a task with no lead or an approval with no approver. "
            "Milestones are skipped, as nobody leads one. It stops at the first one found.",
    );
    p.add_argument("item", help="the item");
    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file edited by hand",
        description="Read the plan file, which someone may have edited by hand, and report every "
            "problem: loops, approvals with no approver or with an estimate, milestones with "
            "people on them, names that do not exist, and anything else that is not a plan. Exits "
            "with 1 when there is a problem.",
    );
    p = sub.add_parser(
        "schedule",
        parents=[common],
        help="the earliest dates of every open item, and when the project finishes",
        description="Work out the earliest start and finish of every open item from the project's "
            "start date, the estimates, the gaps and the working days (Monday to Friday, less the "
            "plan's holidays), and the date the project finishes. Items marked * are on the "
            "longest chain: they have no room to slip.",
        epilog="--if spec+3 shows the schedule as if spec took 3 more working days, and how far "
            "the project finish moves.",
    );
    p.add_argument(
        "--if",
        dest="shift",
        type=parse_shift,
        default=None,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );
    return ap;
}

impl parse_shift(text: str) -> tuple[str, int] {
    (called, plus, count) = text.rpartition("+");
    if not plus or not called or not count.isdigit() {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not ITEM+N: write the item, a plus and a whole number of working days, "
            f"e.g. spec+3",
        );
    }
    return (called, int(count));
}

impl when(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_rows(sched: Schedule) -> list[str] {
    rows: list[list[str]] = [["", "ITEM", "KIND", "DAYS", "START", "FINISH", "ROOM"]];
    for s in sched.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            kind_of(s.item),
            str(s.length),
            when(sched.start_of(s)),
            when(sched.end_of(s)),
            str(s.room()),
        ]);
    }
    return table(rows, "  ");
}

impl cmd_schedule(args: any, out: Outcome) {
    path: str = args.file;
    read_plan(path);
    shift: tuple[str, int] | None = args.shift;
    pr = project();
    base = plan_schedule();
    if shift is None {
        if not base.slots {
            out.lines.append(
                f"{pr.name}: every item is done, so there is nothing left to schedule"
            );
            return;
        }
        out.lines.append(f"{pr.name}: schedule from {when(base.calendar.day(0))}");
        out.lines.extend(schedule_rows(base));
        out.lines.append(
            f"The project finishes {when(base.finish_date())}, after {days(base.finish)}."
        );
        out.lines.append(
            "* on the longest chain: no room to slip. ROOM: working days an item can slip without "
            "moving the finish.",
        );
        return;
    }
    (called, more) = shift;
    it = item_named(called);
    if is_done(it) {
        raise PlanError(f"\"{called}\" is done: it cannot take longer");
    }
    moved = plan_schedule({called: more});
    room = 0;
    for s in base.slots {
        if s.item == it {
            room = s.room();
        }
    }
    total = length_of_item(it) + more;
    out.lines.append(
        f"{pr.name}: schedule from {when(moved.calendar.day(0))}, as if {called} took {more} more "
        f"working "
            + ("day" if more == 1 else "days")
            + f" ({total} in all)",
    );
    out.lines.extend(schedule_rows(moved));
    shift_by = moved.finish - base.finish;
    if shift_by == 0 {
        out.lines.append(
            f"The project still finishes {when(base.finish_date())}: the finish does not move "
            f"({called} had {days(room)} of room).",
        );
    } else {
        out.lines.append(
            f"The project finishes {when(moved.finish_date())} instead of "
            f"{when(base.finish_date())}: the finish moves {days(shift_by)} later.",
        );
    }
    out.lines.append(
        "* on the longest chain: no room to slip. ROOM: working days an item can slip without "
        "moving the finish.",
    );
}

impl run(argv: list[str]) -> Outcome {
    out = Outcome();
    ap = build_parser();
    args: any = None;
    try {
        args = ap.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        if code is None {
            out.status = 0;
        } elif isinstance(code, int) {
            out.status = code;
        } else {
            out.status = 2;
        }
        return out;
    }
    if not hasattr(args, "file") {
        args.file = args.top_file;
    }
    try {
        perform(args, out);
    } except PlanError as e {
        out.errors.append(f"planboard: {e}");
        out.status = 1;
    }
    return out;
}

impl perform(args: any, out: Outcome) {
    command: str = args.command;
    if command == "init" {
        cmd_init(args, out);
    } elif command == "add" {
        cmd_add(args, out);
    } elif command == "join" {
        path: str = args.file;
        read_plan(path);
        who: str = args.person;
        team: str = args.team;
        if join_team(who, team) {
            save_plan(path);
            out.lines.append(f"{who} is now in {team}");
        } else {
            out.lines.append(f"{who} is in {team} already");
        }
    } elif command == "done" {
        path: str = args.file;
        read_plan(path);
        called: str = args.item;
        if mark_done(called) {
            save_plan(path);
            out.lines.append(f"{called} is done");
        } else {
            out.lines.append(f"{called} was done already");
        }
    } elif command == "list" {
        cmd_list(args, out);
    } elif command == "show" {
        cmd_show(args, out);
    } elif command in ["assign", "unassign", "wait", "unwait"] {
        cmd_link(command, args, out);
    } elif command in ["blocked-by", "impact", "ready", "unowned"] {
        cmd_chain(command, args, out);
    } elif command == "schedule" {
        cmd_schedule(args, out);
    } elif command == "check" {
        cmd_check(args, out);
    }
}

impl cmd_check(args: any, out: Outcome) {
    path: str = args.file;
    loaded = load_plan(path);
    problems: list[str] = list(loaded.broken) + list(loaded.rules);
    for ring in find_loops() {
        problems.append(f"loop: {loop_text(ring)} (each waits for the next)");
    }
    if not problems {
        out.lines.append(f"{path}: no problems");
        return;
    }
    word = "problem" if len(problems) == 1 else "problems";
    out.lines.append(f"{path}: {len(problems)} {word}");
    for p in problems {
        out.lines.append(f"  {p}");
    }
    out.status = 1;
}

impl steps_text(n: int) -> str {
    return "1 step" if n == 1 else f"{n} steps";
}

impl loop_note(it: Item, out: Outcome) {
    ring = loop_through(it);
    if ring {
        out.lines.append(
            f"note: {it.name} is on a loop ({loop_text(ring)}); `planboard check` lists every "
            f"problem",
        );
    }
}

impl cmd_chain(command: str, args: any, out: Outcome) {
    path: str = args.file;
    read_plan(path);
    if command == "ready" {
        starts = ready();
        if not starts {
            if all([is_done(it) for it in all_items()]) {
                out.lines.append("nothing is open: every item is done");
            } else {
                out.lines.append(
                    "nothing can start today: every open item waits for something open"
                );
            }
            return;
        }
        out.lines.extend(
            table([[it.name, kind_of(it), length_of(it), who_line(it)] for it in starts])
        );
        return;
    }
    called: str = args.item;
    it = item_named(called);
    if command == "blocked-by" {
        found = blocked_by(it);
        if not found {
            out.lines.append(f"{called} waits for nothing: it can start as soon as the plan does");
        } else {
            out.lines.append(f"{called} cannot start until these finish (nearest first):");
            out.lines.extend(
                table(
                    [
                        [r.item.name, steps_text(r.steps), kind_of(r.item), status_of(r.item)]
                        for r in found
                    ],
                    "  ",
                ),
            );
        }
        loop_note(it, out);
    } elif command == "impact" {
        found = impact(it);
        if is_done(it) {
            out.lines.append(f"{called} is done: it cannot slip");
        } elif not found {
            out.lines.append(f"nothing open waits for {called}: if it slips, nothing else moves");
        } else {
            out.lines.append(f"if {called} slips, these move (nearest first):");
            out.lines.extend(
                table([[r.item.name, steps_text(r.steps), kind_of(r.item)] for r in found], "  ")
            );
        }
        loop_note(it, out);
    } else {
        hit = unowned(it);
        if hit is None {
            out.lines.append(
                f"every open task and approval {called} waits on has someone to answer for it"
            );
        } else {
            missing = "approver" if isinstance(hit.item, Approval) else "lead";
            out.lines.append(
                f"{hit.item.name}: {kind_of(hit.item)}, open, no {missing}, "
                f"{steps_text(hit.steps)} back from {called}",
            );
        }
    }
}

impl cmd_link(command: str, args: any, out: Outcome) {
    path: str = args.file;
    called: str = args.item;
    read_plan(path);
    if command == "assign" {
        who: str = args.person;
        role: str | None = args.role;
        if role is None {
            role = "approver" if isinstance(item_named(called), Approval) else "lead";
        }
        out.lines.append(assign(called, who, role));
    } elif command == "unassign" {
        who: str = args.person;
        unassign(called, who);
        out.lines.append(f"{who} is off {called}");
    } elif command == "wait" {
        on: str = args.on;
        gap: int = args.gap;
        reason: str = args.reason;
        ring = would_loop(called, on);
        if ring {
            raise PlanError(
                f"refused: if {called} waited for {on} the plan would have a loop: "
                f"{loop_text(ring)} (each waits for the next)",
            );
        }
        fresh = add_wait(called, on, gap, reason);
        shown = WaitsFor(gap=gap, reason=reason);
        out.lines.append(
            f"{called} waits for {wait_line(on, shown)}" + ("" if fresh else " (changed)")
        );
    } else {
        on: str = args.on;
        remove_wait(called, on);
        out.lines.append(f"{called} no longer waits for {on}");
    }
    save_plan(path);
}

impl table(rows: list[list[str]], indent: str = "") -> list[str] {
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
        lines.append((indent + "  ".join(cells)).rstrip());
    }
    return lines;
}

impl days(n: int) -> str {
    return f"{n} working day" if n == 1 else f"{n} working days";
}

impl names(people: list[Person]) -> str {
    return ", ".join([p.name for p in people]);
}

impl who_line(it: Item) -> str {
    parts: list[str] = [];
    for (role, label) in [("approver", "approver"), ("lead", "lead"), ("helper", "helpers")] {
        on = people_on(it, role);
        if on {
            parts.append(f"{label} {names(on)}");
        }
    }
    if isinstance(it, Task) and lead_of(it) is None {
        parts.insert(0, "no lead");
    }
    if isinstance(it, Approval) and not people_on(it, "approver") {
        parts.insert(0, "no approver");
    }
    return "; ".join(parts);
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl length_of(it: Item) -> str {
    if isinstance(it, Task) {
        return f"{it.estimate}d";
    }
    if isinstance(it, Approval) {
        return "1d";
    }
    return "0d";
}

impl wait_line(name: str, w: WaitsFor) -> str {
    notes: list[str] = [];
    if w.gap {
        notes.append(f"gap {days(w.gap)}");
    }
    if w.reason {
        notes.append(f"\"{w.reason}\"");
    }
    return f"{name} ({', '.join(notes)})" if notes else name;
}

impl cmd_init(args: any, out: Outcome) {
    path: str = args.file;
    called: str = args.name;
    start: str = args.start;
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"there is a plan at {path} already (use --force to replace it)");
    }
    start_plan(called, start);
    d = parse_date(start);
    save_plan(path);
    out.lines.append(f"started {called}, from {d.strftime('%a %Y-%m-%d')}, in {path}");
}

impl cmd_add(args: any, out: Outcome) {
    path: str = args.file;
    what: str = args.what;
    read_plan(path);
    if what == "task" {
        called: str = args.name;
        estimate: int = args.estimate;
        title: str = args.title;
        add_task(called, estimate, title);
        out.lines.append(f"added task {called}, {days(estimate)}");
    } elif what == "approval" {
        called: str = args.name;
        approver: str = args.approver;
        title: str = args.title;
        add_approval(called, approver, title);
        out.lines.append(f"added approval {called}, approved by {approver}");
    } elif what == "milestone" {
        called: str = args.name;
        title: str = args.title;
        add_milestone(called, title);
        out.lines.append(f"added milestone {called}");
    } elif what == "person" {
        called: str = args.name;
        add_person(called);
        out.lines.append(f"added person {called}");
    } elif what == "team" {
        called: str = args.name;
        add_team(called);
        out.lines.append(f"added team {called}");
    } elif what == "holiday" {
        day: str = args.day;
        d = parse_date(day);
        if add_holiday(day) {
            out.lines.append(f"added the holiday {d.strftime('%a %Y-%m-%d')}");
        } else {
            out.lines.append(f"{d.isoformat()} is a holiday already");
            return;
        }
    }
    save_plan(path);
}

impl cmd_list(args: any, out: Outcome) {
    path: str = args.file;
    what: str = args.what;
    read_plan(path);
    if what == "items" {
        items = all_items();
        if not items {
            out.lines.append("no items yet");
            return;
        }
        rows: list[list[str]] = [];
        for it in items {
            rows.append([it.name, kind_of(it), length_of(it), status_of(it), who_line(it)]);
        }
        out.lines.extend(table(rows));
    } elif what == "people" {
        people = all_people();
        if not people {
            out.lines.append("no people yet");
            return;
        }
        rows: list[list[str]] = [];
        for p in people {
            teams = [t.name for t in teams_of(p)];
            open_count = len([a for a in roles_of(p) if not is_done([a -->][0])]);
            rows.append([
                p.name,
                "teams: " + (", ".join(teams) if teams else "none"),
                f"{open_count} open item" + ("" if open_count == 1 else "s"),
            ]);
        }
        out.lines.extend(table(rows));
    } elif what == "teams" {
        every_team = all_teams();
        if not every_team {
            out.lines.append("no teams yet");
            return;
        }
        rows: list[list[str]] = [];
        for t in every_team {
            members = members_of(t);
            count = f"{len(members)} member" + ("" if len(members) == 1 else "s");
            rows.append([t.name, count + (": " + names(members) if members else "")]);
        }
        out.lines.extend(table(rows));
    } elif what == "holidays" {
        held = project().holidays;
        if not held {
            out.lines.append("no holidays");
            return;
        }
        for h in held {
            out.lines.append(date.fromisoformat(h).strftime("%Y-%m-%d %a"));
        }
    }
}

impl cmd_show(args: any, out: Outcome) {
    path: str = args.file;
    what: str = args.what;
    called: str = args.name;
    read_plan(path);
    if what == "item" {
        show_item(item_named(called), out);
    } elif what == "person" {
        show_person(person_named(called), out);
    } else {
        show_team(team_named(called), out);
    }
}

impl show_item(it: Item, out: Outcome) {
    out.lines.append(f"{it.name}: {kind_of(it)}, {status_of(it)}");
    if it.title {
        out.lines.append(f"  title: {it.title}");
    }
    if isinstance(it, Task) {
        out.lines.append(f"  estimate: {days(it.estimate)}");
    } elif isinstance(it, Approval) {
        out.lines.append("  takes: 1 working day");
        approvers = people_on(it, "approver");
        out.lines.append(f"  approver: {names(approvers) if approvers else 'none'}");
    } else {
        out.lines.append("  takes: no time; done when everything it waits for is done");
    }
    if isinstance(it, Task) {
        lead = lead_of(it);
        out.lines.append(f"  lead: {lead.name if lead is not None else 'none'}");
        helpers = people_on(it, "helper");
        out.lines.append(f"  helpers: {names(helpers) if helpers else 'none'}");
    }
    before = waits_on(it);
    out.lines.append("  waits for: " + ("" if before else "nothing"));
    for w in before {
        other = [w -->][0];
        out.lines.append(f"    {wait_line(other.name, w)}, {status_of(other)}");
    }
    after = waited_by(it);
    out.lines.append("  waited on by: " + ("" if after else "nothing"));
    for w in after {
        other = [w <--][0];
        out.lines.append(f"    {wait_line(other.name, w)}, {status_of(other)}");
    }
    out.lines = [line.rstrip() for line in out.lines];
}

impl show_person(p: Person, out: Outcome) {
    out.lines.append(p.name);
    teams = [t.name for t in teams_of(p)];
    out.lines.append("  teams: " + (", ".join(teams) if teams else "none"));
    rows: list[list[str]] = [];
    for a in roles_of(p) {
        it = [a -->][0];
        if not is_done(it) {
            rows.append([it.name, a.role, kind_of(it)]);
        }
    }
    if rows {
        out.lines.append("  open items:");
        out.lines.extend(table(rows, "    "));
    } else {
        out.lines.append("  open items: none");
    }
}

impl show_team(t: Team, out: Outcome) {
    out.lines.append(t.name);
    members = members_of(t);
    if not members {
        out.lines.append("  members: none");
        return;
    }
    out.lines.append("  members:");
    rows: list[list[str]] = [];
    for p in members {
        n = len([a for a in roles_of(p) if a.role == "lead" and not is_done([a -->][0])]);
        rows.append([p.name, f"leads {n} open item" + ("" if n == 1 else "s")]);
    }
    out.lines.extend(table(rows, "    "));
}
