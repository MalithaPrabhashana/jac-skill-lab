impl file_option -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument("--file", default=argparse.SUPPRESS, metavar="PATH", help=FILE_HELP);
    return common;
}

impl build_parser -> argparse.ArgumentParser {
    common = file_option();
    p = argparse.ArgumentParser(
        prog="planboard",
        description=ABOUT,
        parents=[common],
        epilog="Run 'planboard COMMAND --help' for what one command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    sub = p.add_subparsers(dest="command", required=True, metavar="COMMAND");
    c = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date.",
    );
    c.add_argument("project", help="the project's name");
    c.add_argument("--start", required=True, metavar="YYYY-MM-DD", help="the date work starts");
    c.add_argument(
        "--force", action="store_true", help="replace a plan file that is there already"
    );
    c = sub.add_parser(
        "add",
        parents=[common],
        help="add a person, team, task, approval, milestone or holiday",
        description="Add a person, a team, a work item or a holiday to the plan.",
    );
    what = c.add_subparsers(dest="what", required=True, metavar="WHAT");
    w = what.add_parser(
        "person", parents=[common], help="add a person", description="Add a person."
    );
    w.add_argument("name");
    w = what.add_parser(
        "team",
        parents=[common],
        help="add a team",
        description="Add a team. Put people in it with 'planboard join'.",
    );
    w.add_argument("name");
    w = what.add_parser(
        "task",
        parents=[common],
        help="add a task, with an estimate",
        description="Add a task, which takes its estimate in working days.",
    );
    w.add_argument("name");
    w.add_argument(
        "--estimate",
        type=int,
        required=True,
        metavar="DAYS",
        help="working days the task takes (1 or more)",
    );
    w = what.add_parser(
        "approval",
        parents=[common],
        help="add an approval, with its approver",
        description="Add an approval: it takes 1 working day and has exactly one approver.",
    );
    w.add_argument("name");
    w.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");
    w = what.add_parser(
        "milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone: it takes no time, has nobody on it, and is done when "
            "everything it waits for is done.",
    );
    w.add_argument("name");
    w = what.add_parser(
        "holiday",
        parents=[common],
        help="add a day nobody works",
        description="Add a holiday: a weekday that is not a working day.",
    );
    w.add_argument("day", metavar="YYYY-MM-DD");
    c = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");
    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval as done. A milestone is done when everything it "
            "waits for is done, and cannot be marked.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "list",
        parents=[common],
        help="list items, people or teams",
        description="List the plan's items, people or teams, one a line.",
    );
    c.add_argument(
        "what",
        nargs="?",
        choices=["items", "people", "teams"],
        default="items",
        help="what to list (default: items)",
    );
    c = sub.add_parser(
        "show",
        parents=[common],
        help="show one item, person or team",
        description="Show an item (what it waits for, what waits for it, who is on it), a person "
            "(their teams and open items) or a team (its members and how many open items each "
            "leads).",
    );
    c.add_argument("what", choices=["item", "person", "team"]);
    c.add_argument("name");
    c = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task as lead or helper",
        description="Put a person on a task as its lead (one at most) or as a helper (any number).",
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
    c = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task, whatever their role on it.",
    );
    c.add_argument("item");
    c.add_argument("person");
    c = sub.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM cannot start until ON is finished, optionally with a gap of "
            "working days after it and a reason. A wait that would make a loop is refused.",
    );
    c.add_argument("item", metavar="ITEM", help="the item that waits");
    c.add_argument("on", metavar="ON", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days between ON finishing and ITEM starting (default: 0)",
    );
    c.add_argument(
        "--reason", default="", metavar="TEXT", help="why ITEM waits, as in 'needs 2 days to cure'"
    );
    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before an item can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if an item slips",
        description="List everything that moves if ITEM slips, however far forward, nearest first, "
            "each with how many steps away it is.",
    );
    c.add_argument("item");
    sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open items that could start today, because everything they wait for "
            "is done.",
    );
    c = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item an item waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has nobody leading it (for an approval, no approver). Milestones are passed through, "
            "as nobody leads them.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "schedule",
        parents=[common],
        help="when each open item can start and finish, and the project's finish",
        description="Print the earliest start and finish date of every open item, from the "
            "project's start date, the estimates, the gaps and the calendar (Monday to Friday, "
            "less the plan's holidays), and the date the project finishes. Items marked * are on "
            "the longest chain: they have no room to slip.",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );
    sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file edited by hand",
        description="Read the plan file, which someone may have edited by hand, and report every "
            "problem, one a line: loops, approvals with no approver or with an estimate, "
            "milestones with people, names that do not exist, values of the wrong kind. Exits with "
            "1 when there is any. Commands that change the plan refuse a plan with problems.",
    );
    return p;
}

impl plan_path(args: any) -> str {
    found: str = getattr(args, "file", "plan.json");
    return found;
}

impl run_init(args: any, path: str) -> list[str] {
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} exists already: use --force to replace it");
    }
    project: str = args.project;
    start: str = args.start;
    if project.strip() == "" {
        raise PlanError("the project needs a name");
    }
    plan = new_plan(project, parse_date(start).isoformat());
    save_plan(plan, path);
    return [f"started {project} at {path}, starting {plan.start}"];
}

