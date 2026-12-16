impl iso_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2027-01-04");
    }
}

impl slip_arg(text: str) -> tuple[str, int] {
    (name, plus, count) = text.rpartition("+");
    if not plus or not name or not count.isdigit() or int(count) < 1 {
        raise argparse.ArgumentTypeError(
            f"'{text}' should be ITEM+N, an item and a whole number of working days, 1 or more, as "
            f"pour+3",
        );
    }
    return (name, int(count));
}

impl build_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    parser = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan in plan.json and answer questions about it: what holds an "
            "item up, what slips with it, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for one command. Exit status: 0 when it worked, 1 "
            "when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    parser.add_argument(
        "--file",
        default=None,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    commands = parser.add_subparsers(dest="command", metavar="COMMAND", required=True);

    init = commands.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date. Refuses to "
            "overwrite a plan that is there.",
    );
    init.add_argument("name", help="the project's name");
    init.add_argument(
        "--start",
        type=iso_day,
        required=True,
        metavar="DATE",
        help="the first day of work, as 2027-01-04",
    );

    add = commands.add_parser(
        "add",
        parents=[common],
        help="add a person, team, task, approval, milestone or holiday",
        description="Add something to the plan.",
    );
    things = add.add_subparsers(dest="thing", metavar="WHAT", required=True);
    person = things.add_parser(
        "person", parents=[common], help="add a person", description="Add a person."
    );
    person.add_argument("name");
    team = things.add_parser(
        "team", parents=[common], help="add a team", description="Add a team."
    );
    team.add_argument("name");
    task = things.add_parser(
        "task",
        parents=[common],
        help="add a task, with its estimate",
        description="Add a task, which takes its estimate in working days.",
    );
    task.add_argument("name");
    task.add_argument(
        "--estimate",
        type=int,
        required=True,
        metavar="DAYS",
        help="working days it takes, 1 or more",
    );
    approval = things.add_parser(
        "approval",
        parents=[common],
        help="add an approval, with its approver",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    approval.add_argument("name");
    approval.add_argument("--approver", required=True, metavar="PERSON", help="who approves it");
    milestone = things.add_parser(
        "milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone: it takes no time, has nobody on it, and is done when "
            "everything it waits for is done.",
    );
    milestone.add_argument("name");
    holiday = things.add_parser(
        "holiday",
        parents=[common],
        help="add a holiday, a day nobody works",
        description="Add a holiday: a weekday that is not a working day.",
    );
    holiday.add_argument("day", type=iso_day, metavar="DATE");

    join = commands.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    join.add_argument("person");
    join.add_argument("team");

    done = commands.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is done when everything it waits "
            "for is done, and is never marked by hand.",
    );
    done.add_argument("item");

    lister = commands.add_parser(
        "list",
        parents=[common],
        help="list items, people, teams or holidays",
        description="List one kind of thing in the plan, one a line.",
    );
    lister.add_argument("what", choices=["items", "people", "teams", "holidays"]);

    show = commands.add_parser(
        "show",
        parents=[common],
        help="show an item with everything known about it",
        description="Show an item: its kind, estimate and status, who is on it, what it waits for "
            "and what waits for it.",
    );
    show.add_argument("item");

    person_view = commands.add_parser(
        "person",
        parents=[common],
        help="show a person: their teams and open items",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    person_view.add_argument("name");

    team_view = commands.add_parser(
        "team",
        parents=[common],
        help="show a team: its members and what they lead",
        description="Show a team: its members, and how many open items each one leads.",
    );
    team_view.add_argument("name");

    assigner = commands.add_parser(
        "assign",
        parents=[common],
        help="put a person on an item as lead, helper or approver",
        description="Put a person on an item. A task has one lead at most and any number of "
            "helpers; an approval has exactly one approver (assigning one replaces the other); a "
            "milestone has nobody.",
    );
    assigner.add_argument("item");
    assigner.add_argument("person");
    assigner.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        default="lead",
        help="the person's role on it (default: lead)",
    );

    unassigner = commands.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task, whatever their role on it.",
    );
    unassigner.add_argument("item");
    unassigner.add_argument("person");

    waiter = commands.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM cannot start until OTHER is done, optionally a number of "
            "working days after, and why. Saying it again changes the gap and the reason. A wait "
            "that would make a loop is refused.",
    );
    waiter.add_argument("item");
    waiter.add_argument(
        "--for", dest="prereq", required=True, metavar="OTHER", help="the item it waits for"
    );
    waiter.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days to leave after OTHER is done (default: 0)",
    );
    waiter.add_argument(
        "--reason", default="", metavar="TEXT", help="why, as \"needs 2 days to cure\""
    );
    chain_help = [
        (
            "blocked-by",
            "what has to finish before an item can start",
            "Everything that has to finish before ITEM can start, however far back, nearest first, "
            "with how many steps away each is.",
        ),
        (
            "impact",
            "what moves if an item slips",
            "Every open item that moves if ITEM slips, however far forward, nearest first, with "
            "how many steps away each is.",
        ),
        (
            "unowned",
            "the nearest open item an item waits on that has no lead",
            "The nearest item that ITEM waits on, directly or not, that is open and has nobody "
            "leading it (no lead for a task, no approver for an approval). Milestones never need "
            "one.",
        ),
    ];
    for (chain_name, chain_short, chain_long) in chain_help {
        chain = commands.add_parser(
            chain_name, parents=[common], help=chain_short, description=chain_long
        );
        chain.add_argument("item");
    }
    commands.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file",
        description="Read the plan file, perhaps edited by hand, and report every problem: loops, "
            "approvals with no approver or with an estimate, milestones with people, names that do "
            "not exist, and values of the wrong kind. Exit status 1 when there is any.",
    );
    commands.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="The open tasks and approvals that could start today, because everything they "
            "wait for is done.",
    );
    scheduler = commands.add_parser(
        "schedule",
        parents=[common],
        help="the earliest dates of every open item, and the finish",
        description="The earliest start and finish of every open item, from the project's start "
            "date, the estimates, the gaps and the working days (Monday to Friday, less the plan's "
            "holidays), and the day the project finishes. Items marked * are on the longest chain: "
            "they have no room to slip.",
    );
    scheduler.add_argument(
        "--if",
        dest="slip",
        type=slip_arg,
        metavar="ITEM+N",
        help="as if ITEM took N more working days; says how far the finish moves",
    );
    return parser;
}

