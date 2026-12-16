glob shared: any = None;

def common -> any {
    if shared is None {
        shared = argparse.ArgumentParser(add_help=False);
        shared.add_argument(
            "--file",
            metavar="PATH",
            default=argparse.SUPPRESS,
            help="the plan file (default: plan.json in the current folder)",
        );
    }
    return shared;
}

def command(sub: any, name: str, summary: str, details: str, examples: str = "") -> any {
    epilog = "examples:\n" + examples if examples else None;
    return sub.add_parser(
        name,
        help=summary,
        description=summary + ("\n\n" + details if details else ""),
        epilog=epilog,
        parents=[common()],
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
}

def nonnegative(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"'{text}' is less than 0");
    }
    return n;
}

def positive(text: str) -> int {
    n = nonnegative(text);
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}' is less than 1");
    }
    return n;
}

def text_arg(args: any, key: str) -> str {
    v = getattr(args, key, None);
    if isinstance(v, str) {
        return v;
    }
    return "";
}

def int_arg(args: any, key: str) -> int {
    v = getattr(args, key, None);
    if isinstance(v, int) {
        return v;
    }
    return 0;
}

def flag_arg(args: any, key: str) -> bool {
    return getattr(args, key, False) == True;
}

def slip_arg(text: str) -> str {
    (name, plus, more) = text.rpartition("+");
    if not plus or not name {
        raise argparse.ArgumentTypeError(f"'{text}' is not ITEM+N, as in design+3");
    }
    if not more.isdigit() or int(more) < 1 {
        raise argparse.ArgumentTypeError(
            f"'{text}': N in ITEM+N is a whole number of working days, 1 or more"
        );
    }
    return text;
}

impl date_arg(text: str) -> str {
    try {
        return as_date(text).isoformat();
    } except ValueError as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}

impl parser -> any {
    top = argparse.ArgumentParser(
        prog="planboard",
        description="Planboard keeps a project plan in a JSON file and answers questions about "
            "it:\n"
            + "what holds an item up, what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for a command's own help.\n"
            + "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the "
                "command line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    top.add_argument(
        "--file",
        metavar="PATH",
        default="plan.json",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = top.add_subparsers(dest="cmd", metavar="COMMAND", required=True);

    c = command(
        sub,
        "init",
        "start an empty plan",
        "Writes a new plan with a project name and the date work starts. It refuses to\n"
        "replace a plan that is there unless given --force.",
        "  planboard init Launch --start 2027-01-04",
    );
    c.add_argument("name", metavar="PROJECT", help="the project's name");
    c.add_argument(
        "--start",
        required=True,
        type=date_arg,
        metavar="DATE",
        help="the first day of work, as YYYY-MM-DD",
    );
    c.add_argument("--force", action="store_true", help="replace a plan that is there");

    c = command(
        sub,
        "add",
        "add a person, team, task, approval, milestone or holiday",
        "A task takes its estimate in working days. An approval always takes 1 working\n"
        "day and has exactly one approver. A milestone takes no time, has nobody on it,\n"
        "and is done as soon as everything it waits for is done.",
        "  planboard add person ann\n"
        "  planboard add team eng\n"
        "  planboard add task design --days 3 --title \"Design the API\"\n"
        "  planboard add approval signoff --approver ann\n"
        "  planboard add milestone beta\n"
        "  planboard add holiday 2027-01-01",
    );
    what = c.add_subparsers(dest="what", metavar="WHAT", required=True);
    a = command(what, "person", "add a person", "");
    a.add_argument("name", metavar="NAME");
    a = command(what, "team", "add a team", "");
    a.add_argument("name", metavar="NAME");
    a = command(what, "task", "add a task with an estimate in working days", "");
    a.add_argument("name", metavar="NAME");
    a.add_argument(
        "--days", required=True, type=positive, metavar="N", help="the estimate, in working days"
    );
    a.add_argument("--title", default="", help="a longer description");
    a = command(what, "approval", "add an approval: 1 working day, one approver", "");
    a.add_argument("name", metavar="NAME");
    a.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");
    a.add_argument("--title", default="", help="a longer description");
    a = command(what, "milestone", "add a milestone: no time, nobody on it", "");
    a.add_argument("name", metavar="NAME");
    a.add_argument("--title", default="", help="a longer description");
    a = command(what, "holiday", "add a day off: the schedule skips it like a weekend", "");
    a.add_argument("day", metavar="DATE", type=date_arg, help="the day, as YYYY-MM-DD");

    c = command(
        sub,
        "join",
        "put a person in a team",
        "A person can be in several teams.",
        "  planboard join ann eng",
    );
    c.add_argument("person", metavar="PERSON");
    c.add_argument("team", metavar="TEAM");

    c = command(
        sub,
        "assign",
        "put a person on a task, as its lead or as a helper",
        "A task has one lead at most and any number of helpers. An approval's person\n"
        "is its approver, named when it is added; a milestone has nobody.",
        "  planboard assign design ann\n  planboard assign design bo --as helper",
    );
    c.add_argument("item", metavar="TASK");
    c.add_argument("person", metavar="PERSON");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        default="lead",
        help="the role (default: lead)",
    );