impl run_add(plan: Plan, args: any) -> list[str] {
    what: str = args.what;
    if what == "person" {
        add_person(plan, args.name);
        return [f"added person {args.name}"];
    }
    if what == "team" {
        add_team(plan, args.name);
        return [f"added team {args.name}"];
    }
    if what == "task" {
        t = add_task(plan, args.name, args.estimate);
        return [f"added task {t.name} ({plural(t.estimate, 'working day')})"];
    }
    if what == "approval" {
        a = add_approval(plan, args.name, args.approver);
        return [f"added approval {a.name}, approved by {args.approver}"];
    }
    if what == "milestone" {
        add_milestone(plan, args.name);
        return [f"added milestone {args.name}"];
    }
    add_holiday(plan, args.day);
    return [f"added holiday {args.day}"];
}

impl run_command(args: any, path: str) -> list[str] {
    cmd: str = args.command;
    if cmd == "init" {
        return run_init(args, path);
    }
    raw = read_raw(path);
    plan = build_plan(raw);
    problems = len(raw_problems(raw)) + len(find_loops(plan));
    if problems and cmd in CHANGES {
        raise PlanError(
            f"{path} has {plural(problems, 'problem')}, so it is left as it is: run 'planboard "
            f"check' to see them, and fix the file first",
        );
    }
    if problems {
        print(
            f"planboard: warning: {path} has {plural(problems, 'problem')}; run 'planboard check' "
            f"to see them",
            file=sys.stderr,
        );
    }
    if cmd == "add" {
        out = run_add(plan, args);
        save_plan(plan, path);
        return out;
    }
    if cmd == "join" {
        join_team(plan, args.person, args.team);
        save_plan(plan, path);
        return [f"{args.person} is now in {args.team}"];
    }
    if cmd == "done" {
        i = mark_done(plan, args.item);
        save_plan(plan, path);
        return [f"{i.name} is done"];
    }
    if cmd == "assign" {
        role: str = args.role;
        assign(plan, args.item, args.person, role);
        save_plan(plan, path);
        return [f"{args.person} is now {role} on {args.item}"];
    }
    if cmd == "unassign" {
        unassign(plan, args.item, args.person);
        save_plan(plan, path);
        return [f"{args.person} is off {args.item}"];
    }
    if cmd == "wait" {
        gap: int = args.gap;
        wait_for(plan, args.item, args.on, gap, args.reason);
        save_plan(plan, path);
        return [
            f"{args.item} now waits for {args.on}"
                + (f", with a gap of {plural(gap, 'working day')}" if gap else ""),
        ];
    }
    if cmd == "blocked-by" {
        i = find_item(plan, args.item);
        return with_loop(i, blocked_by(i), f"{i.name} waits for nothing");
    }
    if cmd == "impact" {
        i = find_item(plan, args.item);
        return with_loop(i, impact(i), f"nothing waits for {i.name}");
    }
    if cmd == "ready" {
        return ready_lines(ready(plan));
    }
    if cmd == "unowned" {
        i = find_item(plan, args.item);
        return unowned_lines(i.name, nearest_unowned(i));
    }
    if cmd == "schedule" {
        before = schedule_plan(plan, {});
        what_if: str | None = args.what_if;
        if what_if is None {
            return schedule_lines(plan, before);
        }
        (called, more) = parse_what_if(what_if);
        i = find_item(plan, called);
        if is_done(i) {
            raise PlanError(f"{called} is done: it cannot slip");
        }
        after = schedule_plan(plan, {called: more});
        return what_if_lines(plan, called, more, before, after);
    }
    if cmd == "list" {
        what: str = args.what;
        if what == "people" {
            return list_people(plan);
        }
        if what == "teams" {
            return list_teams(plan);
        }
        return list_items(plan);
    }
    if cmd == "show" {
        kind: str = args.what;
        if kind == "person" {
            return show_person(plan, args.name);
        }
        if kind == "team" {
            return show_team(plan, args.name);
        }
        return show_item(plan, args.name);
    }
    raise PlanError(f"unknown command {cmd}");
}

impl run(argv: list[str]) -> int {
    args = build_parser().parse_args(argv);
    try {
        cmd: str = args.command;
        if cmd == "check" {
            found = check_file(plan_path(args));
            for line in found {
                print(line);
            }
            if found {
                return 1;
            }
            print(f"{plan_path(args)}: no problems found");
            return 0;
        }
        for line in run_command(args, plan_path(args)) {
            print(line);
        }
    } except UsageError as e {
        print(
            f"usage: planboard schedule [--if ITEM+N]\nplanboard schedule: error: {e}",
            file=sys.stderr,
        );
        return 2;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    } except Exception as e {
        print(f"planboard: something went wrong: {e}", file=sys.stderr);
        return 1;
    }
    return 0;
}

impl check_file(path: str) -> list[str] {
    raw = read_raw(path);
    found = raw_problems(raw);
    for loop in find_loops(build_plan(raw)) {
        found.append(f"loop: {loop_text(loop)}");
    }
    return found;
}

impl parse_what_if(text: str) -> tuple[str, int] {
    (called, plus, more) = text.rpartition("+");
    if plus == "" or called == "" or not more.isdigit() {
        raise UsageError(
            f"--if takes ITEM+N, where N is a whole number of working days, as in --if design+3, "
            f"not '{text}'",
        );
    }
    return (called, int(more));
}

impl with_loop(i: Item, steps: list[Step], empty: str) -> list[str] {
    loop = path_between(i, i);
    if not loop {
        return step_lines(steps, empty);
    }
    lines = step_lines(steps, empty) if steps else [];
    return lines + [f"warning: {i.name} is on a loop, so it can never start: {loop_text(loop)}"];
}
