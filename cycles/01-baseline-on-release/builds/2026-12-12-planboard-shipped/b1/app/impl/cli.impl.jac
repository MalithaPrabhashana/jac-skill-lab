impl one_name(text: str) -> str {
    called = text.strip();
    if called == "" or not called.isprintable() {
        raise argparse.ArgumentTypeError("a name is some text on one line");
    }
    return called;
}

impl one_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date, as 2026-01-31");
    }
}

impl whole(text: str, least: int) -> int {
    if text.isascii() and text.isdigit() and len(text) < 10 and int(text) >= least {
        return int(text);
    }
    raise argparse.ArgumentTypeError(
        f"'{text}' is not a whole number of working days, {least} or more"
    );
}

impl one_or_more(text: str) -> int {
    return whole(text, 1);
}

impl show(lines: list[str]) {
    for line in lines {
        print(line);
    }
}

impl run_init(args: any) {
    if os.path.lexists(args.file) {
        raise PlanError(f"{args.file} is there already");
    }
    plan = Plan(project=args.project, start=args.start);
    save_plan(plan, args.file);
    print(f"Started '{plan.project}' in {args.file}, from {plan.start}.");
}

impl run_add_person(args: any) {
    plan = load_plan(args.file);
    person = plan.add_person(args.person);
    for called in args.team {
        join_team(person, plan.team(called));
    }
    save_plan(plan, args.file);
    print(f"Added person '{person.name}'.");
}

impl run_add_team(args: any) {
    plan = load_plan(args.file);
    team = plan.add_team(args.team);
    save_plan(plan, args.file);
    print(f"Added team '{team.name}'.");
}

impl run_join(args: any) {
    plan = load_plan(args.file);
    join_team(plan.person(args.person), plan.team(args.team));
    save_plan(plan, args.file);
    print(f"'{args.person}' is now in team '{args.team}'.");
}

impl run_add_task(args: any) {
    plan = load_plan(args.file);
    lead = plan.person(args.lead) if args.lead is not None else None;
    plan.add_task(args.item, args.estimate, lead);
    save_plan(plan, args.file);
    print(f"Added task '{args.item}', {days(args.estimate)}.");
}

impl run_add_approval(args: any) {
    plan = load_plan(args.file);
    plan.add_approval(args.item, plan.person(args.approver));
    save_plan(plan, args.file);
    print(f"Added approval '{args.item}', by '{args.approver}'.");
}

impl run_add_milestone(args: any) {
    plan = load_plan(args.file);
    plan.add_milestone(args.item);
    save_plan(plan, args.file);
    print(f"Added milestone '{args.item}'.");
}

impl run_add_holiday(args: any) {
    plan = load_plan(args.file);
    for day in args.date {
        plan.holidays.add(day);
        print(f"{day} is a holiday.");
    }
    save_plan(plan, args.file);
}

impl run_done(args: any) {
    plan = load_plan(args.file);
    item = plan.item(args.item);
    was_open = [m for m in plan.items()[?:Milestone] if not m.done];
    item.mark_done();
    plan.settle();
    save_plan(plan, args.file);
    print(f"'{item.name}' is done.");
    for milestone in was_open {
        if milestone.done {
            print(f"Milestone '{milestone.name}' is reached.");
        }
    }
    for other in item.holdups() {
        print(f"Note: '{item.name}' waits for '{other.name}', which is still open.");
    }
}

impl run_assign(args: any) {
    plan = load_plan(args.file);
    item = plan.item(args.item);
    person = plan.person(args.person);
    if not isinstance(item, Task) {
        raise PlanError(
            f"'{item.name}' is a{'n' if isinstance(item, Approval) else ''} {item.kind()}: only a "
            f"task takes a lead and helpers",
        );
    }
    role = Role.LEAD if args.lead else Role.HELPER;
    item.assign(person, role);
    save_plan(plan, args.file);
    print(f"'{person.name}' is now on '{item.name}', as {role.value}.");
}

impl run_wait(args: any) {
    plan = load_plan(args.file);
    add_wait(plan.item(args.item), plan.item(args.other), args.gap, args.reason);
    save_plan(plan, args.file);
    print(f"'{args.item}' now waits for '{args.other}'.");
}

