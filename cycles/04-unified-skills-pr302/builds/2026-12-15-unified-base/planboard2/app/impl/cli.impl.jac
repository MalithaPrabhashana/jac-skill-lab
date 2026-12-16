impl a_name(text: str) -> str {
    if not text.strip() {
        raise argparse.ArgumentTypeError("a name cannot be empty");
    }
    return text.strip();
}

impl working_days(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError("it must be at least 1 working day");
    }
    return n;
}

impl gap_days(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError("a gap cannot be negative");
    }
    return n;
}

impl slip_parts(text: str) -> tuple[str, int] {
    (called, plus, count) = text.rpartition("+");
    if not plus or not called.strip() {
        raise argparse.ArgumentTypeError(f"'{text}' is not ITEM+N, like paint+3");
    }
    try {
        n = int(count);
    } except ValueError {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not ITEM+N: '{count}' is not a whole number"
        );
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}': N must be at least 1 working day");
    }
    return (called.strip(), n);
}

impl a_slip(text: str) -> str {
    slip_parts(text);
    return text;
}

impl a_date(text: str) -> str {
    try {
        date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2027-01-04");
    }
    if len(text) != 10 {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2027-01-04");
    }
    return text;
}

impl command(sub: any, called: str, summary: str, detail: str = "") -> argparse.ArgumentParser {
    p: argparse.ArgumentParser = sub.add_parser(
        called,
        help=summary,
        description=detail or summary,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    p.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    return p;
}

impl build_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips if it slips, and when the project can finish.",
        epilog="`planboard COMMAND --help` explains one command. Exit status: 0 when it worked, 1 "
            "when the plan or a name is wrong, 2 when the command line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    parser.add_argument(
        "--file",
        default="plan.json",
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    p = command(
        sub,
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to replace a plan that "
        "is there.",
    );
    p.add_argument("project", type=a_name, help="the project's name");
    p.add_argument(
        "--start",
        type=a_date,
        required=True,
        metavar="DATE",
        help="the first day of work, YYYY-MM-DD",
    );
    p = command(sub, "add-person", "add a person");
    p.add_argument("name", type=a_name);
    p = command(sub, "add-team", "add a team");
    p.add_argument("name", type=a_name);
    p = command(
        sub,
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    p.add_argument("person", type=a_name);
    p.add_argument("team", type=a_name);
    p = command(sub, "add-task", "add a task, which has an estimate in working days");
    p.add_argument("name", type=a_name);
    p.add_argument(
        "--estimate", type=working_days, required=True, metavar="DAYS", help="working days it takes"
    );
    p = command(
        sub,
        "add-approval",
        "add an approval, which takes 1 working day and has one approver",
        "Add an approval. It always takes 1 working day and has exactly one approver.",
    );
    p.add_argument("name", type=a_name);
    p.add_argument(
        "--approver", type=a_name, required=True, metavar="PERSON", help="who approves it"
    );
    p = command(
        sub,
        "add-milestone",
        "add a milestone, which takes no time",
        "Add a milestone. It takes no time, has nobody on it, and is done as soon as everything it "
        "waits for is done.",
    );
    p.add_argument("name", type=a_name);
    p = command(
        sub,
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone cannot be marked: it is done when everything "
        "it waits for is.",
    );
    p.add_argument("item", type=a_name);
    command(sub, "items", "list the work items");
    command(sub, "people", "list the people and their teams");
    command(sub, "teams", "list the teams");
    p = command(
        sub,
        "assign",
        "put a person on an item as lead, helper or approver",
        "Put a person on an item. A task has one lead at most and any number of helpers; an "
        "approval has exactly one approver, and naming a new one replaces the old. A milestone has "
        "nobody.",
    );
    p.add_argument("item", type=a_name);
    p.add_argument("person", type=a_name);
    p.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper", "approver"],
        required=True,
        help="the person's role on the item",
    );
    p = command(
        sub,
        "wait",
        "say that one item waits for another",
        "Say that ITEM cannot start until ON is finished, optionally with a gap of working days in "
        "between and a reason.\n\n"
        "example:\n"
        "  planboard wait paint plaster --gap 2 --reason \"needs 2 days to cure\"",
    );
    p.add_argument("item", type=a_name, help="the item that waits");
    p.add_argument("on", type=a_name, help="the item it waits for");
    p.add_argument(
        "--gap",
        type=gap_days,
        default=0,
        metavar="DAYS",
        help="working days between ON finishing and ITEM starting (default 0)",
    );
    p.add_argument("--reason", default="", help="why it waits");
    p = command(sub, "show", "show one item with everything known about it");
    p.add_argument("item", type=a_name);
    p = command(sub, "person", "show a person: their teams, and their open items with their role");
    p.add_argument("name", type=a_name);
    p = command(sub, "team", "show a team: its members and how many open items each one leads");
    p.add_argument("name", type=a_name);
    p = command(
        sub,
        "blocked-by",
        "everything that has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, each with how many steps away it is.",
    );
    p.add_argument("item", type=a_name);
    p = command(
        sub,
        "impact",
        "everything that moves if an item slips",
        "List everything that moves if ITEM slips, however far forward, nearest first.",
    );
    p.add_argument("item", type=a_name);
    command(
        sub,
        "ready",
        "the open items that could start today",
        "List the open items that could start today, because everything they wait for is done.",
    );
    p = command(
        sub,
        "unowned",
        "the nearest open item an item waits on that has no lead",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead "
        "(an approval with no approver counts). Milestones are never unowned: nobody can be on "
        "them.",
    );
    p.add_argument("item", type=a_name);
    command(
        sub,
        "check",
        "report every problem in a plan file, such as one edited by hand",
        "Read the plan file and report every problem: loops of waiting, approvals with no approver "
        "or with an estimate, milestones with people on them, and names that do not exist. Exits 1 "
        "when there is any problem.",
    );
    p = command(
        sub,
        "holiday",
        "add a holiday, a weekday nobody works",
        "Add a holiday. Working days are Monday to Friday, less the plan's holidays.",
    );
    p.add_argument("date", type=a_date, help="the day, YYYY-MM-DD");
    p.add_argument("--name", default="", help="what the holiday is");
    command(sub, "holidays", "list the holidays");
    p = command(
        sub,
        "schedule",
        "the earliest dates of every open item, and when the project finishes",
        "Show the earliest start and finish of every open item, from the project's start date, the "
        "estimates, the gaps and the working days, and the date the project finishes. Items marked "
        "* are on the longest chain: they have no room to slip (slack is in working days). Done "
        "items count as finished before the project starts.\n\n"
        "example:\n"
        "  planboard schedule --if paint+3",
    );
    p.add_argument(
        "--if",
        dest="slip",
        type=a_slip,
        default=None,
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );
    return parser;
}

