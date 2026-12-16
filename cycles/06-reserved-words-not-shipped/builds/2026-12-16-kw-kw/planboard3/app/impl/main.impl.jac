impl make_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips if it slips, and when the whole thing can finish.",
        epilog="The plan is plan.json in the current folder, or the file given with --file. Exit "
            "status: 0 when the command worked, 1 when the plan or a name is wrong, 2 when the "
            "command line is wrong. `planboard COMMAND --help` explains a command.",
    );
    parser.add_argument(
        "--file", default="plan.json", metavar="PATH", help="the plan file (default: plan.json)"
    );
    shared = argparse.ArgumentParser(add_help=False);
    shared.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json)",
    );
    subs = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    subs.required = True;

    def sub(name: str, summary: str, detail: str) -> argparse.ArgumentParser {
        return subs.add_parser(name, help=summary, description=detail, parents=[shared]);
    }

    p = sub(
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to overwrite a plan "
        "that is there.",
    );
    p.add_argument("project", help="the project's name");
    p.add_argument("start", help="the first day of the project, as YYYY-MM-DD");

    p = sub("add-person", "add a person", "Add a person who can lead, help on or approve work.");
    p.add_argument("name");

    p = sub("add-team", "add a team", "Add a team. Put people in it with `join`.");
    p.add_argument("name");

    p = sub(
        "join",
        "put a person in teams",
        "Put a person in one or more teams. A person can be in several teams.",
    );
    p.add_argument("person");
    p.add_argument("teams", nargs="+", metavar="TEAM");

    p = sub(
        "add-task", "add a task", "Add a task, a piece of work with an estimate in working days."
    );
    p.add_argument("name");
    p.add_argument(
        "--estimate",
        "-e",
        type=int,
        required=True,
        metavar="DAYS",
        help="working days the task takes",
    );

    p = sub(
        "add-approval",
        "add an approval",
        "Add an approval. It always takes 1 working day and has exactly one approver.",
    );
    p.add_argument("name");
    p.add_argument(
        "--approver", "-a", required=True, metavar="PERSON", help="the person who approves"
    );

    p = sub(
        "add-milestone",
        "add a milestone",
        "Add a milestone. It takes no time, has nobody on it, and is done as soon as everything it "
        "waits for is done.",
    );
    p.add_argument("name");

    p = sub(
        "done",
        "mark a task or approval done",
        "Mark a task or an approval done. A milestone cannot be marked by hand.",
    );
    p.add_argument("item");

    p = sub(
        "holiday",
        "add a holiday",
        "Add a holiday: a weekday nobody works, which the schedule skips.",
    );
    p.add_argument("date", help="the day, as YYYY-MM-DD");

    sub(
        "items",
        "list the work items",
        "List every work item: its kind, length, status and who owns it.",
    );
    sub("people", "list the people", "List every person and their teams.");
    sub("teams", "list the teams", "List every team and its members.");

    p = sub("show", "show one item", "Show one item with everything known about it.");
    p.add_argument("item");

    p = sub(
        "assign",
        "put a person on a task",
        "Put a person on a task as its lead or as a helper. A task has one lead at most and any "
        "number of helpers.",
    );
    p.add_argument("item");
    p.add_argument("person");
    p.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        required=True,
        help="the person's role on the task",
    );

    p = sub(
        "wait",
        "say that one item waits for another",
        "Say that ITEM cannot start until OTHER is done, with an optional gap in working days "
        "between them and a reason. Saying it again changes the gap and reason. A wait that would "
        "make a loop is refused.",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("other", metavar="OTHER", help="the item it waits for");
    p.add_argument(
        "--gap",
        "-g",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days that must pass after OTHER finishes (default 0)",
    );
    p.add_argument("--reason", "-r", default="", help="why, as in \"needs 2 days to cure\"");

    p = sub(
        "person",
        "show one person",
        "Show a person: their teams, and their open items with their role on each.",
    );
    p.add_argument("name");

    p = sub(
        "team", "show one team", "Show a team: its members and how many open items each one leads."
    );
    p.add_argument("name");

    p = sub(
        "blocked-by",
        "what has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, each with how many steps away it is.",
    );
    p.add_argument("item");

    p = sub(
        "impact",
        "what moves if an item slips",
        "List every open item that moves if ITEM slips, however far forward, nearest first.",
    );
    p.add_argument("item");

    sub(
        "ready",
        "the open items that could start today",
        "List the open tasks and approvals that could start today, because everything they wait "
        "for is done.",
    );

    p = sub(
        "unowned",
        "the nearest open item ITEM waits on that has no lead",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead. "
        "It stops at the first one found.",
    );
    p.add_argument("item");

    p = sub(
        "schedule",
        "the earliest dates of every open item, and the finish",
        "Work out the earliest start and finish of every open item from the start date, the "
        "estimates, the gaps and the calendar (Monday to Friday, less the plan's holidays), and "
        "the day the project finishes. Items marked * are on the longest chain: they have no room "
        "to slip.",
    );
    p.add_argument(
        "--if",
        dest="what_if",
        default="",
        metavar="ITEM+N",
        help="the schedule as if ITEM took N more working days, and how far the finish moves",
    );

    sub(
        "check",
        "report every problem in a plan file",
        "Read a plan file, perhaps edited by hand, and report every problem in it, one a line: "
        "loops of waits, approvals with no approver or with an estimate, milestones with people on "
        "them, tasks with no estimate, and names that do not exist. Exit status 1 when there is a "
        "problem.",
    );

    return parser;
}

