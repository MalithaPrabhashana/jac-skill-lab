impl day_arg(text: str) -> str {
    if parse_day(text) is None {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
    return text;
}

impl count_arg(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"'{text}' is below 0");
    }
    return n;
}

impl build_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        metavar="PATH",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips when it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what a command takes.\n\n"
            "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command "
            "line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    p.add_argument(
        "--file",
        metavar="PATH",
        default="plan.json",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = p.add_subparsers(dest="command", required=True, metavar="COMMAND");
    add_commands(sub, common);
    return p;
}

impl add_commands(sub: any, common: argparse.ArgumentParser) {
    raw = argparse.RawDescriptionHelpFormatter;
    c = sub.add_parser(
        "init",
        parents=[common],
        formatter_class=raw,
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date.",
        epilog="example:\n  planboard init Apollo --start 2027-01-04",
    );
    c.add_argument("project", help="the project's name");
    c.add_argument(
        "--start",
        required=True,
        type=day_arg,
        metavar="DATE",
        help="the first day of the project, YYYY-MM-DD",
    );
    c.add_argument("--force", action="store_true", help="replace a plan file that exists");

    c = sub.add_parser(
        "add",
        parents=[common],
        formatter_class=raw,
        help="add a person, team, task, approval, milestone or holiday",
        description="Add something to the plan. Names are letters, digits, '_', '-' and '.', and "
            "each name is used once in a plan.",
        epilog="examples:\n"
            "  planboard add person ann\n"
            "  planboard add team eng\n"
            "  planboard add task design --estimate 3 --title \"Design the API\"\n"
            "  planboard add approval signoff --approver ann\n"
            "  planboard add milestone beta\n"
            "  planboard add holiday 2027-01-01",
    );
    kinds = c.add_subparsers(dest="kind", required=True, metavar="KIND");
    k = kinds.add_parser(
        "person", parents=[common], help="a person who does work", description="Add a person."
    );
    k.add_argument("name");
    k = kinds.add_parser(
        "team",
        parents=[common],
        help="a team of people",
        description="Add a team. Put people in it with `planboard join`.",
    );
    k.add_argument("name");
    k = kinds.add_parser(
        "task",
        parents=[common],
        help="work with an estimate in working days",
        description="Add a task: work that takes an estimated number of working days.",
    );
    k.add_argument("name");
    k.add_argument(
        "--estimate",
        required=True,
        type=count_arg,
        metavar="DAYS",
        help="working days it takes, 1 or more",
    );
    k.add_argument("--title", default="", help="a longer description");
    k = kinds.add_parser(
        "approval",
        parents=[common],
        help="a sign-off: 1 working day, one approver",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    k.add_argument("name");
    k.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");
    k.add_argument("--title", default="", help="a longer description");
    k = kinds.add_parser(
        "milestone",
        parents=[common],
        help="a point in time, done when what it waits for is done",
        description="Add a milestone: it takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    k.add_argument("name");
    k.add_argument("--title", default="", help="a longer description");
    k = kinds.add_parser(
        "holiday",
        parents=[common],
        help="a day nobody works",
        description="Add a holiday: a day that is not a working day.",
    );
    k.add_argument("day", type=day_arg, metavar="DATE", help="YYYY-MM-DD");

    c = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");
    c = sub.add_parser(
        "leave",
        parents=[common],
        help="take a person out of a team",
        description="Take a person out of a team.",
    );
    c.add_argument("person");
    c.add_argument("team");

    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is done when everything it waits "
            "for is done, and is never marked by hand.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "reopen",
        parents=[common],
        help="mark a done task or approval open again",
        description="Mark a task or an approval that was done as open again.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "list",
        parents=[common],
        help="list items, people, teams or holidays",
        description="List the plan's items, people, teams or holidays, one a line.",
    );
    c.add_argument(
        "what",
        choices=["items", "people", "teams", "holidays"],
        help="items, people, teams or holidays",
    );
    c.add_argument("--open", action="store_true", help="with items: only the open ones");

    c = sub.add_parser(
        "show",
        parents=[common],
        help="show an item, a person or a team",
        description="Show everything known about one item, person or team.\n\n"
            "An item: what it waits for and what waits for it, each with its gap and reason, and "
            "who is on it.\n"
            "A person: their teams, and their open items with their role on each.\n"
            "A team: its members, and how many open items each one leads.",
        formatter_class=raw,
    );
    c.add_argument("name");

    add_link_commands(sub, common);
    add_chain_commands(sub, common);
    add_schedule_commands(sub, common);
    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file edited by hand",
        description="Read the plan file and report every problem in it, one a line: loops of "
            "waits, approvals with no approver or with an estimate, milestones with people, names "
            "that do not exist, and the like. Exits 1 when there is any.",
    );
    sub.add_parser(
        "status",
        parents=[common],
        help="the project, and how many items are open",
        description="Print the project's name, start date and counts.",
    );
}

