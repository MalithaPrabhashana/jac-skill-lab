impl day_arg(text: str) -> date {
    try {
        return parse_day(text);
    } except ValueError as e {
        raise argparse.ArgumentTypeError(str(e));
    }
}

impl whole_arg(text: str) -> int {
    try {
        if text.isascii() and text.isdigit() {
            return int(text);
        }
    } except (ValueError, OverflowError) {}
    raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
}

impl positive_arg(text: str) -> int {
    n = whole_arg(text);
    if n < 1 {
        raise argparse.ArgumentTypeError("it is at least 1 working day");
    }
    return n;
}

impl do_init(path: str, args: argparse.Namespace) -> Answer {
    plan = new_plan(args.project, args.start);
    create(plan, path);
    return Answer([f"Started '{plan.project}' in {path}, beginning {plan.start}."]);
}

impl do_add_person(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    person = add_person(plan, args.person);
    save(plan, path);
    return Answer([f"Added person '{person.name}'."]);
}

impl do_add_team(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    team = add_team(plan, args.team);
    save(plan, path);
    return Answer([f"Added team '{team.name}'."]);
}

impl do_join(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    join(plan.person(args.person), plan.team(args.team));
    save(plan, path);
    return Answer([f"'{args.person}' is now in team '{args.team}'."]);
}

impl do_add_task(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    task = add_task(plan, args.item, args.estimate);
    save(plan, path);
    return Answer([f"Added task '{task.name}', estimated at {days_text(task.estimate)}."]);
}

impl do_add_approval(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    approval = add_approval(plan, args.item, plan.person(args.approver));
    save(plan, path);
    return Answer([f"Added approval '{approval.name}', for '{args.approver}' to give."]);
}

impl do_add_milestone(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    milestone = add_milestone(plan, args.item);
    save(plan, path);
    return Answer([f"Added milestone '{milestone.name}'."]);
}

impl do_add_holiday(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    add_holiday(plan, args.day);
    save(plan, path);
    return Answer([f"{args.day} is now a holiday."]);
}

impl do_done(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    finish(plan.item(args.item));
    save(plan, path);
    return Answer([f"'{args.item}' is done."]);
}

impl do_items(path: str, args: argparse.Namespace) -> Answer {
    return Answer(items_lines(load(path)));
}

impl do_people(path: str, args: argparse.Namespace) -> Answer {
    return Answer(people_lines(load(path)));
}

impl do_teams(path: str, args: argparse.Namespace) -> Answer {
    return Answer(teams_lines(load(path)));
}

impl do_show(path: str, args: argparse.Namespace) -> Answer {
    return Answer(item_lines(load(path).item(args.item)));
}