    c = command(
        sub,
        "wait",
        "say that ITEM waits for BEFORE",
        "ITEM cannot start until BEFORE is done, and then only after the gap, in\n"
        "working days. A wait that would make a loop is refused, and the loop named.",
        "  planboard wait build design\n"
        "  planboard wait paint plaster --gap 2 --reason \"needs 2 days to cure\"",
    );
    c.add_argument("item", metavar="ITEM");
    c.add_argument("before", metavar="BEFORE");
    c.add_argument(
        "--gap", type=nonnegative, default=0, metavar="N", help="working days to wait after BEFORE"
    );
    c.add_argument("--reason", default="", help="why ITEM waits");

    c = command(
        sub,
        "done",
        "mark a task or an approval as done",
        "A milestone is never marked by hand: it is done when everything it waits for is.",
        "  planboard done design",
    );
    c.add_argument("item", metavar="ITEM");

    command(sub, "items", "list the work items, one a line", "");
    command(sub, "people", "list the people and their teams, one a line", "");
    command(sub, "teams", "list the teams and their members, one a line", "");

    c = command(
        sub,
        "show",
        "show one item: what it waits for, what waits for it, who is on it",
        "",
        "  planboard show design",
    );
    c.add_argument("item", metavar="ITEM");
    c = command(
        sub,
        "person",
        "show a person: their teams, and their open items with their role on each",
        "",
        "  planboard person ann",
    );
    c.add_argument("name", metavar="PERSON");
    c = command(
        sub,
        "team",
        "show a team: its members and how many open items each one leads",
        "An approver counts as leading their approval.",
        "  planboard team eng",
    );
    c.add_argument("name", metavar="TEAM");

    c = command(
        sub,
        "blocked-by",
        "everything that has to finish before ITEM can start, nearest first",
        "Follows waits back as far as they go, and lists each item once with how many\n"
        "steps away it is: 1 step for a direct wait.",
        "  planboard blocked-by launch",
    );
    c.add_argument("item", metavar="ITEM");
    c = command(
        sub,
        "impact",
        "everything that moves if ITEM slips, however far forward",
        "Lists each open item that waits on ITEM, directly or not, once, nearest first.",
        "  planboard impact design",
    );
    c.add_argument("item", metavar="ITEM");
    command(
        sub,
        "ready",
        "the open items that could start today",
        "An item is ready when everything it waits for is done. Gaps are not counted.",
    );
    c = command(
        sub,
        "unowned",
        "the nearest open item ITEM waits on that has no lead",
        "Searches back from ITEM, nearest first, and stops at the first open task with\n"
        "no lead. An approval's approver counts as its lead; milestones are passed through.",
        "  planboard unowned launch",
    );
    c.add_argument("item", metavar="ITEM");

    c = command(
        sub,
        "schedule",
        "the earliest start and finish of every open item, and the project's finish",
        "Working days are Monday to Friday, less the plan's holidays. Items marked *\n"
        "are on the longest chain: they have no room to slip. With --if, the schedule\n"
        "is worked out as if ITEM took N more working days, and the move of the\n"
        "project's finish is given.",
        "  planboard schedule\n  planboard schedule --if design+3",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        type=slip_arg,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );

    command(
        sub,
        "check",
        "read a plan file, perhaps edited by hand, and report every problem",
        "Reports loops, approvals with no approver or with an estimate, milestones with\n"
        "people, names that do not exist, and anything else the file gets wrong, one a\n"
        "line. Exits 0 when there is none and 1 when there is any. Other commands refuse\n"
        "a plan with problems, but answer chain questions on one with a loop.",
        "  planboard check\n  planboard check --file other.json",
    );
    return top;
}

impl audit(path: str) -> list[str] {
    try {
        doc = read_doc(path);
    } except PlanError as e {
        return [str(e)];
    }
    found = problems(doc);
    build(doc);
    for names in loops() {
        found.append("loop: " + loop_text(names));
    }
    return found;
}

