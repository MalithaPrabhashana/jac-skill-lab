impl parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        parents=[common],
        description="Keep a project plan and ask it questions: what holds an item up, what slips "
            "with it, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what a command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands", required=True);
    def cmd(called: str, about: str) -> any {
        return sub.add_parser(called, parents=[common], help=about, description=about);
    }
    c = cmd("init", "Start an empty plan with a project name and a start date.");
    c.add_argument("project", help="the project's name");
    c.add_argument("--start", required=True, metavar="YYYY-MM-DD", help="the first day of work");
    c.add_argument(
        "--force", action="store_true", help="replace a plan file that is there already"
    );
    c = cmd("holiday", "Add a holiday: a weekday nobody works.");
    c.add_argument("day", metavar="YYYY-MM-DD");
    c = cmd("add-person", "Add a person.");
    c.add_argument("name");
    c = cmd("add-team", "Add a team.");
    c.add_argument("name");
    c = cmd("join", "Put a person in a team. A person can be in several teams.");
    c.add_argument("person");
    c.add_argument("team");
    c = cmd("add-task", "Add a task, with its estimate in working days.");
    c.add_argument("name");
    c.add_argument("days", type=int, help="the estimate, in working days (1 or more)");
    c = cmd(
        "add-approval", "Add an approval: it takes 1 working day and has exactly one approver."
    );
    c.add_argument("name");
    c.add_argument("--approver", required=True, metavar="PERSON");
    c = cmd(
        "add-milestone",
        "Add a milestone: it takes no time, has nobody on it, and is done when everything it waits "
        "for is done.",
    );
    c.add_argument("name");
    c = cmd("done", "Mark a task or an approval as done. A milestone is never marked by hand.");
    c.add_argument("item");
    cmd("items", "List the work items, one a line.");
    cmd("people", "List the people, one a line, with their teams.");
    cmd("teams", "List the teams, one a line, with their members.");
    c = cmd("show", "Show an item: what it waits for, what waits for it, and who is on it.");
    c.add_argument("item");
    c = cmd("person", "Show a person: their teams, and their open items with their role on each.");
    c.add_argument("name");
    c = cmd("team", "Show a team: its members, and how many open items each one leads.");
    c.add_argument("name");
    c = cmd(
        "assign", "Put a person on a task, as its lead (one at most) or as a helper (any number)."
    );
    c.add_argument("person");
    c.add_argument("item");
    roles = c.add_mutually_exclusive_group(required=True);
    roles.add_argument("--lead", action="store_true", help="the one person who leads the task");
    roles.add_argument("--helper", action="store_true", help="one of the people who help");
    c = cmd("unassign", "Take a person off a task.");
    c.add_argument("person");
    c.add_argument("item");
    c = cmd("wait", "Say that ITEM waits for BEFORE: ITEM cannot start until BEFORE is done.");
    c.add_argument("item");
    c.add_argument("before");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="DAYS",
        help="working days to leave between BEFORE finishing and ITEM starting",
    );
    c.add_argument(
        "--reason",
        default="",
        metavar="TEXT",
        help="why it waits, such as \"needs 2 days to cure\"",
    );
    c = cmd("unwait", "Say that ITEM no longer waits for BEFORE.");
    c.add_argument("item");
    c.add_argument("before");
    c = cmd(
        "blocked-by",
        "Everything that has to finish before ITEM can start, however far back: nearest first, "
        "with how many steps away each is.",
    );
    c.add_argument("item");
    c = cmd(
        "impact",
        "Everything that moves if ITEM slips, however far forward: nearest first, with how many "
        "steps away each is.",
    );
    c.add_argument("item");
    cmd(
        "ready", "The open items that could start today, because everything they wait for is done."
    );
    c = cmd(
        "unowned", "The nearest open task that ITEM waits on, directly or not, that has no lead."
    );
    c.add_argument("item");
    c = cmd(
        "check",
        "Read a plan file, perhaps edited by hand, and report every problem in it: loops, "
        "approvals with no approver or with an estimate, milestones with people, names that do not "
        "exist. Exits 1 when it finds any.",
    );
    c = cmd(
        "schedule",
        "The earliest start and finish date of every open item, and the date the project finishes. "
        "Working days are Monday to Friday, minus the plan's holidays. Items marked * are on the "
        "longest chain: they have no room to slip.",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );
    return p;
}

