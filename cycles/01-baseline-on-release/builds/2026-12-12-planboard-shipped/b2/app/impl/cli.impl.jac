impl day_arg(text: str) -> date {
    day = read_day(text);
    if day is None {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date written YYYY-MM-DD");
    }
    return day;
}

impl days_from(text: str, least: int) -> int {
    if text.isascii() and text.isdigit() and len(text) <= 5 and least <= int(text) <= most_days {
        return int(text);
    }
    raise argparse.ArgumentTypeError(
        f"'{text}' is not a whole number of working days, {least} to {most_days}"
    );
}

impl estimate_arg(text: str) -> int {
    return days_from(text, 1);
}

impl open_plan(args: any) -> Plan {
    path: str = args.file;
    loaded = load_plan(path);
    if loaded.problems {
        listed = "\n".join(["  " + p for p in loaded.problems]);
        raise PlanError(f"{path} has problems to mend first:\n{listed}");
    }
    return loaded.plan;
}

impl keep(plan: Plan, args: any, said: str) {
    save_plan(plan, args.file);
    print(said);
}

impl show(lines: list[str]) {
    for line in lines {
        print(line);
    }
}

impl do_init(args: any) {
    path: str = args.file;
    if os.path.lexists(path) {
        raise PlanError(f"{path} is already there");
    }
    plan = new_plan(args.name, args.start);
    keep(plan, args, f'Started the plan "{plan.name}" in {path}, from {plan.start}');
}

impl do_add_person(args: any) {
    plan = open_plan(args);
    person = add_person(plan, args.name);
    keep(plan, args, f'Added the person "{person.name}"');
}

impl do_add_team(args: any) {
    plan = open_plan(args);
    team = add_team(plan, args.name);
    keep(plan, args, f'Added the team "{team.name}"');
}

impl do_join(args: any) {
    plan = open_plan(args);
    person = plan.person(args.person);
    team = plan.team(args.team);
    join_team(person, team);
    keep(plan, args, f'"{person.name}" is now in team "{team.name}"');
}

impl do_add_task(args: any) {
    plan = open_plan(args);
    task = add_task(plan, args.name, args.estimate);
    keep(plan, args, f'Added the task "{task.name}"');
}

impl do_add_approval(args: any) {
    plan = open_plan(args);
    approver = plan.person(args.approver);
    approval = add_approval(plan, args.name, approver);
    keep(plan, args, f'Added the approval "{approval.name}", for "{approver.name}" to give');
}

impl do_add_milestone(args: any) {
    plan = open_plan(args);
    milestone = add_milestone(plan, args.name);
    keep(plan, args, f'Added the milestone "{milestone.name}"');
}

impl do_add_holiday(args: any) {
    plan = open_plan(args);
    day: date = args.date;
    add_holiday(plan, day);
    keep(plan, args, f"{day} is now a holiday");
}

impl do_done(args: any) {
    plan = open_plan(args);
    item = plan.item(args.item);
    before = settle(plan);
    mark_done(item);
    reached = [m.name for m in settle(plan) if m not in before];
    keep(plan, args, "\n".join([f'"{name}" is done' for name in [item.name] + reached]));
}

impl do_items(args: any) {
    show(list_items(open_plan(args)));
}

impl do_people(args: any) {
    show(list_people(open_plan(args)));
}

impl do_teams(args: any) {
    show(list_teams(open_plan(args)));
}

impl do_holidays(args: any) {
    show(list_holidays(open_plan(args)));
}

impl do_show(args: any) {
    plan = open_plan(args);
    show(show_item(plan.item(args.item)));
}