impl dispatch(args: any) -> list[str] {
    command: str = args.command;
    if command == "add" {
        kind: str = args.kind;
        if kind == "person" {
            return [add_person(args.name)];
        }
        if kind == "team" {
            return [add_team(args.name)];
        }
        if kind == "task" {
            return [add_task(args.name, args.estimate, args.title)];
        }
        if kind == "approval" {
            return [add_approval(args.name, args.approver, args.title)];
        }
        if kind == "milestone" {
            return [add_milestone(args.name, args.title)];
        }
        return [add_holiday(args.day)];
    }
    if command == "join" {
        return [join_team(args.person, args.team)];
    }
    if command == "leave" {
        return [leave_team(args.person, args.team)];
    }
    if command == "done" {
        return [mark_done(args.item)];
    }
    if command == "reopen" {
        return [reopen(args.item)];
    }
    if command == "list" {
        what: str = args.what;
        if what == "items" {
            return list_items(args.open);
        }
        if what == "people" {
            return list_people();
        }
        if what == "teams" {
            return list_teams();
        }
        return list_holidays();
    }
    if command == "show" {
        return show(args.name);
    }
    if command == "status" {
        return summary();
    }
    if command == "assign" {
        return [assign(args.item, args.person, args.role)];
    }
    if command == "unassign" {
        return [unassign(args.item, args.person)];
    }
    if command == "wait" {
        return [add_wait(args.item, args.on, args.gap, args.reason)];
    }
    if command == "unwait" {
        return [remove_wait(args.item, args.on)];
    }
    if command == "blocked-by" {
        return show_blocked_by(args.item);
    }
    if command == "impact" {
        return show_impact(args.item);
    }
    if command == "ready" {
        return show_ready();
    }
    if command == "unowned" {
        return show_unowned(args.item);
    }
    if command == "schedule" {
        if args.what_if is None {
            return show_schedule(None, 0);
        }
        (name, more) = args.what_if;
        return show_schedule(name, more);
    }
    raise UsageError(f"unknown command {command}");
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code = e.code;
        if code is None {
            return 0;
        }
        if isinstance(code, int) {
            return code;
        }
        return 2;
    }
    path: str = args.file;
    command: str = args.command;
    try {
        if command == "init" {
            create_plan(path, args.project, args.start, args.force);
            print(f"started plan '{args.project}' in {path}, starting {args.start}");
            return 0;
        }
        loaded = load_plan(path);
        if command == "check" {
            findings = check_report(loaded);
            for line in findings {
                print(line);
            }
            return 0 if findings == ["no problems found"] else 1;
        }
        if command in MUTATING and loaded {
            raise PlanError(
                f"{path} has problems that would be lost if it were written, so it is not changed; "
                f"`planboard check` lists them",
            );
        }
        lines = dispatch(args);
        if command in MUTATING {
            save_plan(path);
        } else {
            problems = plan_problems(loaded);
            if problems {
                print(
                    f"planboard: warning: {path} has {len(problems)} problem"
                        + ("" if len(problems) == 1 else "s")
                        + "; `planboard check` lists them",
                    file=sys.stderr,
                );
            }
        }
        for line in lines {
            print(line);
        }
        return 0;
    } except UsageError as e {
        print(f"planboard: error: {e}", file=sys.stderr);
        return 2;
    } except PlanError as e {
        print(f"planboard: error: {e}", file=sys.stderr);
        return 1;
    } except Exception as e {
        print(
            f"planboard: error: the plan could not be read as it is ({type(e).__name__}: {e}); "
            f"`planboard check` may say why",
            file=sys.stderr,
        );
        return 1;
    }
}