impl dispatch(args: any) -> list[str] {
    command: str = args.command;
    if command == "add" {
        thing: str = args.thing;
        if thing == "person" {
            add_person(args.name);
            return [f"added person {args.name}"];
        }
        if thing == "team" {
            add_team(args.name);
            return [f"added team {args.name}"];
        }
        if thing == "task" {
            add_task(args.name, args.estimate);
            return [f"added task {args.name} ({plural(args.estimate, 'working day')})"];
        }
        if thing == "approval" {
            add_approval(args.name, args.approver);
            return [f"added approval {args.name}, approved by {args.approver}"];
        }
        if thing == "milestone" {
            add_milestone(args.name);
            return [f"added milestone {args.name}"];
        }
        day: date = args.day;
        add_holiday(day);
        return [f"added holiday {day.isoformat()} ({day.strftime('%A')})"];
    }
    if command == "join" {
        join_team(args.person, args.team);
        return [f"{args.person} is now in {args.team}"];
    }
    if command == "done" {
        mark_done(args.item);
        return [f"{args.item} is done"];
    }
    if command == "list" {
        what: str = args.what;
        if what == "items" {
            return list_items();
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
        return show_item(args.item);
    }
    if command == "blocked-by" {
        return show_blocked_by(args.item);
    }
    if command == "impact" {
        return show_impact(args.item);
    }
    if command == "unowned" {
        return show_unowned(args.item);
    }
    if command == "schedule" {
        slip: any = args.slip;
        if slip is None {
            return show_schedule("", 0);
        }
        slip_name: str = slip[0];
        slip_days: int = slip[1];
        return show_schedule(slip_name, slip_days);
    }
    if command == "ready" {
        return show_ready();
    }
    if command == "person" {
        return show_person(args.name);
    }
    if command == "team" {
        return show_team(args.name);
    }
    if command == "assign" {
        role = Role(args.role);
        assign(args.item, args.person, role);
        return [f"{args.person} is now {role.value} on {args.item}"];
    }
    if command == "unassign" {
        was = unassign(args.item, args.person);
        return [f"{args.person} is no longer {was.value} on {args.item}"];
    }
    if command == "wait" {
        gap: int = args.gap;
        reason: str = args.reason;
        changed = wait_for(args.item, args.prereq, gap, reason);
        note = f", {plural(gap, 'working day')} after" if gap else "";
        why = f" ({reason})" if reason else "";
        verb = "now waits" if not changed else "still waits";
        return [f"{args.item} {verb} for {args.prereq}{note}{why}"];
    }
    raise PlanError(f"unknown command {command}");
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as stop {
        code: any = stop.code;
        return code if isinstance(code, int) else 2;
    }
    given: any = args.file;
    path = given if isinstance(given, str) and given else "plan.json";
    command: str = args.command;
    clear_plan();
    try {
        if command == "init" {
            if os.path.exists(path) {
                raise PlanError(f"there is a plan at {path} already; it was left as it was");
            }
            start: date = args.start;
            start_plan(args.name, start);
            save_plan(path);
            print(
                f"started plan '{args.name}' in {path}, starting {start.isoformat()} "
                f"({start.strftime('%A')})",
            );
            return 0;
        }
        problems = load_plan(path);
        loops = loop_problems();
        if command == "check" {
            for line in check_lines(path, problems + loops) {
                print(line);
            }
            return 1 if problems or loops else 0;
        }
        if problems and command in changing {
            raise PlanError(
                f"{path} has {plural(len(problems) + len(loops), 'problem')}; run `planboard "
                f"check` and fix it by hand first",
            );
        }
        if problems or loops {
            count = plural(len(problems) + len(loops), "problem");
            print(
                f"planboard: warning: {path} has {count}; `planboard check` lists them",
                file=sys.stderr,
            );
        }
        lines = dispatch(args);
        if command in changing {
            save_plan(path);
        }
        for line in lines {
            print(line);
        }
        return 0;
    } except PlanError as err {
        print(f"planboard: error: {err}", file=sys.stderr);
        return 1;
    } except Exception as err {
        print(f"planboard: error: {path} could not be used: {err}", file=sys.stderr);
        return 1;
    }
}