impl run(argv: list[str]) -> tuple[int, list[str]] {
    args = parser().parse_args(argv);
    path = text_arg(args, "file");
    cmd = text_arg(args, "cmd");
    if cmd == "init" {
        if os.path.exists(path) and not flag_arg(args, "force") {
            raise PlanError(f"there is a plan at {path} already: give --force to replace it");
        }
        plan = start_plan(text_arg(args, "name"), as_date(text_arg(args, "start")));
        save(path);
        return (0, [f"started {plan.name} in {path}, work starting {plan.start}"]);
    }
    if cmd == "check" {
        found = audit(path);
        if not found {
            return (0, [f"{path}: no problems"]);
        }
        head = f"{path}: {len(found)} problem{'' if len(found) == 1 else 's'}";
        return (1, [head] + [f"  {p}" for p in found]);
    }
    load(path);
    lines: list[str] = [];
    changed = False;
    if cmd == "add" {
        what = text_arg(args, "what");
        name = text_arg(args, "name");
        title = text_arg(args, "title");
        if what == "person" {
            add_person(name);
            lines.append(f"added person {name}");
        } elif what == "team" {
            add_team(name);
            lines.append(f"added team {name}");
        } elif what == "task" {
            t = add_task(name, int_arg(args, "days"), title);
            lines.append(f"added task {name}, {days(t.estimate)}");
        } elif what == "approval" {
            approver = person(text_arg(args, "approver"));
            add_approval(name, approver, title);
            lines.append(f"added approval {name}, approved by {approver.name}");
        } elif what == "milestone" {
            add_milestone(name, title);
            lines.append(f"added milestone {name}");
        } elif what == "holiday" {
            day = as_date(text_arg(args, "day"));
            add_holiday(day);
            lines.append(f"added holiday {day.isoformat()} ({day.strftime('%A')})");
        }
        changed = True;
    } elif cmd == "join" {
        who = person(text_arg(args, "person"));
        group = team(text_arg(args, "team"));
        join(who, group);
        lines.append(f"{who.name} is now in {group.name}");
        changed = True;
    } elif cmd == "assign" {
        it = item(text_arg(args, "item"));
        who = person(text_arg(args, "person"));
        role = text_arg(args, "role");
        assign(it, who, role);
        lines.append(
            f"{who.name} now leads {it.name}"
                if role == "lead"
                else f"{who.name} now helps on {it.name}",
        );
        changed = True;
    } elif cmd == "wait" {
        it = item(text_arg(args, "item"));
        before = item(text_arg(args, "before"));
        gap = int_arg(args, "gap");
        reason = text_arg(args, "reason");
        add_wait(it, before, gap, reason);
        line = f"{it.name} now waits for {before.name}";
        if gap {
            line += f", then {days(gap)}";
        }
        if reason {
            line += f" ({reason})";
        }
        lines.append(line);
        changed = True;
    } elif cmd == "done" {
        it = item(text_arg(args, "item"));
        mark_done(it);
        lines.append(f"{it.name} is done");
        for link in waited_by(it) {
            if isinstance(link.other, Milestone) and is_done(link.other) {
                lines.append(f"milestone {link.other.name} is reached");
            }
        }
        changed = True;
    } elif cmd == "items" {
        lines = list_items();
    } elif cmd == "people" {
        lines = list_people();
    } elif cmd == "teams" {
        lines = list_teams();
    } elif cmd == "show" {
        lines = show_item(item(text_arg(args, "item")));
    } elif cmd == "person" {
        lines = show_person(person(text_arg(args, "name")));
    } elif cmd == "team" {
        lines = show_team(team(text_arg(args, "name")));
    } elif cmd == "blocked-by" {
        lines = show_blocked(item(text_arg(args, "item")));
    } elif cmd == "impact" {
        lines = show_impact(item(text_arg(args, "item")));
    } elif cmd == "ready" {
        lines = show_ready();
    } elif cmd == "unowned" {
        lines = show_unowned(item(text_arg(args, "item")));
    } elif cmd == "schedule" {
        slip = text_arg(args, "what_if");
        if slip {
            (name, _, more) = slip.rpartition("+");
            lines = show_what_if(name, int(more));
        } else {
            lines = show_schedule();
        }
    }
    if changed {
        save(path);
    }
    return (0, lines);
}

impl main(argv: list[str]) -> int {
    try {
        (code, lines) = run(argv);
        for line in lines {
            print(line);
        }
        return code;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}