impl answer(cmd: str, args: any, plan: Plan) -> str {
    match cmd {
        case "add-person":
            return add_person(plan, args.name);
        case "add-team":
            return add_team(plan, args.name);
        case "join":
            return join_team(plan, args.person, args.team);
        case "add-task":
            return add_task(plan, args.name, args.estimate);
        case "add-approval":
            return add_approval(plan, args.name, args.approver);
        case "add-milestone":
            return add_milestone(plan, args.name);
        case "done":
            return mark_done(plan, args.item);
        case "items":
            return list_items(plan);
        case "people":
            return list_people(plan);
        case "teams":
            return list_teams(plan);
        case "show":
            return show_item(plan, args.item);
        case "assign":
            return assign(plan, args.item, args.person, args.role);
        case "wait":
            return wait_for(plan, args.item, args.on, args.gap, args.reason);
        case "person":
            return show_person(plan, args.name);
        case "team":
            return show_team(plan, args.name);
        case "blocked-by":
            return blocked_by(plan, args.item);
        case "impact":
            return impact(plan, args.item);
        case "ready":
            return ready(plan);
        case "unowned":
            return unowned(plan, args.item);
        case "holiday":
            return add_holiday(plan, args.date, args.name);
        case "holidays":
            return list_holidays(plan);
        case "schedule":
            slip: any = args.slip;
            if isinstance(slip, str) {
                (called, extra) = slip_parts(slip);
                return schedule(plan, called, extra);
            }
            return schedule(plan);
    }
    raise PlanError(f"unknown command {cmd}");
}

impl start_plan(path: str, project: str, start: str) -> str {
    if os.path.exists(path) {
        raise PlanError(f"{path} is there already; planboard will not replace a plan");
    }
    plan = new_plan(project, start);
    write_plan(plan, path);
    return f"started plan {project} in {path}, beginning {start}";
}

impl run(argv: list[str]) -> Outcome {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        return Outcome(status=code if isinstance(code, int) else 0);
    }
    cmd: str = args.command;
    path: str = args.file;
    try {
        if cmd == "init" {
            return Outcome(status=0, out=start_plan(path, args.project, args.start));
        }
        loaded = read_plan(path);
        problems = problems_of(loaded);
        if cmd == "check" {
            return Outcome(status=1 if problems else 0, out=check(path, problems));
        }
        count = len(problems);
        if count and cmd in CHANGES {
            raise PlanError(
                f"{path} has {plural(count, 'problem')}; fix the file first (`planboard check` "
                f"lists them)",
            );
        }
        text = answer(cmd, args, loaded.plan);
        if cmd in CHANGES {
            write_plan(loaded.plan, path);
        }
        warning = "";
        if count {
            warning = f"planboard: warning: {path} has {plural(count, 'problem')}; `planboard "
                f"check` lists them";
        }
        return Outcome(status=0, out=text, err=warning);
    } except PlanError as e {
        return Outcome(status=1, err=f"planboard: {e}");
    } except OSError as e {
        return Outcome(status=1, err=f"planboard: {e}");
    } except Exception as e {
        return Outcome(status=1, err=f"planboard: could not {cmd}: {e}");
    }
}
