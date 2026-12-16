impl make_parser -> any {
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan in a JSON file and answer questions about it: what holds "
            "an item up, what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what a command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    p.add_argument(
        "--file",
        default="plan.json",
        metavar="PATH",
        help="the plan file (default: plan.json in this folder)",
    );
    subs = p.add_subparsers(dest="command", metavar="COMMAND", title="commands", required=True);

    c = command(
        subs,
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date.",
    );
    c.add_argument("project", help="the project's name");
    c.add_argument("start", help="the first day of the project, YYYY-MM-DD");
    c.add_argument("--force", action="store_true", help="replace a plan that is there already");

    c = command(subs, "add-person", "add a person", "Add a person who can work on items.");
    c.add_argument("name");

    c = command(
        subs, "add-team", "add a team", "Add a team. Put people in it with `planboard join`."
    );
    c.add_argument("name");

    c = command(
        subs,
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");

    c = command(subs, "add-task", "add a task", "Add a task, with its estimate in working days.");
    c.add_argument("name");
    c.add_argument(
        "--estimate",
        "-e",
        type=int,
        required=True,
        metavar="DAYS",
        help="working days the task takes (1 or more)",
    );

    c = command(
        subs,
        "add-approval",
        "add an approval",
        "Add an approval. It always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name");
    c.add_argument(
        "--approver", "-a", required=True, metavar="PERSON", help="the person who approves it"
    );

    c = command(
        subs,
        "add-milestone",
        "add a milestone",
        "Add a milestone. It takes no time, has nobody assigned, and is done as soon as everything "
        "it waits for is done.",
    );
    c.add_argument("name");

    c = command(
        subs,
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone is never marked by hand.",
    );
    c.add_argument("item");
    c.add_argument("--undo", action="store_true", help="mark it open again");

    c = command(subs, "holiday", "add a holiday", "Add a holiday: a weekday nobody works.");
    c.add_argument("date", help="YYYY-MM-DD");

    command(
        subs, "holidays", "list the holidays", "Show the project's start date and its holidays."
    );
    command(
        subs,
        "items",
        "list the work items",
        "List every item: its kind, estimate, status and lead.",
    );
    command(subs, "people", "list the people", "List every person and their teams.");
    command(subs, "teams", "list the teams", "List every team and its members.");

    c = command(
        subs,
        "show",
        "show one item",
        "Show an item with everything known about it: what it waits for, what waits for it, and "
        "who is on it.",
    );
    c.add_argument("item");

    c = command(
        subs,
        "person",
        "show one person",
        "Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("name");

    c = command(
        subs,
        "team",
        "show one team",
        "Show a team: its members and how many open items each one leads (an approver leads their "
        "approval).",
    );
    c.add_argument("name");

    c = command(
        subs,
        "assign",
        "put a person on a task",
        "Put a person on a task as its lead or as a helper. A task has one lead at most and any "
        "number of helpers.",
    );
    c.add_argument("item");
    c.add_argument("person");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        default="helper",
        help="the person's role (default: helper)",
    );

    c = command(subs, "unassign", "take a person off a task", "Take a person off a task.");
    c.add_argument("item");
    c.add_argument("person");

    c = command(
        subs,
        "wait",
        "make an item wait for another",
        "Say that ITEM waits for OTHER: ITEM cannot start until OTHER is done. A wait that would "
        "make a loop is refused.",
    );
    c.add_argument("item", metavar="ITEM");
    c.add_argument("other", metavar="OTHER");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days to leave between OTHER finishing and ITEM starting (default: 0)",
    );
    c.add_argument("--reason", default="", help='why, as in "needs 2 days to cure"');

    c = command(
        subs,
        "blocked-by",
        "what has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, with how many steps away each one is.",
    );
    c.add_argument("item", metavar="ITEM");

    c = command(
        subs,
        "impact",
        "what moves if an item slips",
        "List every open item that moves if ITEM slips, however far forward, nearest first.",
    );
    c.add_argument("item", metavar="ITEM");

    command(
        subs,
        "ready",
        "the open items that could start today",
        "List the open items that could start today, because everything they wait for is done.",
    );

    c = command(
        subs,
        "unowned",
        "the nearest open item without a lead that an item waits on",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead. "
        "Milestones are passed over: nobody leads a milestone.",
    );
    c.add_argument("item", metavar="ITEM");

    c = command(
        subs,
        "schedule",
        "the earliest dates of every open item",
        "Show the earliest start and finish of every open item, from the project's start date, the "
        "estimates, the gaps and the calendar (Monday to Friday, less holidays), and the date the "
        "project finishes. Items on the longest chain, with no room to slip, are marked *.",
    );
    c.add_argument(
        "--if",
        dest="slip",
        metavar="ITEM+N",
        default=None,
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );

    command(
        subs,
        "check",
        "report every problem in a plan file",
        "Read a plan file, perhaps edited by hand, and report every problem: loops of waits, "
        "approvals with no approver or with an estimate, milestones with people, and names that do "
        "not exist. Exit status 1 when there is any.",
    );

    c = command(subs, "unwait", "remove a wait", "Say that ITEM no longer waits for OTHER.");
    c.add_argument("item", metavar="ITEM");
    c.add_argument("other", metavar="OTHER");
    return p;
}