impl build_parser -> argparse.ArgumentParser {
    parser = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan, and ask what holds it up and when it can finish.",
        epilog="`planboard COMMAND --help` explains a command. Exit status: 0 when it worked, 1 "
            "when the plan or a name is wrong, 2 when the command line is wrong.",
        allow_abbrev=False,
    );
    parser.add_argument(
        "--file", default="plan.json", metavar="PATH", help="the plan's file (default: plan.json)"
    );
    commands = parser.add_subparsers(dest="command", metavar="COMMAND", required=True);

    def command(name: str, does: str, run: Callable[[any], None]) -> argparse.ArgumentParser {
        made = commands.add_parser(name, help=does, description=does, allow_abbrev=False);
        made.add_argument(
            "--file",
            default=argparse.SUPPRESS,
            metavar="PATH",
            help="the plan's file (default: plan.json)",
        );
        made.set_defaults(run=run);
        return made;
    }

    c = command("init", "Start an empty plan.", do_init);
    c.add_argument("name", metavar="NAME", help="the project's name");
    c.add_argument(
        "--start",
        type=day_arg,
        required=True,
        metavar="DATE",
        help="the project's start date, YYYY-MM-DD",
    );

    c = command("add-person", "Add a person.", do_add_person);
    c.add_argument("name", metavar="NAME");

    c = command("add-team", "Add a team.", do_add_team);
    c.add_argument("name", metavar="NAME");

    c = command("join", "Put a person in a team. A person can be in several.", do_join);
    c.add_argument("person", metavar="PERSON");
    c.add_argument("team", metavar="TEAM");

    c = command("add-task", "Add a task, with its estimate.", do_add_task);
    c.add_argument("name", metavar="NAME");
    c.add_argument(
        "--estimate",
        type=estimate_arg,
        required=True,
        metavar="DAYS",
        help="how many working days it takes",
    );

    c = command("add-approval", "Add an approval. It takes 1 working day.", do_add_approval);
    c.add_argument("name", metavar="NAME");
    c.add_argument("--approver", required=True, metavar="PERSON", help="who gives it");

    c = command(
        "add-milestone",
        "Add a milestone. It takes no time, and is done when everything it waits for is done.",
        do_add_milestone,
    );
    c.add_argument("name", metavar="NAME");

    c = command("add-holiday", "Add a day on which nobody works.", do_add_holiday);
    c.add_argument("date", type=day_arg, metavar="DATE", help="the day, YYYY-MM-DD");

    c = command("done", "Mark a task or an approval as done.", do_done);
    c.add_argument("item", metavar="ITEM");

    c = command(
        "assign",
        "Assign a person to a task, as its lead or as a helper. A task has one lead at most. "
        "Assigning a person again changes their role.",
        do_assign,
    );
    c.add_argument("task", metavar="TASK");
    c.add_argument("person", metavar="PERSON");
    c.add_argument(
        "--as", dest="role", choices=["lead", "helper"], required=True, help="the person's role"
    );

    c = command("wait", "Say that ITEM waits for OTHER.", do_wait);
    c.add_argument("item", metavar="ITEM", help="the item that waits");
    c.add_argument("needed", metavar="OTHER", help="the item that has to finish first");
    c.add_argument(
        "--gap",
        type=gap_arg,
        default=0,
        metavar="DAYS",
        help="working days to leave between them (default: 0)",
    );
    c.add_argument("--reason", default="", metavar="TEXT", help="why it waits");

    command("items", "List the items.", do_items);
    command("people", "List the people, and the teams they are in.", do_people);
    command("teams", "List the teams, and who is in them.", do_teams);
    command("holidays", "List the holidays.", do_holidays);

    c = command("show", "Show everything known about an item.", do_show);
    c.add_argument("item", metavar="ITEM");

    c = command(
        "person",
        "Show a person: their teams, and their open items with their role on each.",
        do_person,
    );
    c.add_argument("person", metavar="PERSON");

    c = command(
        "team", "Show a team: its members, and how many open items each one leads.", do_team
    );
    c.add_argument("team", metavar="TEAM");

    c = command(
        "blocked-by",
        "List every open item that has to finish before ITEM can start, nearest first, with how "
        "many steps away it is.",
        do_blocked_by,
    );
    c.add_argument("item", metavar="ITEM");

    c = command(
        "impact",
        "List every open item that moves if ITEM slips, nearest first, with how many steps away it "
        "is.",
        do_impact,
    );
    c.add_argument("item", metavar="ITEM");

    command(
        "ready",
        "List the open items that could start today: everything they wait for is done.",
        do_ready,
    );

    c = command(
        "unowned",
        "Show the nearest open task that ITEM waits on, directly or not, that has no lead. An "
        "approval has its approver, and a milestone has nobody, so neither counts.",
        do_unowned,
    );
    c.add_argument("item", metavar="ITEM");

    c = command(
        "schedule",
        "Show the earliest start and finish of every open item, and the date the project finishes. "
        "Working days are Monday to Friday, minus the holidays. Done items keep their planned "
        "place.",
        do_schedule,
    );
    c.add_argument(
        "--if",
        dest="slip",
        type=slip_arg,
        metavar="ITEM+N",
        help="show it as if ITEM took N more working days, and how far the finish moves",
    );

    command(
        "check",
        "Report every problem in a plan file that was edited by hand, one a line. The exit status "
        "is 1 when there are any.",
        do_check,
    );
    return parser;
}

impl run(argv: list[str]) -> int {
    try {
        args = build_parser().parse_args(argv);
        args.run(args);
        return 0;
    } except SystemExit as e {
        return e.code if isinstance(e.code, int) else 0;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
}

impl gap_arg(text: str) -> int {
    return days_from(text, 0);
}

impl do_assign(args: any) {
    plan = open_plan(args);
    task = plan.item(args.task);
    person = plan.person(args.person);
    role: str = args.role;
    assign(task, person, role);
    keep(plan, args, f'"{person.name}" is now {role} of "{task.name}"');
}

impl do_wait(args: any) {
    plan = open_plan(args);
    item = plan.item(args.item);
    needed = plan.item(args.needed);
    reason: str = args.reason;
    add_wait(item, needed, args.gap, " ".join(reason.split()));
    keep(plan, args, f'"{item.name}" now waits for "{needed.name}"');
}

impl do_person(args: any) {
    plan = open_plan(args);
    show(show_person(plan.person(args.person)));
}

impl do_team(args: any) {
    plan = open_plan(args);
    show(show_team(plan.team(args.team)));
}

impl do_blocked_by(args: any) {
    plan = open_plan(args);
    show(show_blocked_by(plan.item(args.item)));
}

impl do_impact(args: any) {
    plan = open_plan(args);
    show(show_impact(plan.item(args.item)));
}

impl do_ready(args: any) {
    show(show_ready(open_plan(args)));
}

impl do_unowned(args: any) {
    plan = open_plan(args);
    show(show_unowned(plan.item(args.item)));
}

impl slip_arg(text: str) -> Slip {
    (item, plus, days) = text.rpartition("+");
    if not plus or not item.strip() {
        raise argparse.ArgumentTypeError(f"'{text}' is not written ITEM+N, as in 'Pour slab+3'");
    }
    return Slip(item=item.strip(), days=days_from(days, 0));
}

impl do_schedule(args: any) {
    plan = open_plan(args);
    slip: Slip | None = args.slip;
    if slip is None {
        show(show_schedule(plan));
    } else {
        show(show_what_if(plan, plan.item(slip.item), slip.days));
    }
}

impl do_check(args: any) {
    path: str = args.file;
    loaded = load_plan(path);
    if loaded.problems {
        show(loaded.problems);
        sys.exit(1);
    }
    print(f"{path} has no problems");
}