impl run_person(args: any) {
    show(person_report(load_plan(args.file).person(args.person)));
}

impl run_team(args: any) {
    show(team_report(load_plan(args.file).team(args.team)));
}

impl any_number(text: str) -> int {
    return whole(text, 0);
}

impl one_line(text: str) -> str {
    if text.strip() and not text.strip().isprintable() {
        raise argparse.ArgumentTypeError("a reason is text on one line");
    }
    return text.strip();
}

impl CommandLine.people_commands {
    assign = self.command(
        "assign", "Put a person on a task, as its lead or as a helper.", run_assign
    );
    assign.add_argument("item", type=one_name, metavar="TASK", help="the task");
    assign.add_argument("person", type=one_name, metavar="PERSON", help="who works on it");
    role = assign.add_mutually_exclusive_group(required=True);
    role.add_argument("--lead", action="store_true", help="as the lead (a task has one at most)");
    role.add_argument("--helper", action="store_true", help="as a helper (a task has any number)");
    waits = self.command("wait", "Say that one item waits for another.", run_wait);
    waits.add_argument("item", type=one_name, metavar="ITEM", help="the item that waits");
    waits.add_argument("other", type=one_name, metavar="FOR", help="the item it waits for");
    waits.add_argument(
        "--gap",
        type=any_number,
        default=0,
        metavar="DAYS",
        help="working days to leave between the two",
    );
    waits.add_argument("--reason", type=one_line, default="", metavar="TEXT", help="why it waits");
    person = self.command(
        "person", "Show a person: teams, and open items with their role on each.", run_person
    );
    person.add_argument("person", type=one_name, metavar="PERSON", help="the person");
    team = self.command(
        "team", "Show a team: members, and how many open items each leads.", run_team
    );
    team.add_argument("team", type=one_name, metavar="TEAM", help="the team");
}

impl run_items(args: any) {
    show(items_report(load_plan(args.file)));
}

impl run_people(args: any) {
    show(people_report(load_plan(args.file)));
}

impl run_teams(args: any) {
    show(teams_report(load_plan(args.file)));
}

impl run_show(args: any) {
    show(item_report(load_plan(args.file).item(args.item)));
}

impl CommandLine.postinit {
    self.parser = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan, and answer questions about it.",
        epilog="`planboard COMMAND --help` explains a command. Put a name that has spaces in "
            "quotes.",
    );
    self.parser.add_argument(
        "--file",
        default="plan.json",
        metavar="PLAN",
        help="the plan file (plan.json in this folder)",
    );
    self.commands = self.parser.add_subparsers(title="commands", metavar="COMMAND", required=True);
    self.plan_commands();
    self.people_commands();
    self.chain_commands();
    self.schedule_commands();
}

impl CommandLine.command(
    called: str, does: str, run: Callable[[any], None]
) -> argparse.ArgumentParser {
    sub: argparse.ArgumentParser = self.commands.add_parser(called, help=does, description=does);
    sub.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PLAN",
        help="the plan file (plan.json in this folder)",
    );
    sub.set_defaults(run=run);
    return sub;
}