impl main(argv: list[str]) -> int {
    p = parser();
    args = p.parse_args(argv);
    path: str = getattr(args, "file", "plan.json");
    try {
        lines = run(args, path);
        for line in lines {
            print(line);
        }
        return 0;
    } except PlanProblems as e {
        print(str(e));
        return 1;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    } except UsageError as e {
        p.print_usage(sys.stderr);
        print(f"planboard: error: {e}", file=sys.stderr);
        return USAGE_ERROR;
    }
}

impl run(args: any, path: str) -> list[str] {
    command: str = args.command;
    if command == "init" {
        return init_plan(args, path);
    }
    if command == "check" {
        return check_plan(Plan.read(path));
    }
    plan = Plan.read(path).strict();
    out: list[str] = [];
    if command == "holiday" {
        day: str = args.day;
        if not is_date(day) {
            raise UsageError(f"{day!r} is not a date like 2027-01-04");
        }
        if day in plan.proj.holidays {
            raise PlanError(f"{day} is a holiday already");
        }
        plan.proj.holidays.append(day);
        plan.proj.holidays.sort();
        plan.save();
        out.append(f"added holiday {day}");
    } elif command == "add-person" {
        plan.add_person(name_arg(args.name));
        plan.save();
        out.append(f"added person {args.name}");
    } elif command == "add-team" {
        plan.add_team(name_arg(args.name));
        plan.save();
        out.append(f"added team {args.name}");
    } elif command == "join" {
        who = plan.need_person(args.person);
        t = plan.need_team(args.team);
        plan.join(who, t);
        plan.save();
        out.append(f"{who.name} is in team {t.name}");
    } elif command == "add-task" {
        days: int = args.days;
        if days < 1 {
            raise UsageError(f"a task's estimate is 1 working day or more, not {days}");
        }
        plan.add_item(Task(name=name_arg(args.name), estimate=days));
        plan.save();
        out.append(f"added task {args.name} ({days} working day{'' if days == 1 else 's'})");
    } elif command == "add-approval" {
        who = plan.need_person(args.approver);
        it = plan.add_item(Approval(name=name_arg(args.name)));
        who +>:Works(role="approver"):+> it;
        plan.save();
        out.append(f"added approval {args.name}, approved by {who.name}");
    } elif command == "add-milestone" {
        plan.add_item(Milestone(name=name_arg(args.name)));
        plan.save();
        out.append(f"added milestone {args.name}");
    } elif command == "done" {
        it = plan.need_item(args.item);
        plan.mark_done(it);
        plan.save();
        out.append(f"{it.name} is done");
        for m in plan.items() {
            if isinstance(m, Milestone) and plan.is_done(m) and plan.has_node(plan.prereqs(m), it) {
                out.append(f"milestone {m.name} is reached");
            }
        }
    } elif command == "items" {
        if not plan.items() {
            out.append("no items yet");
        }
        for it in plan.items() {
            out.append(item_line(plan, it));
        }
    } elif command == "people" {
        if not plan.people() {
            out.append("no people yet");
        }
        for who in plan.people() {
            ts = [t.name for t in plan.teams_of(who)];
            out.append(f"{who.name:<16} teams: {', '.join(ts) if ts else '-'}");
        }
    } elif command == "teams" {
        if not plan.teams() {
            out.append("no teams yet");
        }
        for t in plan.teams() {
            ms = [m.name for m in plan.members(t)];
            out.append(f"{t.name:<16} members: {', '.join(ms) if ms else '-'}");
        }
    } elif command == "show" {
        out.extend(show_item(plan, plan.need_item(args.item)));
    } elif command == "person" {
        out.extend(show_person(plan, plan.need_person(args.name)));
    } elif command == "team" {
        out.extend(show_team(plan, plan.need_team(args.name)));
    } elif command == "assign" {
        who = plan.need_person(args.person);
        it = plan.need_item(args.item);
        lead: bool = args.lead;
        role = "lead" if lead else "helper";
        plan.assign(who, it, role);
        plan.save();
        out.append(f"{who.name} is on {it.name} as {role}");
    } elif command == "unassign" {
        who = plan.need_person(args.person);
        it = plan.need_item(args.item);
        plan.unassign(who, it);
        plan.save();
        out.append(f"{who.name} is off {it.name}");
    } elif command == "wait" {
        it = plan.need_item(args.item);
        before = plan.need_item(args.before);
        gap: int = args.gap;
        if gap < 0 {
            raise UsageError(f"a gap is 0 working days or more, not {gap}");
        }
        reason: str = args.reason;
        if plan.has_node(plan.prereqs(it), before) {
            raise PlanError(f"{it.name} waits for {before.name} already");
        }
        cycle = loop_if_waits(it, before);
        if cycle {
            raise PlanError(
                f"refused: if {it.name} waited for {before.name}, the plan would have a loop: "
                f"{loop_text(cycle)} (each waits for the next)",
            );
        }
        e = plan.add_wait(it, before, gap, reason.strip());
        plan.save();
        out.append(f"{it.name} waits for {before.name}{wait_text(e)}");
    } elif command == "blocked-by" {
        it = plan.need_item(args.item);
        found = blocked_by(it);
        if not found {
            out.append(f"{it.name} waits for nothing: it can start as soon as the plan does");
        }
        out.extend([step_line(plan, s) for s in found]);
        out.extend(loop_note(it));
    } elif command == "impact" {
        it = plan.need_item(args.item);
        found = impact(it);
        if not found {
            out.append(f"nothing waits for {it.name}: if it slips, only it moves");
        }
        out.extend([step_line(plan, s) for s in found]);
        out.extend(loop_note(it));
    } elif command == "ready" {
        found_items = ready(plan);
        if not found_items {
            out.append("nothing is ready to start");
        }
        out.extend([item_line(plan, i) for i in found_items]);
    } elif command == "unowned" {
        it = plan.need_item(args.item);
        hit = unowned(plan, it);
        if hit is None {
            out.append(f"every open task that {it.name} waits on has a lead");
        } else {
            out.append(item_line(plan, hit));
        }
    } elif command == "schedule" {
        out.extend(schedule_lines(plan, args.what_if));
    } elif command == "unwait" {
        it = plan.need_item(args.item);
        before = plan.need_item(args.before);
        plan.remove_wait(it, before);
        plan.save();
        out.append(f"{it.name} no longer waits for {before.name}");
    }
    return out;
}