impl command(subs: any, called: str, summary: str, details: str) -> any {
    c = subs.add_parser(called, help=summary, description=details);
    c.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in this folder)",
    );
    return c;
}

impl dispatch(s: Session, cmd: str, args: any) {
    match cmd {
        case "init":
            init_plan(s, args.project, args.start, args.force);
        case "add-person":
            add_person(s, args.name);
        case "add-team":
            add_team(s, args.name);
        case "join":
            join_team(s, args.person, args.team);
        case "add-task":
            add_item(s, args.name, "task", args.estimate, "");
        case "add-approval":
            add_item(s, args.name, "approval", 0, args.approver);
        case "add-milestone":
            add_item(s, args.name, "milestone", 0, "");
        case "done":
            mark_done(s, args.item, args.undo);
        case "holiday":
            add_holiday(s, args.date);
        case "holidays":
            list_holidays(s);
        case "items":
            list_items(s);
        case "people":
            list_people(s);
        case "teams":
            list_teams(s);
        case "show":
            show_item(s, args.item);
        case "person":
            show_person(s, args.name);
        case "team":
            show_team(s, args.name);
        case "assign":
            assign(s, args.item, args.person, args.role);
        case "unassign":
            unassign(s, args.item, args.person);
        case "wait":
            add_wait(s, args.item, args.other, args.gap, args.reason);
        case "blocked-by":
            show_blocked_by(s, args.item);
        case "impact":
            show_impact(s, args.item);
        case "ready":
            show_ready(s);
        case "unowned":
            show_unowned(s, args.item);
        case "schedule":
            show_schedule(s, args.slip);
        case "check":
            check_plan(s);
        case "unwait":
            remove_wait(s, args.item, args.other);
        case _:
            raise PlanError(f"unknown command {cmd}");
    }
}

impl execute(argv: list[str]) -> Outcome {
    p = make_parser();
    args: any = None;
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        status = 0;
        if isinstance(code, int) {
            status = code;
        } elif code is not None {
            status = 2;
        }
        return Outcome(status=status);
    }
    s = Session(path=args.file);
    status = 0;
    try {
        dispatch(s, args.command, args);
        status = s.status;
    } except UsageError as e {
        s.warn(f"usage: planboard {args.command} ... (see planboard {args.command} --help)");
        s.warn(f"planboard {args.command}: error: {e}");
        status = 2;
    } except PlanError as e {
        s.warn(f"error: {e}");
        status = 1;
    } except Exception as e {
        s.warn(f"error: planboard could not finish: {e}");
        status = 1;
    }
    return Outcome(status=status, out=s.out, err=s.err);
}