impl commands -> list[Command] {
    return [
        Command("init", "start an empty plan", do_init, ["project"]),
        Command("add-person", "add a person", do_add_person, ["person"]),
        Command("add-team", "add a team", do_add_team, ["team"]),
        Command(
            "join",
            "put a person in a team; a person can be in several",
            do_join,
            ["person", "team"],
        ),
        Command("add-task", "add a task, work with an estimate", do_add_task, ["item"]),
        Command(
            "add-approval",
            "add an approval, which takes 1 working day and has one approver",
            do_add_approval,
            ["item"],
        ),
        Command(
            "add-milestone",
            "add a milestone, done as soon as everything it waits for is done",
            do_add_milestone,
            ["item"],
        ),
        Command("add-holiday", "add a day nobody works", do_add_holiday),
        Command("done", "mark a task or an approval as done", do_done, ["item"]),
        Command("items", "list the items", do_items),
        Command("people", "list the people and their teams", do_people),
        Command("teams", "list the teams and their members", do_teams),
        Command("person", "show a person: their teams and open items", do_person, ["person"]),
        Command(
            "team", "show a team: its members and how many open items each leads", do_team, ["team"]
        ),
        Command(
            "assign",
            "put a person on a task as lead or helper",
            do_assign,
            ["person", "item"],
            "A task has one lead at most and any number of helpers. Assigning again changes the "
            "role.",
        ),
        Command(
            "wait",
            "say that ITEM waits for OTHER",
            do_wait,
            ["item", "other"],
            "ITEM cannot start before OTHER is finished and the gap has passed. Saying it again "
            "changes the gap and the reason.",
        ),
        Command(
            "blocked-by",
            "list everything that has to finish before ITEM can start",
            do_blocked_by,
            ["item"],
            "However far back, nearest first, each once, with how many steps away it is. What is "
            "done holds nothing up and is left out.",
        ),
        Command(
            "impact",
            "list everything that moves if ITEM slips",
            do_impact,
            ["item"],
            "However far forward, nearest first, each once. `schedule --if` says by how much.",
        ),
        Command(
            "ready",
            "list the open items that could start today",
            do_ready,
            [],
            "They are the ones that wait for nothing, or only for what is done.",
        ),
        Command(
            "schedule",
            "show when each open item starts and finishes, and when the project does",
            do_schedule,
            [],
            "Dates are the earliest there can be. Working days are Monday to Friday, minus the "
            "holidays. What is done takes no more time, and no gap after it is left to wait for. A "
            "milestone falls on the day the last thing it waits for is over.",
        ),
        Command(
            "unowned",
            "find the nearest open item ITEM waits for that has no lead",
            do_unowned,
            ["item"],
            "An approval is led by its approver. A milestone has nobody assigned, so it is passed "
            "through and never the answer.",
        ),
        Command(
            "check",
            "read the plan file and report every problem in it",
            do_check,
            [],
            "For a file edited by hand. Exit status 1 when there is a problem. Every other command "
            "refuses a plan that has one.",
        ),
        Command("show", "show one item with everything known about it", do_show, ["item"]),
    ];
}

impl add_options(name: str, p: argparse.ArgumentParser) {
    match name {
        case "init":
            p.add_argument(
                "--start",
                type=day_arg,
                required=True,
                metavar="DATE",
                help="date the project starts, YYYY-MM-DD",
            );
        case "add-task":
            p.add_argument(
                "--estimate",
                type=positive_arg,
                required=True,
                metavar="DAYS",
                help="working days it takes",
            );
        case "add-approval":
            p.add_argument(
                "--approver", required=True, metavar="PERSON", help="the one person who approves"
            );
        case "assign":
            p.add_argument(
                "--as", dest="role", choices=["lead", "helper"], required=True, help="the role"
            );
        case "wait":
            p.add_argument(
                "--gap",
                type=whole_arg,
                default=0,
                metavar="DAYS",
                help="working days between the two",
            );
            p.add_argument(
                "--reason", default="", metavar="TEXT", help="why, as 'needs 2 days to cure'"
            );
        case "schedule":
            p.add_argument(
                "--if",
                dest="delay",
                type=delay_arg,
                metavar="ITEM+N",
                help="as if ITEM took N more working days",
            );
        case "add-holiday":
            p.add_argument("day", type=day_arg, metavar="DATE", help="the day, YYYY-MM-DD");
        case _:
            return;
    }
}

impl parser -> argparse.ArgumentParser {
    top = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it.",
        epilog="`planboard COMMAND --help` explains a command. Exit status: 0 when it worked, 1 "
            "when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    top.add_argument(
        "--file", default="plan.json", metavar="PATH", help="the plan file (default: plan.json)"
    );
    subs = top.add_subparsers(title="commands", metavar="COMMAND", required=True);
    for c in commands() {
        about = c.about[0].upper() + c.about[1:] + ".";
        p = subs.add_parser(c.name, help=c.about, description=f"{about} {c.more}".strip());
        p.add_argument(
            "--file",
            default=argparse.SUPPRESS,
            metavar="PATH",
            help="the plan file (default: plan.json)",
        );
        for argument in c.takes {
            p.add_argument(argument, metavar=argument.upper(), help=ARGUMENTS[argument]);
        }
        add_options(c.name, p);
        p.set_defaults(run=c.run);
    }
    return top;
}