impl run_captured(argv: list[str]) -> tuple[int, str, str] {
    out = io.StringIO();
    err = io.StringIO();
    sys.stdout = out;
    sys.stderr = err;
    code = 0;
    try {
        code = run(argv);
    } finally {
        sys.stdout = sys.__stdout__;
        sys.stderr = sys.__stderr__;
    }
    return (code, out.getvalue(), err.getvalue());
}

impl add_link_commands(sub: any, common: argparse.ArgumentParser) {
    raw = argparse.RawDescriptionHelpFormatter;
    c = sub.add_parser(
        "assign",
        parents=[common],
        formatter_class=raw,
        help="put a person on a task as lead or helper, or make them an approval's approver",
        description="Put a person on a task, as its lead (one at most) or as a helper (any "
            "number).\n"
            "On an approval, --as approver makes the person its one approver, in place of the one "
            "before.\n"
            "A milestone has nobody assigned.",
        epilog="examples:\n"
            "  planboard assign design ann --as lead\n"
            "  planboard assign design bo --as helper\n"
            "  planboard assign signoff cy --as approver",
    );
    c.add_argument("item");
    c.add_argument("person");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        default="helper",
        help="the role (default: helper)",
    );

    c = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task, whether lead or helper.",
    );
    c.add_argument("item");
    c.add_argument("person");

    c = sub.add_parser(
        "wait",
        parents=[common],
        formatter_class=raw,
        help="say that one item waits for another",
        description="Say that ITEM waits for ON: ITEM cannot start until ON is done, and then not "
            "before GAP more working days.\n"
            "A wait that would make a loop (A waits for B, B waits for A, at any distance) is "
            "refused, and the loop named.\n"
            "Saying it again for the same two items changes the gap or the reason given.",
        epilog="examples:\n"
            "  planboard wait build design\n"
            "  planboard wait paint plaster --gap 2 --reason \"needs 2 days to cure\"",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", metavar="ON", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=count_arg,
        default=None,
        metavar="DAYS",
        help="working days between ON finishing and ITEM starting (default: 0)",
    );
    c.add_argument("--reason", default=None, help="why it waits, in words");

    c = sub.add_parser(
        "unwait",
        parents=[common],
        help="say that an item no longer waits for another",
        description="Remove the wait of ITEM for ON.",
    );
    c.add_argument("item");
    c.add_argument("on", metavar="ON");
}

impl add_chain_commands(sub: any, common: argparse.ArgumentParser) {
    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is. An item reached by several paths "
            "is listed once, at its nearest.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if an item slips",
        description="List everything that moves if ITEM slips: what waits for it, however far "
            "forward, nearest first, each with how many steps away it is. Each item is listed "
            "once.",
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
            "has no lead (an approval: no approver). It stops at the first one found.",
    );
    c.add_argument("item");
}

impl slip_arg(text: str) -> tuple[str, int] {
    m = re.fullmatch(r"(.+)\+(\d+)", text);
    if m is None {
        raise argparse.ArgumentTypeError(f"'{text}' is not ITEM+N, as in design+3");
    }
    return (m.group(1), int(m.group(2)));
}

impl add_schedule_commands(sub: any, common: argparse.ArgumentParser) {
    c = sub.add_parser(
        "schedule",
        parents=[common],
        formatter_class=argparse.RawDescriptionHelpFormatter,
        help="when each open item can start and finish, and when the project finishes",
        description="Print the earliest start and finish date of every open item, from the "
            "project's start date, the estimates, the gaps and the calendar (Monday to Friday, "
            "less the plan's holidays), and the date the project finishes.\n\n"
            "Items marked * are on the longest chain: they have no room to slip. Others show their "
            "slack, the working days they can slip without moving the finish.\n\n"
            "A done item holds nothing up. A task takes its estimate, an approval 1 working day, a "
            "milestone none.",
        epilog="examples:\n"
            "  planboard schedule\n"
            "  planboard schedule --if design+3     as if design took 3 more working days",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        type=slip_arg,
        default=None,
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the project finish "
            "moves",
    );
}
