impl parser -> any {
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips with it, and when the project can finish.",
        epilog="The plan is the JSON file plan.json in the current folder, or the file given with "
            "--file. `planboard COMMAND --help` explains a command. Exit status: 0 when it worked, "
            "1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    p.add_argument("--file", default="plan.json", help="the plan file (default: plan.json)");
    shared = argparse.ArgumentParser(add_help=False);
    shared.add_argument(
        "--file", default=argparse.SUPPRESS, help="the plan file (default: plan.json)"
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);
    def add(name: str, help: str, about: str) -> any {
        return sub.add_parser(name, parents=[shared], help=help, description=about);
    }
    c = add(
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to replace a plan file "
        "that exists.",
    );
    c.add_argument("name", help="the project's name");
    c.add_argument("--start", required=True, metavar="YYYY-MM-DD", help="the first day of work");
    c = add("add-person", "add a person", "Add a person to the plan.");
    c.add_argument("name", help="the person's name");
    c = add("add-team", "add a team", "Add a team to the plan.");
    c.add_argument("name", help="the team's name");
    c = add(
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person", help="the person");
    c.add_argument("team", help="the team");
    c = add("add-task", "add a task", "Add a task, with its estimate in working days.");
    c.add_argument("name", help="the task's name");
    c.add_argument(
        "--days", required=True, type=int, metavar="N", help="the estimate, in working days"
    );
    c = add(
        "add-approval",
        "add an approval",
        "Add an approval. It always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name", help="the approval's name");
    c.add_argument(
        "--approver", required=True, metavar="PERSON", help="the one person who approves it"
    );
    c = add(
        "add-milestone",
        "add a milestone",
        "Add a milestone. It takes no time, has nobody on it, and is done as soon as everything it "
        "waits for is done.",
    );
    c.add_argument("name", help="the milestone's name");
    c = add(
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone is done by itself when everything it waits "
        "for is done.",
    );
    c.add_argument("item", help="the task or approval");
    add(
        "items",
        "list the items",
        "List every item: its kind, whether it is done, how long it takes, and who owns it.",
    );
    add("people", "list the people", "List every person and their teams.");
    add("teams", "list the teams", "List every team and how many members it has.");
    c = add(
        "show",
        "show one item",
        "Show an item: what it waits for directly, what waits for it directly (each with gap and "
        "reason), and who is on it.",
    );
    c.add_argument("item", help="the item");
    c = add(
        "person",
        "show one person",
        "Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("name", help="the person");
    c = add(
        "team", "show one team", "Show a team: its members, and how many open items each one leads."
    );
    c.add_argument("name", help="the team");
    c = add(
        "assign",
        "put a person on an item",
        "Put a person on an item. A task has at most one lead and any number of helpers; giving a "
        "task a new lead replaces the old one. An approval has exactly one approver; naming "
        "another replaces it. A milestone has nobody.",
    );
    c.add_argument("item", help="the task or approval");
    c.add_argument("person", help="the person");
    c.add_argument(
        "--as",
        dest="role",
        choices=[LEAD, HELPER, APPROVER],
        default=None,
        help="the person's role: lead or helper on a task (default lead), approver on an approval "
            "(the default there)",
    );
    c = add(
        "unassign",
        "take a person off an item",
        "Take a person off an item, whatever their role. An approval keeps its approver: name "
        "another with assign instead.",
    );
    c.add_argument("item", help="the item");
    c.add_argument("person", help="the person");
    c = add(
        "wait",
        "say that one item waits for another",
        "Say that ITEM cannot start until ON is finished, with an optional gap in working days "
        "after ON finishes and an optional reason. Saying it again changes the gap and reason. A "
        "wait that would make a loop is refused, and the loop named.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="N",
        help="working days between ON finishing and ITEM starting (default 0)",
    );
    c.add_argument(
        "--reason", default="", metavar="TEXT", help="why, as in \"needs 2 days to cure\""
    );
    c = add("unwait", "take a wait away", "Say that ITEM no longer waits for ON.");
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", help="the item it waits for");
    c = add(
        "blocked-by",
        "what has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, each with how many steps away it is and whether it is done. An item reached by "
        "many paths is listed once, at its nearest.",
    );
    c.add_argument("item", help="the item");
    c = add(
        "impact",
        "what moves if an item slips",
        "List everything that moves if ITEM slips, however far forward, nearest first, each with "
        "how many steps away it is.",
    );
    c.add_argument("item", help="the item");
    add(
        "ready",
        "the open items that could start today",
        "List the open tasks and approvals that could start today, because everything they wait "
        "for is done.",
    );
    c = add(
        "unowned",
        "the nearest item waited on that has no owner",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead "
        "(for an approval, no approver). Milestones are passed through, never named: nobody leads "
        "a milestone.",
    );
    c.add_argument("item", help="the item");
    c = add(
        "holiday",
        "add or remove a holiday",
        "Add a holiday: a day that is not a working day. Working days are Monday to Friday, minus "
        "the holidays.",
    );
    c.add_argument("day", metavar="YYYY-MM-DD", help="the holiday");
    c.add_argument("--remove", action="store_true", help="take the holiday away instead");
    add("holidays", "list the holidays", "List the plan's holidays.");
    c = add(
        "schedule",
        "the earliest dates of every open item",
        "Show the earliest start and finish date of every open item, given the project start date, "
        "the estimates, the gaps and the calendar, and the date the project finishes. A * marks "
        "the items on the longest chain, with no room to slip; slack is how many working days an "
        "item can slip without moving the finish. Items already done count as finished before the "
        "start. With --if ITEM+N, show the schedule as if ITEM took N more working days, and how "
        "far the finish moves.",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        default=None,
        help="as if ITEM took N more working days",
    );
    add(
        "check",
        "report every problem in a plan file",
        "Read a plan file, perhaps edited by hand, and report every problem in it, one a line: "
        "loops, approvals with no approver or with an estimate, milestones with people, names that "
        "do not exist, and values of the wrong kind. Exit status 0 when there are none, 1 when "
        "there are.",
    );
    return p;
}

impl run(argv: list[str]) -> int {
    p = parser();
    args: any = None;
    try {
        args = p.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        return int(code) if isinstance(code, int) else 0;
    }
    try {
        return perform(args);
    } except UsageError as e {
        print(f"planboard {args.command}: error: {e}", file=sys.stderr);
        return 2;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
}

impl say(lines: list[str]) {
    for line in lines {
        print(line);
    }
}

impl open_plan(path: str) -> Project {
    problems = load_plan(path);
    if problems {
        many = "problem" if len(problems) == 1 else "problems";
        raise PlanError(
            f"{path} has {len(problems)} {many} to fix by hand; `planboard check` lists them"
        );
    }
    broken = rule_problems();
    if broken {
        many = "problem" if len(broken) == 1 else "problems";
        print(
            f"planboard: warning: {path} has {len(broken)} {many}; `planboard check` lists them",
            file=sys.stderr,
        );
    }
    return project();
}

impl perform(args: any) -> int {
    path: str = args.file;
    command: str = args.command;
    if command == "init" {
        return cmd_init(path, args);
    }
    if command == "check" {
        return cmd_check(path);
    }
    if command in ["add-task", "add-approval", "add-milestone"] {
        return cmd_add(path, command.removeprefix("add-"), args);
    }
    if command == "done" {
        return cmd_done(path, args);
    }
    open_plan(path);
    if command == "add-person" {
        name = check_name(args.name, "person");
        if find_person(name) is not None {
            raise PlanError(f"there is a person named '{name}' already");
        }
        root ++> Person(name=name);
        save_plan(path);
        print(f"added person {name}");
    } elif command == "add-team" {
        name = check_name(args.name, "team");
        if find_team(name) is not None {
            raise PlanError(f"there is a team named '{name}' already");
        }
        root ++> Team(name=name);
        save_plan(path);
        print(f"added team {name}");
    } elif command == "join" {
        who = person(args.person);
        t = team(args.team);
        if who in members_of(t) {
            print(f"{who.name} is in {t.name} already");
            return 0;
        }
        t +>:Member:+> who;
        save_plan(path);
        print(f"{who.name} joined {t.name}");
    } elif command == "items" {
        lines = item_lines(all_items());
        say(lines or ["no items"]);
    } elif command == "people" {
        lines = people_lines(all_people());
        say(lines or ["no people"]);
    } elif command == "teams" {
        lines = team_lines(all_teams());
        say(lines or ["no teams"]);
    } elif command == "show" {
        say(item_page(item(args.item)));
    } elif command == "person" {
        say(person_page(person(args.name)));
    } elif command == "team" {
        say(team_page(team(args.name)));
    } elif command == "assign" {
        say([assign(item(args.item), person(args.person), args.role)]);
        save_plan(path);
    } elif command == "unassign" {
        say([unassign(item(args.item), person(args.person))]);
        save_plan(path);
    } elif command == "wait" {
        gap: int = args.gap;
        if gap < 0 {
            raise UsageError("a gap is a whole number of working days, 0 or more");
        }
        waiter = item(args.item);
        on = item(args.on);
        loop = loop_if_waits(waiter, on);
        if loop {
            raise PlanError(
                f"{waiter.name} cannot wait for {on.name}: that would make a loop: "
                f"{loop_text(loop)} (each waits for the next)",
            );
        }
        say([add_wait(waiter, on, gap, args.reason.strip())]);
        save_plan(path);
    } elif command == "unwait" {
        waiter = item(args.item);
        on = item(args.on);
        if on not in [waiter ->:Waits:->] {
            raise PlanError(f"{waiter.name} does not wait for {on.name}");
        }
        waiter del ->:Waits:-> on;
        save_plan(path);
        print(f"{waiter.name} no longer waits for {on.name}");
    } elif command == "blocked-by" {
        it = item(args.item);
        lines = chain_lines(blocked_by(it));
        say(lines or [f"{it.name} waits for nothing"]);
    } elif command == "impact" {
        it = item(args.item);
        lines = chain_lines(impact(it));
        say(lines or [f"nothing waits for {it.name}"]);
    } elif command == "ready" {
        lines = item_lines(ready());
        say(lines or ["nothing is ready: every open item waits for something open"]);
    } elif command == "unowned" {
        it = item(args.item);
        found = unowned(it);
        if found is None {
            print(f"every open item {it.name} waits on has an owner");
        } else {
            (gap_item, steps) = found;
            role = "approver" if isinstance(gap_item, Approval) else "lead";
            away = "1 step" if steps == 1 else f"{steps} steps";
            print(f"{gap_item.name}  {gap_item.kind()}, {away} away, has no {role}");
        }
    } elif command == "holiday" {
        proj = project();
        day = parse_day(args.day).isoformat();
        if args.remove {
            if day not in proj.holidays {
                raise PlanError(f"{day} is not a holiday in the plan");
            }
            proj.holidays.remove(day);
            print(
                f"{day} is a working day again"
                    if parse_day(day).weekday() < 5
                    else f"{day} is no longer a holiday",
            );
        } else {
            if day in proj.holidays {
                print(f"{day} is a holiday already");
                return 0;
            }
            proj.holidays.append(day);
            print(f"added holiday {day}");
        }
        save_plan(path);
    } elif command == "holidays" {
        days = sorted(project().holidays);
        say(days or ["no holidays"]);
    } elif command == "schedule" {
        return cmd_schedule(args.what_if);
    }
    return 0;
}

impl cmd_init(path: str, args: any) -> int {
    if os.path.exists(path) {
        raise PlanError(f"{path} exists already; remove it or give another --file");
    }
    name = check_name(args.name, "project");
    start: str = args.start;
    parse_day(start);
    new_plan(name, start);
    save_plan(path);
    print(f"started plan '{name}' in {path}, starting {start}");
    return 0;
}

impl cmd_add(path: str, kind: str, args: any) -> int {
    open_plan(path);
    name = check_name(args.name, kind);
    if find_item(name) is not None {
        raise PlanError(f"there is an item named '{name}' already");
    }
    estimate: int | None = None;
    if kind == "task" {
        days: int = args.days;
        if days < 0 {
            raise UsageError("an estimate is a whole number of working days, 0 or more");
        }
        estimate = days;
    }
    approver: Person | None = None;
    if kind == "approval" {
        approver = person(args.approver);
    }
    it = make_item(kind, name, estimate);
    if approver is not None {
        approver +>:Works(role=APPROVER):+> it;
    }
    save_plan(path);
    print(f"added {kind} {name}");
    return 0;
}

impl cmd_done(path: str, args: any) -> int {
    open_plan(path);
    it = item(args.item);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done"
        );
    }
    if it.done {
        print(f"{it.name} is done already");
        return 0;
    }
    it.done = True;
    save_plan(path);
    print(f"marked {it.name} done");
    return 0;
}

impl cmd_schedule(what_if: str | None) -> int {
    base = make_schedule({});
    if what_if is None {
        say(schedule_lines(base));
        return 0;
    }
    (name, plus, more) = what_if.rpartition("+");
    days = 0;
    try {
        days = int(more);
    } except ValueError {
        raise UsageError(f"--if takes ITEM+N, as in build+3, not '{what_if}'");
    }
    if not plus or not name or days < 0 {
        raise UsageError(
            f"--if takes ITEM+N with N a whole number of working days, as in build+3, not "
            f"'{what_if}'",
        );
    }
    it = item(name);
    if is_done(it) {
        raise PlanError(f"{it.name} is done: it cannot slip any more");
    }
    moved = make_schedule({it.name: days});
    say(schedule_lines(moved));
    shift = moved.finish - base.finish;
    cal = base.calendar;
    print("");
    if shift == 0 {
        print(
            f"if {it.name} took {days_text(days)} more, the finish would not move: it stays "
            f"{cal.label(base.finish_day())}",
        );
    } else {
        print(
            f"if {it.name} took {days_text(days)} more, the finish would move {days_text(shift)}, "
            f"from {cal.label(base.finish_day())} to {cal.label(moved.finish_day())}",
        );
    }
    return 0;
}

impl cmd_check(path: str) -> int {
    problems = load_plan(path) + rule_problems();
    if not problems {
        print(f"{path}: no problems");
        return 0;
    }
    say(problems);
    many = "problem" if len(problems) == 1 else "problems";
    print(f"{path}: {len(problems)} {many}", file=sys.stderr);
    return 1;
}