impl planboard(argv: list[str]) -> int {
    args = parser().parse_args(argv);
    run: Callable[[str, argparse.Namespace], Answer] = args.run;
    try {
        answer = run(args.file, args);
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
    for line in answer.lines {
        print(line);
    }
    return answer.status;
}

impl do_person(path: str, args: argparse.Namespace) -> Answer {
    return Answer(person_lines(load(path).person(args.person)));
}

impl do_team(path: str, args: argparse.Namespace) -> Answer {
    return Answer(team_lines(load(path).team(args.team)));
}

impl do_assign(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    assign(plan.person(args.person), plan.item(args.item), args.role == "lead");
    save(plan, path);
    return Answer([f"'{args.person}' is now {args.role} on '{args.item}'."]);
}

impl do_wait(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    wait_for(plan.item(args.item), plan.item(args.other), args.gap, args.reason);
    save(plan, path);
    gap = f", with a gap of {days_text(args.gap)}" if args.gap else "";
    return Answer([f"'{args.item}' now waits for '{args.other}'{gap}."]);
}

impl do_blocked_by(path: str, args: argparse.Namespace) -> Answer {
    item = load(path).item(args.item);
    if item.done {
        return Answer([f"'{item.name}' is done: nothing is holding it up."]);
    }
    return Answer(
        reached_lines((item spawn BlockedBy()).reports) or [f"Nothing is holding up '{item.name}'."]
    );
}

impl do_impact(path: str, args: argparse.Namespace) -> Answer {
    item = load(path).item(args.item);
    if item.done {
        return Answer([f"'{item.name}' is done: it cannot slip."]);
    }
    return Answer(
        reached_lines((item spawn Impact()).reports) or [f"Nothing moves if '{item.name}' slips."]
    );
}

impl do_ready(path: str, args: argparse.Namespace) -> Answer {
    return Answer(
        table([item_row(i) for i in ready(load(path))]) or ["No open item could start today."]
    );
}

impl do_unowned(path: str, args: argparse.Namespace) -> Answer {
    item = load(path).item(args.item);
    if item.done {
        return Answer([f"'{item.name}' is done: it waits for nothing."]);
    }
    found = (item spawn Unowned()).found;
    if found is None {
        return Answer([f"'{item.name}' waits for no open item without a lead."]);
    }
    return Answer(reached_lines([found]));
}

impl delay_arg(text: str) -> Delay {
    (item, plus, days) = text.rpartition("+");
    if not plus or not item {
        raise argparse.ArgumentTypeError(f"'{text}' is not written ITEM+N, as 'Dig+3'");
    }
    return Delay(item=item, days=whole_arg(days));
}

impl do_schedule(path: str, args: argparse.Namespace) -> Answer {
    plan = load(path);
    delay: Delay | None = args.delay;
    late = plan.item(delay.item) if delay is not None else None;
    if late is not None and late.done {
        raise PlanError(f"'{late.name}' is done, and cannot take longer");
    }
    planned = schedule(plan);
    if not planned.slots {
        return Answer(["Nothing is open, so there is nothing to schedule."]);
    }
    if delay is None {
        return Answer(
            schedule_lines(planned) + [f"The project finishes on {planned.finish_day()}."]
        );
    }
    moved = schedule(plan, late, delay.days);
    moves = moved.finish - planned.finish;
    change = f"{days_text(moves)} later than {planned.finish_day()}"
        if moves
        else "which does not move";
    return Answer(
        [f"If '{delay.item}' takes {days_text(delay.days)} longer:"]
            + schedule_lines(moved)
            + [f"The project finishes on {moved.finish_day()}, {change}."],
    );
}

impl do_check(path: str, args: argparse.Namespace) -> Answer {
    problems = inspect(path).problems;
    if not problems {
        return Answer([f"{path} has no problems."]);
    }
    return Answer(
        problems + [f"{path} has {len(problems)} problem{'' if len(problems) == 1 else 's'}."], 1
    );
}