impl name_arg(called: str) -> str {
    if not called.strip() or called != called.strip() {
        raise UsageError(
            f"{called!r} is not a name: a name is not empty and has no spaces at its ends"
        );
    }
    if called.startswith("-") {
        raise UsageError(f"{called!r} is not a name: a name does not start with -");
    }
    return called;
}

impl init_plan(args: any, path: str) -> list[str] {
    start: str = args.start;
    if not is_date(start) {
        raise UsageError(f"{start!r} is not a date like 2027-01-04");
    }
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} is there already: pass --force to replace it");
    }
    plan = Plan.fresh(name_arg(args.project), start, path);
    plan.save();
    return [f"started plan {plan.proj.name} in {path}, starting {start}"];
}

impl status(plan: Plan, it: Item) -> str {
    return "done" if plan.is_done(it) else "open";
}

impl size(it: Item) -> str {
    if isinstance(it, Task) {
        return f"{it.estimate}d";
    }
    if isinstance(it, Approval) {
        return "1d";
    }
    return "0d";
}

impl who_line(plan: Plan, it: Item) -> str {
    lead = plan.lead(it);
    if isinstance(it, Approval) {
        return f"approver: {lead.name if lead is not None else '-'}";
    }
    if isinstance(it, Milestone) {
        return "";
    }
    helpers = [h.name for h in plan.helpers(it)];
    text = f"lead: {lead.name if lead is not None else '-'}";
    if helpers {
        text += f"  helpers: {', '.join(helpers)}";
    }
    return text;
}

impl item_line(plan: Plan, it: Item) -> str {
    return f"{it.name:<16} {it.kind():<9} {size(it):>4}  {status(plan, it):<4}  "
        f"{who_line(plan, it)}".rstrip();
}

impl step_line(plan: Plan, s: Step) -> str {
    return f"{s.steps:>3} step{' ' if s.steps == 1 else 's'}  {item_line(plan, s.item)}";
}

impl wait_text(e: Waits) -> str {
    text = "";
    if e.gap {
        text += f", gap {e.gap} working day{'' if e.gap == 1 else 's'}";
    }
    if e.reason {
        text += f" ({e.reason})";
    }
    return text;
}

impl show_item(plan: Plan, it: Item) -> list[str] {
    out = [f"{it.name}: {it.kind()}, {status(plan, it)}"];
    if isinstance(it, Task) {
        out.append(f"  estimate: {it.estimate} working day{'' if it.estimate == 1 else 's'}");
    } elif isinstance(it, Approval) {
        out.append("  takes: 1 working day");
    } else {
        out.append("  takes: no time; done when everything it waits for is done");
    }
    if not isinstance(it, Milestone) {
        out.append(f"  {who_line(plan, it)}");
    }
    befores = [edge it ->:Waits:->];
    out.append(f"  waits for: {'nothing' if not befores else ''}".rstrip());
    for e in befores {
        t = plan.target(e);
        out.append(f"    {t.name} [{status(plan, t)}]{wait_text(e)}");
    }
    afters = [edge it <-:Waits:<-];
    out.append(f"  waited on by: {'nothing' if not afters else ''}".rstrip());
    for e in afters {
        s = plan.source(e);
        out.append(f"    {s.name} [{status(plan, s)}]{wait_text(e)}");
    }
    return out;
}