impl dispatch(command: str, args: any) -> list[str] {
    if command == "add-person" {
        return cmd_add_person(args.name);
    } elif command == "add-team" {
        return cmd_add_team(args.name);
    } elif command == "join" {
        return cmd_join(args.person, args.teams);
    } elif command == "add-task" {
        return cmd_add_task(args.name, args.estimate);
    } elif command == "add-approval" {
        return cmd_add_approval(args.name, args.approver);
    } elif command == "add-milestone" {
        return cmd_add_milestone(args.name);
    } elif command == "done" {
        return cmd_done(args.item);
    } elif command == "holiday" {
        return cmd_holiday(args.date);
    } elif command == "items" {
        return cmd_items();
    } elif command == "people" {
        return cmd_people();
    } elif command == "teams" {
        return cmd_teams();
    } elif command == "show" {
        return cmd_show(args.item);
    } elif command == "assign" {
        return cmd_assign(args.item, args.person, args.role);
    } elif command == "wait" {
        return cmd_wait(args.item, args.other, args.gap, args.reason);
    } elif command == "person" {
        return cmd_person(args.name);
    } elif command == "team" {
        return cmd_team(args.name);
    } elif command == "blocked-by" {
        return cmd_blocked_by(args.item);
    } elif command == "impact" {
        return cmd_impact(args.item);
    } elif command == "ready" {
        return cmd_ready();
    } elif command == "unowned" {
        return cmd_unowned(args.item);
    } elif command == "schedule" {
        return cmd_schedule(args.what_if);
    }
    raise UsageError(f"unknown command '{command}'");
}

impl run(argv: list[str]) -> int {
    parser = make_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as stop {
        code: int = stop.code if isinstance(stop.code, int) else 2;
        return code;
    }
    command: str = args.command;
    path: str = args.file;
    try {
        lines: list[str] = [];
        if command == "init" {
            lines = cmd_init(path, args.project, args.start);
        } elif command == "check" {
            found = plan_findings(path);
            if not found {
                print(f"{path}: no problems found");
                return 0;
            }
            for line in found {
                print(line);
            }
            count = "1 problem" if len(found) == 1 else f"{len(found)} problems";
            print(f"{path}: {count}", file=sys.stderr);
            return 1;
        } else {
            load_plan(path);
            lines = dispatch(command, args);
            if command in CHANGES {
                save_plan(path);
            }
        }
        for line in lines {
            print(line);
        }
    } except UsageError as e {
        print(f"planboard {command}: error: {e}", file=sys.stderr);
        return 2;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    } except OSError as e {
        print(f"planboard: cannot use {path}: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}
