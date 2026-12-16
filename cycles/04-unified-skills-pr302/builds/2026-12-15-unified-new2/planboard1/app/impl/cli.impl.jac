impl add_file_option(p: any) {
    p.add_argument(
        "--file",
        dest="subfile",
        default=None,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
}

impl command(subs: any, called: str, summary: str, details: str = "") -> any {
    p: any = subs.add_parser(
        called,
        help=summary,
        description=summary + ("\n\n" + details if details else ""),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    add_file_option(p);
    return p;
}

impl make_parser -> any {
    parser: any = argparse.ArgumentParser(
        prog="planboard",
        description=ABOUT,
        epilog=EXAMPLES,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    parser.add_argument(
        "--file",
        dest="file",
        default=None,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    subs: any = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    subs.required = True;

    p = command(
        subs,
        "init",
        "start an empty plan",
        "Writes a new plan file with a project name and a start date. Refuses to\n"
        "overwrite a plan that is there unless --force is given.",
    );
    p.add_argument("project", metavar="NAME", help="the project's name");
    p.add_argument("--start", required=True, metavar="DATE", help="the start date, YYYY-MM-DD");
    p.add_argument("--force", action="store_true", help="replace a plan file that is there");

    p = command(
        subs,
        "add",
        "add a task, approval, milestone, person or team",
        "Names are letters, digits, '.', '_' and '-', starting with a letter or digit.",
    );
    adds: any = p.add_subparsers(dest="what", metavar="WHAT", title="what to add");
    adds.required = True;
    q = command(adds, "task", "add a task, which takes an estimate in working days");
    q.add_argument("name", metavar="NAME");
    q.add_argument(
        "--estimate", required=True, type=int, metavar="DAYS", help="working days, 1 or more"
    );
    q.add_argument("--title", default="", help="a longer description");
    q = command(
        adds,
        "approval",
        "add an approval, which always takes 1 working day and has exactly one approver",
    );
    q.add_argument("name", metavar="NAME");
    q.add_argument("--approver", required=True, metavar="PERSON", help="who approves it");
    q.add_argument("--title", default="", help="a longer description");
    q = command(
        adds,
        "milestone",
        "add a milestone, which takes no time, has nobody assigned, and is done when everything it "
        "waits for is done",
    );
    q.add_argument("name", metavar="NAME");
    q.add_argument("--title", default="", help="a longer description");
    q = command(adds, "person", "add a person");
    q.add_argument("name", metavar="NAME");
    q = command(adds, "team", "add a team");
    q.add_argument("name", metavar="NAME");

    p = command(subs, "join", "put a person in a team (a person can be in several)");
    p.add_argument("person", metavar="PERSON");
    p.add_argument("team", metavar="TEAM");
    p = command(subs, "leave", "take a person out of a team");
    p.add_argument("person", metavar="PERSON");
    p.add_argument("team", metavar="TEAM");

    p = command(
        subs,
        "done",
        "mark a task or an approval as done",
        "A milestone cannot be marked: it is done when everything it waits for is done.",
    );
    p.add_argument("item", metavar="ITEM");
    p = command(subs, "reopen", "mark a done task or approval as open again");
    p.add_argument("item", metavar="ITEM");

    p = command(
        subs,
        "assign",
        "put a person on an item: lead or helper of a task, or approver of an approval",
        "A task has one lead at most and any number of helpers; --as lead is the\n"
        "default for a task. An approval has exactly one approver: assigning one\n"
        "replaces the one it had. A milestone has nobody assigned.",
    );
    p.add_argument("item", metavar="ITEM");
    p.add_argument("person", metavar="PERSON");
    p.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        default=None,
        help="the person's role (default: lead for a task, approver for an approval)",
    );
    p = command(subs, "unassign", "take a person off a task");
    p.add_argument("item", metavar="ITEM");
    p.add_argument("person", metavar="PERSON");

    p = command(
        subs,
        "wait",
        "say that ITEM waits for OTHER: ITEM cannot start until OTHER is finished",
        "--gap adds working days between OTHER finishing and ITEM starting, and\n"
        "--reason says why. Saying it again for the same two items replaces the gap\n"
        "and the reason. A wait that would make a loop is refused.",
    );
    p.add_argument("item", metavar="ITEM");
    p.add_argument("other", metavar="OTHER");
    p.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days to wait after OTHER finishes (default 0)",
    );
    p.add_argument(
        "--reason", default="", metavar="TEXT", help="why, e.g. \"needs 2 days to cure\""
    );
    p = command(subs, "unwait", "say that ITEM no longer waits for OTHER");
    p.add_argument("item", metavar="ITEM");
    p.add_argument("other", metavar="OTHER");

    p = command(
        subs,
        "blocked-by",
        "everything that has to finish before ITEM can start, nearest first",
        "Follows waits back as far as they go. Each item is listed once, with how\n"
        "many steps away it is (its nearest path), and whether it is done.",
    );
    p.add_argument("item", metavar="ITEM");
    p = command(
        subs,
        "impact",
        "everything that moves if ITEM slips, nearest first",
        "Follows what waits for ITEM forward as far as it goes. Items that are done\n"
        "do not move, and nothing is followed past them.",
    );
    p.add_argument("item", metavar="ITEM");
    p = command(
        subs,
        "ready",
        "the open items that could start today, because everything they wait for is done",
    );
    p = command(
        subs,
        "unowned",
        "the nearest open item ITEM waits on, directly or not, that has no lead",
        "Searches back from ITEM, nearest first, and stops at the first open task with\n"
        "no lead (or approval with no approver). Milestones need nobody and are passed\n"
        "through.",
    );
    p.add_argument("item", metavar="ITEM");

    p = command(
        subs,
        "schedule",
        "the earliest start and finish of every open item, and when the project finishes",
        "Working days are Monday to Friday, minus the plan's holidays. Each item\n"
        "starts once everything it waits for has finished, plus any gap. Items marked\n"
        "* are on the longest chain: they have no room to slip. Slack is how many\n"
        "working days an item can slip without moving the finish.\n\n"
        "--if ITEM+N shows the schedule as if ITEM took N more working days, and how\n"
        "far the project's finish moves.",
    );
    p.add_argument(
        "--if",
        dest="what_if",
        default=None,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );

    p = command(
        subs,
        "check",
        "read a plan file, perhaps edited by hand, and report every problem in it",
        "Reports each problem on a line: loops, approvals with no approver or with an\n"
        "estimate, milestones with people, tasks with no estimate, names that do not\n"
        "exist, names listed twice, bad dates. Exits 0 when there is none, 1 otherwise.\n"
        "Other commands that change the plan refuse to while it has problems.",
    );

    p = command(subs, "holiday", "add or remove holidays, which are not working days");
    hols: any = p.add_subparsers(dest="what", metavar="ACTION", title="actions");
    hols.required = True;
    q = command(hols, "add", "add holidays");
    q.add_argument("days", nargs="+", metavar="DATE", help="YYYY-MM-DD");
    q = command(hols, "remove", "remove holidays");
    q.add_argument("days", nargs="+", metavar="DATE", help="YYYY-MM-DD");

    p = command(subs, "list", "list items, people, teams or holidays, one a line");
    lists: any = p.add_subparsers(dest="what", metavar="WHAT", title="what to list");
    lists.required = True;
    q = command(
        lists, "items", "list the work items: name, kind, size, status, who owns it, title"
    );
    q.add_argument("--open", action="store_true", help="only the items not done");
    command(lists, "people", "list the people and their teams");
    command(lists, "teams", "list the teams and their members");
    command(lists, "holidays", "list the holidays");

    p = command(subs, "show", "show everything known about an item, a person or a team");
    shows: any = p.add_subparsers(dest="what", metavar="WHAT", title="what to show");
    shows.required = True;
    q = command(
        shows,
        "item",
        "show an item: its kind, size and status, who is on it, what it waits for and what waits "
        "for it",
    );
    q.add_argument("name", metavar="ITEM");
    q = command(
        shows, "person", "show a person: their teams, and their open items with their role on each"
    );
    q.add_argument("name", metavar="PERSON");
    q = command(shows, "team", "show a team: its members and how many open items each one leads");
    q.add_argument("name", metavar="TEAM");
    return parser;
}

impl parse(argv: list[str], reply: Reply) -> any {
    parser = make_parser();
    out = io.StringIO();
    err = io.StringIO();
    sys.stdout = out;
    sys.stderr = err;
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        c: any = e.code;
        reply.code = c if isinstance(c, int) else (0 if c is None else 2);
    } finally {
        sys.stdout = sys.__stdout__;
        sys.stderr = sys.__stderr__;
    }
    reply.out.extend(out.getvalue().splitlines());
    reply.err.extend(err.getvalue().splitlines());
    return args;
}

impl name_arg(value: any, what: str) -> str {
    text: str = value;
    if not is_good_name(text) {
        raise Usage(
            f"'{text}' is not a good {what} name: use letters, digits, '.', '_' and '-', starting "
            f"with a letter or digit",
        );
    }
    return text;
}

impl day_arg(value: any) -> str {
    text: str = value;
    if parse_day(text) is None {
        raise Usage(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
    return text;
}

impl read_for_change(path: str) -> Plan {
    loaded = read_plan(path);
    if loaded.problems {
        raise PlanError(
            f"{path} has {len(loaded.problems)} problem(s), so it will not be changed; run: "
            f"planboard check",
        );
    }
    return loaded.plan;
}

impl read_for_look(path: str, reply: Reply) -> Plan {
    loaded = read_plan(path);
    found = problems_in(loaded);
    if found {
        reply.err.append(
            f"warning: {path} has {len(found)} problem(s), so answers may be incomplete; run: "
            f"planboard check",
        );
    }
    return loaded.plan;
}

impl change(path: str, work: Callable[[Plan], list[str]]) -> list[str] {
    plan = read_for_change(path);
    lines = work(plan);
    write_plan(plan, path);
    return lines;
}

impl run_init(args: any, path: str) -> list[str] {
    project: str = args.project;
    if not project.strip() {
        raise Usage("the project name is empty");
    }
    start = day_arg(args.start);
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} is there already; use --force to replace it");
    }
    plan = fresh_plan(project, start);
    write_plan(plan, path);
    return [f"started plan '{project}' in {path}, starting {start}"];
}

impl run_add(args: any, path: str) -> list[str] {
    what: str = args.what;
    title: str = args.title if what in ["task", "approval", "milestone"] else "";
    called = name_arg(args.name, "item" if what in ["task", "approval", "milestone"] else what);
    if what == "task" {
        estimate: int = args.estimate;
        if estimate < 1 {
            raise Usage(f"--estimate must be 1 or more working days, not {estimate}");
        }
        return change(path, lambda (p: Plan) -> list[str] { add_task(p, called, estimate, title) });
    }
    if what == "approval" {
        approver = name_arg(args.approver, "person");
        return change(
            path, lambda (p: Plan) -> list[str] { add_approval(p, called, approver, title) }
        );
    }
    if what == "milestone" {
        return change(path, lambda (p: Plan) -> list[str] { add_milestone(p, called, title) });
    }
    if what == "person" {
        return change(path, lambda (p: Plan) -> list[str] { add_person(p, called) });
    }
    return change(path, lambda (p: Plan) -> list[str] { add_team(p, called) });
}

impl run_holiday(args: any, path: str) -> list[str] {
    what: str = args.what;
    raw: list[str] = args.days;
    days = [day_arg(d) for d in raw];
    if what == "add" {
        return change(path, lambda (p: Plan) -> list[str] { add_holidays(p, days) });
    }
    return change(path, lambda (p: Plan) -> list[str] { remove_holidays(p, days) });
}

impl run_list(args: any, path: str, reply: Reply) -> list[str] {
    what: str = args.what;
    plan = read_for_look(path, reply);
    if what == "items" {
        open_only: bool = args.open;
        return list_items(plan, open_only);
    }
    if what == "people" {
        return list_people(plan);
    }
    if what == "teams" {
        return list_teams(plan);
    }
    return list_holidays(plan);
}

impl run_show(args: any, path: str, reply: Reply) -> list[str] {
    what: str = args.what;
    called: str = args.name;
    plan = read_for_look(path, reply);
    if what == "item" {
        return show_item(plan, called);
    }
    if what == "person" {
        return show_person(plan, called);
    }
    return show_team(plan, called);
}

impl dispatch(args: any, path: str, reply: Reply) -> list[str] {
    cmd: str = args.command;
    match cmd {
        case "init":
            return run_init(args, path);
        case "add":
            return run_add(args, path);
        case "join":
            who: str = args.person;
            team_name: str = args.team;
            return change(path, lambda (p: Plan) -> list[str] { join_team(p, who, team_name) });
        case "leave":
            who: str = args.person;
            team_name: str = args.team;
            return change(path, lambda (p: Plan) -> list[str] { leave_team(p, who, team_name) });
        case "done":
            called: str = args.item;
            return change(path, lambda (p: Plan) -> list[str] { mark_done(p, called, True) });
        case "reopen":
            called: str = args.item;
            return change(path, lambda (p: Plan) -> list[str] { mark_done(p, called, False) });
        case "assign":
            called: str = args.item;
            who: str = args.person;
            role: str | None = args.role;
            return change(path, lambda (p: Plan) -> list[str] { assign(p, called, who, role) });
        case "unassign":
            called: str = args.item;
            who: str = args.person;
            return change(path, lambda (p: Plan) -> list[str] { unassign(p, called, who) });
        case "wait":
            called: str = args.item;
            other: str = args.other;
            gap: int = args.gap;
            reason: str = args.reason;
            if gap < 0 {
                raise Usage(f"--gap cannot be negative, not {gap}");
            }
            return change(
                path, lambda (p: Plan) -> list[str] { add_wait(p, called, other, gap, reason) }
            );
        case "unwait":
            called: str = args.item;
            other: str = args.other;
            return change(path, lambda (p: Plan) -> list[str] { remove_wait(p, called, other) });
        case "blocked-by":
            called: str = args.item;
            return show_blocked_by(read_for_look(path, reply), called);
        case "impact":
            called: str = args.item;
            return show_impact(read_for_look(path, reply), called);
        case "ready":
            return show_ready(read_for_look(path, reply));
        case "unowned":
            called: str = args.item;
            return show_unowned(read_for_look(path, reply), called);
        case "schedule":
            raw: str | None = args.what_if;
            if raw is None {
                return show_schedule(read_for_look(path, reply), None, 0);
            }
            (called, plus, count) = raw.rpartition("+");
            if not plus or not called or not count.isdigit() or int(count) < 1 {
                raise Usage(
                    f"--if takes ITEM+N, where N is a whole number of working days, 1 or more: not "
                    f"'{raw}'",
                );
            }
            return show_schedule(read_for_look(path, reply), called, int(count));
        case "check":
            found = problems_in(read_plan(path));
            if not found {
                return [f"{path}: no problems found"];
            }
            reply.code = 1;
            return found;
        case "holiday":
            return run_holiday(args, path);
        case "list":
            return run_list(args, path, reply);
        case "show":
            return run_show(args, path, reply);
    }
    raise Usage(f"unknown command '{cmd}'");
}

impl run_cli(argv: list[str]) -> Reply {
    reply = Reply();
    args = parse(argv, reply);
    if args is None {
        return reply;
    }
    main_file: any = args.file;
    sub_file: any = args.subfile;
    path: str = "plan.json";
    if sub_file is not None {
        path = sub_file;
    } elif main_file is not None {
        path = main_file;
    }
    cmd: str = args.command;
    what: any = getattr(args, "what", None);
    if what is not None {
        cmd = f"{cmd} {what}";
    }
    try {
        reply.out.extend(dispatch(args, path, reply));
    } except Usage as e {
        reply.err.append(f"planboard {cmd}: error: {e}");
        reply.err.append(f"run: planboard {cmd} --help");
        reply.code = 2;
    } except PlanError as e {
        reply.err.append(f"error: {e}");
        reply.code = 1;
    }
    return reply;
}