impl show_person(plan: Plan, who: Person) -> list[str] {
    ts = [t.name for t in plan.teams_of(who)];
    out = [f"{who.name}", f"  teams: {', '.join(ts) if ts else '-'}"];
    open_work = [it for it in plan.work_of(who) if not plan.is_done(it)];
    out.append(f"  open items: {'none' if not open_work else ''}".rstrip());
    for it in open_work {
        out.append(f"    {it.name} ({it.kind()}) as {plan.role_of(who, it)}");
    }
    return out;
}

impl show_team(plan: Plan, t: Team) -> list[str] {
    members = plan.members(t);
    out = [f"{t.name}", f"  members: {'none' if not members else ''}".rstrip()];
    for m in members {
        n = len([
            it
            for it in plan.work_of(m)
            if not plan.is_done(it) and plan.role_of(m, it) == "lead"
        ]);
        out.append(f"    {m.name}: leads {n} open item{'' if n == 1 else 's'}");
    }
    return out;
}

impl parse_if(text: str) -> tuple[str, int] {
    (name, plus, n) = text.rpartition("+");
    if not plus or not name or not n.strip().isdigit() {
        raise UsageError(f"--if takes ITEM+N, such as frame+3, not {text!r}");
    }
    return (name, int(n));
}

impl schedule_lines(plan: Plan, what_if: str | None) -> list[str] {
    extra: dict[str, int] = {};
    moved = "";
    if what_if is not None {
        (name, n) = parse_if(what_if);
        it = plan.need_item(name);
        if isinstance(it, Milestone) {
            raise PlanError(f"{it.name} is a milestone: it takes no time, so it cannot take more");
        }
        if plan.is_done(it) {
            raise PlanError(f"{it.name} is done: it cannot take more time");
        }
        extra[it.name] = n;
        moved = it.name;
    }
    sched = schedule(plan, extra);
    if not sched.slots {
        return [f"{plan.proj.name}: every item is done; nothing left to schedule"];
    }
    out: list[str] = [];
    if moved {
        out.append(
            f"as if {moved} took {extra[moved]} more working day{'' if extra[moved] == 1 else 's'}:"
        );
    }
    out.append(
        f"{plan.proj.name}: starts {show_day(sched.cal.day(0))}, finishes "
        f"{show_day(sched.finish())} ({sched.span} working day{'' if sched.span == 1 else 's'})",
    );
    out.append(f"  {'item':<16} {'kind':<9} {'days':>4}  {'start':<14}  {'finish':<14}  slack");
    for s in sched.slots {
        mark = "*" if s.slack == 0 else " ";
        out.append(
            f"{mark} {s.item.name:<16} {s.item.kind():<9} {s.length:>4}  "
            f"{show_day(sched.cal.day(s.first_day())):<14}  "
            f"{show_day(sched.cal.day(s.last_day())):<14}  {s.slack:>5}",
        );
    }
    out.append("* = on the longest chain: no room to slip");
    if moved {
        base_sched = schedule(plan, {});
        shift = sched.span - base_sched.span;
        if shift == 0 {
            out.append(f"the project finish does not move: still {show_day(base_sched.finish())}");
        } else {
            out.append(
                f"the project finish moves {shift} working day{'' if shift == 1 else 's'} later: "
                f"from {show_day(base_sched.finish())} to {show_day(sched.finish())}",
            );
        }
    }
    return out;
}

impl loop_note(it: Item) -> list[str] {
    cycle = path_between(it, it);
    if not cycle {
        return [];
    }
    return [
        f"warning: {it.name} is in a loop: {loop_text(cycle)} (each waits for the next); run "
        f"`planboard check`",
    ];
}

impl check_plan(plan: Plan) -> list[str] {
    found = list(plan.problems);
    for cycle in loops(plan) {
        found.append(f"loop: {loop_text(cycle)} (each waits for the next)");
    }
    if not found {
        return [f"{plan.path}: no problems found"];
    }
    raise PlanProblems(
        "\n".join(found + [f"{plan.path}: {len(found)} problem{'' if len(found) == 1 else 's'}"])
    );
}