impl CommandLine.plan_commands {
    init = self.command("init", "Start an empty plan.", run_init);
    init.add_argument("project", type=one_name, metavar="PROJECT", help="the project's name");
    init.add_argument(
        "--start",
        type=one_date,
        required=True,
        metavar="DATE",
        help="the project's start date, as 2026-01-31",
    );
    person = self.command("add-person", "Add a person.", run_add_person);
    person.add_argument("person", type=one_name, metavar="PERSON", help="the person's name");
    person.add_argument(
        "--team",
        type=one_name,
        action="append",
        default=[],
        metavar="TEAM",
        help="a team to put them in (repeatable)",
    );
    team = self.command("add-team", "Add a team.", run_add_team);
    team.add_argument("team", type=one_name, metavar="TEAM", help="the team's name");
    join = self.command("join", "Put a person in a team.", run_join);
    join.add_argument("person", type=one_name, metavar="PERSON", help="who joins");
    join.add_argument("team", type=one_name, metavar="TEAM", help="the team they join");
    task = self.command("add-task", "Add a task: work with an estimate.", run_add_task);
    task.add_argument("item", type=one_name, metavar="TASK", help="the task's name");
    task.add_argument(
        "--estimate",
        type=one_or_more,
        required=True,
        metavar="DAYS",
        help="how many working days it takes",
    );
    task.add_argument("--lead", type=one_name, metavar="PERSON", help="who leads it");
    approval = self.command(
        "add-approval", "Add an approval: one working day, one approver.", run_add_approval
    );
    approval.add_argument("item", type=one_name, metavar="APPROVAL", help="the approval's name");
    approval.add_argument(
        "--approver", type=one_name, required=True, metavar="PERSON", help="who approves"
    );
    milestone = self.command(
        "add-milestone",
        "Add a milestone: done when everything it waits for is done.",
        run_add_milestone,
    );
    milestone.add_argument("item", type=one_name, metavar="MILESTONE", help="the milestone's name");
    holiday = self.command("add-holiday", "Add days nobody works.", run_add_holiday);
    holiday.add_argument(
        "date", type=one_date, nargs="+", metavar="DATE", help="a holiday, as 2026-12-25"
    );
    done = self.command("done", "Mark a task or an approval as done.", run_done);
    done.add_argument("item", type=one_name, metavar="ITEM", help="the task or approval");
    self.command("items", "List the items.", run_items);
    self.command("people", "List the people, each with their teams.", run_people);
    self.command("teams", "List the teams, each with its members.", run_teams);
    item = self.command("show", "Show everything known about an item.", run_show);
    item.add_argument("item", type=one_name, metavar="ITEM", help="the item");
}

impl run(argv: list[str]) -> int {
    try {
        args: any = CommandLine().parser.parse_args(argv);
        args.run(args);
    } except SystemExit as e {
        return e.code;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}

impl run_blocked_by(args: any) {
    show(blockers_report(load_plan(args.file).item(args.item)));
}

impl run_impact(args: any) {
    show(impact_report(load_plan(args.file).item(args.item)));
}

impl run_ready(args: any) {
    show(ready_report(load_plan(args.file)));
}

impl run_unowned(args: any) {
    show(unowned_report(load_plan(args.file).item(args.item)));
}

impl CommandLine.chain_commands {
    before = self.command(
        "blocked-by",
        "List every open item that has to finish before an item can start, nearest first.",
        run_blocked_by,
    );
    before.add_argument("item", type=one_name, metavar="ITEM", help="the item that is held up");
    after = self.command(
        "impact", "List every open item that moves if an item slips, nearest first.", run_impact
    );
    after.add_argument("item", type=one_name, metavar="ITEM", help="the item that slips");
    self.command("ready", "List the open items that could start today.", run_ready);
    nobody = self.command(
        "unowned",
        "Find the nearest open task with no lead that an item waits on, directly or not.",
        run_unowned,
    );
    nobody.add_argument("item", type=one_name, metavar="ITEM", help="the item that waits");
}

impl one_delay(text: str) -> Delay {
    (called, plus, extra) = text.rpartition("+");
    if plus == "" {
        raise argparse.ArgumentTypeError(f"'{text}' is not ITEM+N, as \"Pour slab+3\"");
    }
    return Delay(item=one_name(called), extra=whole(extra.strip(), 1));
}

impl run_schedule(args: any) {
    plan = load_plan(args.file);
    delay: Delay | None = args.delay;
    if delay is None {
        show(schedule_report(plan, None, 0));
    } else {
        show(schedule_report(plan, plan.item(delay.item), delay.extra));
    }
}

impl run_check(args: any) {
    problems = problems_in(args.file);
    if not problems {
        print(f"{args.file} has no problems.");
        return;
    }
    show(problems);
    raise SystemExit(1);
}

impl CommandLine.schedule_commands {
    self.command(
        "check",
        "Read a plan file that was edited by hand, and report every problem in it.",
        run_check,
    );
    dates = self.command(
        "schedule",
        "Show the earliest start and finish of every open item, and when the project finishes.",
        run_schedule,
    );
    dates.add_argument(
        "--if",
        dest="delay",
        type=one_delay,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );
}
