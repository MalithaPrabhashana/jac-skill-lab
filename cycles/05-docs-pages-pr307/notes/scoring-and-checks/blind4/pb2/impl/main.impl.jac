impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips if it slips, and when it can all finish.",
        epilog="Each command has its own --help, as in: planboard add task --help",
    );
    p.add_argument(
        "--file", default="plan.json", help="the plan file (default: plan.json in this folder)"
    );
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in this folder)",
    );
    sub = p.add_subparsers(dest="command", required=True, metavar="COMMAND", title="commands");

    c = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date.",
    );
    c.add_argument("project", help="the project's name");
    c.add_argument("--start", required=True, help="the first day of the project, YYYY-MM-DD");

    add = sub.add_parser(
        "add",
        help="add a person, team, task, approval, milestone or holiday",
        description="Add something to the plan.",
    );
    addsub = add.add_subparsers(dest="what", required=True, metavar="WHAT", title="what to add");
    c = addsub.add_parser(
        "person", parents=[common], help="a person who can do work", description="Add a person."
    );
    c.add_argument("name");
    c = addsub.add_parser(
        "team",
        parents=[common],
        help="a team of people",
        description="Add a team; put people in it with planboard join.",
    );
    c.add_argument("name");
    c = addsub.add_parser(
        "task",
        parents=[common],
        help="a task with an estimate",
        description="Add a task, which takes its estimate in working days.",
    );
    c.add_argument("name");
    c.add_argument("--days", type=int, required=True, help="the estimate, in working days");
    c = addsub.add_parser(
        "approval",
        parents=[common],
        help="an approval by one person",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name");
    c.add_argument("--approver", required=True, help="the person who approves");
    c = addsub.add_parser(
        "milestone",
        parents=[common],
        help="a milestone, which takes no time",
        description="Add a milestone: it takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    c.add_argument("name");
    c = addsub.add_parser(
        "holiday",
        parents=[common],
        help="a day nobody works",
        description="Add a holiday: a weekday that is not a working day.",
    );
    c.add_argument("day", help="YYYY-MM-DD");

    c = sub.add_parser(
        "remove-holiday",
        parents=[common],
        help="take a holiday out of the calendar",
        description="Take a holiday out of the calendar.",
    );
    c.add_argument("day", help="YYYY-MM-DD");

    c = sub.add_parser(
        "estimate",
        parents=[common],
        help="change a task's estimate",
        description="Change a task's estimate.",
    );
    c.add_argument("task");
    c.add_argument("days", type=int, help="the new estimate, in working days");

    c = sub.add_parser(
        "join",
        parents=[common],
        help="put a person in a team",
        description="Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");
    c = sub.add_parser(
        "leave",
        parents=[common],
        help="take a person out of a team",
        description="Take a person out of a team.",
    );
    c.add_argument("person");
    c.add_argument("team");

    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is done by itself, when "
            "everything it waits for is done.",
    );
    c.add_argument("item");
    c = sub.add_parser(
        "reopen",
        parents=[common],
        help="mark a done task or approval open again",
        description="Mark a task or an approval open again.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task as lead or helper",
        description="Put a person on a task, as its lead or as a helper. A task has one lead at "
            "most and any number of helpers.",
    );
    c.add_argument("person");
    c.add_argument("task");
    c.add_argument(
        "--role", choices=["lead", "helper"], default="lead", help="lead (the default) or helper"
    );
    c = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task, whether lead or helper.",
    );
    c.add_argument("person");
    c.add_argument("task");

    c = sub.add_parser(
        "wait",
        parents=[common],
        help="say that ITEM waits for FOR",
        description="Say that ITEM cannot start until FOR is done, with an optional gap in working "
            "days after FOR and an optional reason. A wait that would make a loop is refused.",
    );
    c.add_argument("item", metavar="ITEM", help="the item that waits");
    c.add_argument("prereq", metavar="FOR", help="the item it waits for");
    c.add_argument(
        "--gap", type=int, default=0, help="working days between FOR finishing and ITEM starting"
    );
    c.add_argument("--reason", default="", help="why, as in \"needs 2 days to cure\"");
    c = sub.add_parser(
        "unwait",
        parents=[common],
        help="take away a wait",
        description="Say that ITEM no longer waits for FOR.",
    );
    c.add_argument("item", metavar="ITEM");
    c.add_argument("prereq", metavar="FOR");

    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before ITEM can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is and whether it is done.",
    );
    c.add_argument("item", metavar="ITEM");
    c = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if ITEM slips",
        description="List everything that moves if ITEM slips: what waits for it, however far "
            "forward, nearest first, each with how many steps away it is. Done items do not move "
            "and are left out.",
    );
    c.add_argument("item", metavar="ITEM");
    sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open tasks and approvals that could start today, because everything "
            "they wait for is done.",
    );
    c = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item ITEM waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has no lead (for an approval: no approver). Milestones need no lead and are passed "
            "through.",
    );
    c.add_argument("item", metavar="ITEM");

    c = sub.add_parser(
        "schedule",
        parents=[common],
        help="earliest start and finish of every open item, and the finish date",
        description="Work out the earliest start and finish date of every open item from the "
            "project start date, the estimates, the gaps and the calendar (Monday to Friday, minus "
            "holidays), and the date the project finishes. Items marked * are on the longest "
            "chain: they have no room to slip. Done items are behind us: an open item that waits "
            "only for done items can start on the project start date.",
    );
    c.add_argument(
        "--if",
        dest="slip",
        metavar="ITEM+N",
        default=None,
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );

    c = sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file",
        description="Read the plan file, which someone may have edited by hand, and report every "
            "problem: loops, approvals with no approver or with an estimate, milestones with "
            "people, names that do not exist, and values of the wrong kind. Exits 1 when there are "
            "problems.",
    );

    lst = sub.add_parser(
        "list",
        help="list items, people, teams or holidays",
        description="List what the plan holds, one a line.",
    );
    lstsub = lst.add_subparsers(dest="what", required=True, metavar="WHAT", title="what to list");
    lstsub.add_parser(
        "items",
        parents=[common],
        help="every work item",
        description="List every work item: its kind, its time, whether it is done, and who is on "
            "it.",
    );
    lstsub.add_parser(
        "people",
        parents=[common],
        help="every person",
        description="List every person and their teams.",
    );
    lstsub.add_parser(
        "teams", parents=[common], help="every team", description="List every team and its members."
    );
    lstsub.add_parser(
        "holidays",
        parents=[common],
        help="every holiday",
        description="List the holidays in the calendar.",
    );

    show = sub.add_parser(
        "show",
        help="show one item, person or team",
        description="Show one item, person or team with everything known about it.",
    );
    showsub = show.add_subparsers(dest="what", required=True, metavar="WHAT", title="what to show");
    c = showsub.add_parser(
        "item",
        parents=[common],
        help="an item: who is on it, what it waits for, what waits for it",
        description="Show an item: who is on it, what it waits for directly and what waits for it "
            "directly, each with its gap and reason.",
    );
    c.add_argument("name");
    c = showsub.add_parser(
        "person",
        parents=[common],
        help="a person: their teams and open items",
        description="Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("name");
    c = showsub.add_parser(
        "team",
        parents=[common],
        help="a team: its members and what they lead",
        description="Show a team: its members, and how many open items each one leads.",
    );
    c.add_argument("name");
    return p;
}

impl table(rows: list[list[str]]) -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [];
    for row in rows {
        for (i, cell) in enumerate(row) {
            if i >= len(widths) {
                widths.append(0);
            }
            widths[i] = max(widths[i], len(cell));
        }
    }
    out: list[str] = [];
    for row in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(row) {
            cells.append(cell if i == len(row) - 1 else cell.ljust(widths[i]));
        }
        out.append("  ".join(cells).rstrip());
    }
    return out;
}

impl days_text(n: int) -> str {
    return "1 day" if n == 1 else f"{n} days";
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl time_text(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "no time";
    }
    return days_text(duration(it));
}

impl who_text(it: Item) -> str {
    if isinstance(it, Task) {
        parts: list[str] = [];
        lead = lead_of(it);
        parts.append(f"lead {lead.name}" if lead is not None else "no lead");
        helpers = [h.name for h in helpers_of(it)];
        if helpers {
            parts.append("helpers " + ", ".join(helpers));
        }
        return "; ".join(parts);
    }
    if isinstance(it, Approval) {
        approver = approver_of(it);
        return f"approver {approver.name}" if approver is not None else "no approver";
    }
    return "";
}

impl wait_text(w: Wait) -> str {
    parts: list[str] = [];
    if w.gap {
        parts.append(f"gap {days_text(w.gap)}");
    }
    if w.reason {
        parts.append(w.reason);
    }
    return f"({', '.join(parts)})" if parts else "";
}

impl cmd_init(path: str, called: str, start: str) -> list[str] {
    if os.path.exists(path) {
        raise PlanError(f"there is a plan at {path} already");
    }
    clear_plan();
    p = new_project(called, start);
    return [f"started plan '{p.name}', starting {p.start}, in {path}"];
}

impl cmd_add(what: str, called: str, days: int, approver: str) -> list[str] {
    if what == "person" {
        add_person(called);
        return [f"added person {called}"];
    }
    if what == "team" {
        add_team(called);
        return [f"added team {called}"];
    }
    if what == "task" {
        add_task(called, days);
        return [f"added task {called} ({days_text(days)})"];
    }
    if what == "approval" {
        add_approval(called, approver);
        return [f"added approval {called} (approver {approver})"];
    }
    if what == "milestone" {
        add_milestone(called);
        return [f"added milestone {called}"];
    }
    add_holiday(called);
    return [f"added holiday {parse_day(called).isoformat()}"];
}

impl list_items -> list[str] {
    rows: list[list[str]] = [];
    for it in items() {
        rows.append([it.name, kind_of(it), time_text(it), status_of(it), who_text(it)]);
    }
    return table(rows) or ["no items"];
}

impl list_people -> list[str] {
    rows: list[list[str]] = [];
    for who in people() {
        ts = [t.name for t in teams_of(who)];
        rows.append([who.name, ("teams " + ", ".join(ts)) if ts else "no team"]);
    }
    return table(rows) or ["no people"];
}

impl list_teams -> list[str] {
    rows: list[list[str]] = [];
    for t in teams() {
        ms = [m.name for m in members_of(t)];
        rows.append([t.name, ("members " + ", ".join(ms)) if ms else "no members"]);
    }
    return table(rows) or ["no teams"];
}

impl list_holidays -> list[str] {
    return list(project().holidays) or ["no holidays"];
}

impl show_item(it: Item) -> list[str] {
    out = [f"{it.name}: {kind_of(it)}, {time_text(it)}, {status_of(it)}"];
    if isinstance(it, Task) {
        lead = lead_of(it);
        out.append(f"lead: {lead.name if lead is not None else 'none'}");
        helpers = [h.name for h in helpers_of(it)];
        out.append(f"helpers: {', '.join(helpers) if helpers else 'none'}");
    } elif isinstance(it, Approval) {
        approver = approver_of(it);
        out.append(f"approver: {approver.name if approver is not None else 'none'}");
    }
    ups = waits_of(it);
    out.append(f"waits for: {'none' if not ups else ''}".rstrip());
    out.extend([
        "  " + line
        for line in table([[w.other.name, status_of(w.other), wait_text(w)] for w in ups])
    ]);
    downs = waited_on_by(it);
    out.append(f"waited on by: {'none' if not downs else ''}".rstrip());
    out.extend([
        "  " + line
        for line in table([[w.other.name, status_of(w.other), wait_text(w)] for w in downs])
    ]);
    return out;
}

impl show_person(who: Person) -> list[str] {
    ts = [t.name for t in teams_of(who)];
    out = [who.name, f"teams: {', '.join(ts) if ts else 'none'}"];
    rows: list[list[str]] = [];
    for (it, role) in roles_of(who) {
        if not is_done(it) {
            rows.append([it.name, kind_of(it), role]);
        }
    }
    out.append(f"open items: {'none' if not rows else ''}".rstrip());
    out.extend(["  " + line for line in table(rows)]);
    return out;
}

impl show_team(t: Team) -> list[str] {
    out = [t.name];
    ms = members_of(t);
    out.append(f"members: {'none' if not ms else ''}".rstrip());
    rows: list[list[str]] = [];
    for m in ms {
        n = len([1 for (it, role) in roles_of(m) if role == "lead" and not is_done(it)]);
        rows.append([m.name, f"leads {n} open item{'' if n == 1 else 's'}"]);
    }
    out.extend(["  " + line for line in table(rows)]);
    return out;
}

impl execute(ns: argparse.Namespace) -> list[str] {
    path: str = ns.file;
    command: str = ns.command;
    if command == "init" {
        out = cmd_init(path, ns.project, ns.start);
        save_plan(path);
        return out;
    }
    problems = load_plan(path);
    if command not in READS and problems {
        raise PlanError(
            f"{path} has {len(problems)} problem{'' if len(problems) == 1 else 's'}; see planboard "
            f"check, and fix it by hand first",
        );
    }
    if command == "check" {
        return cmd_check(path, problems);
    }
    if problems {
        print(f"planboard: warning: {path} has problems; see planboard check", file=sys.stderr);
    }
    out = run_command(ns, command);
    if command not in READS {
        save_plan(path);
    }
    return out;
}

impl run_command(ns: argparse.Namespace, command: str) -> list[str] {
    if command == "add" {
        what: str = ns.what;
        called: str = ns.name if what != "holiday" else ns.day;
        days: int = ns.days if what == "task" else 0;
        approver: str = ns.approver if what == "approval" else "";
        return cmd_add(what, called, days, approver);
    }
    if command == "remove-holiday" {
        remove_holiday(ns.day);
        return [f"removed holiday {parse_day(ns.day).isoformat()}"];
    }
    if command == "estimate" {
        it = find_item(ns.task);
        set_estimate(it, ns.days);
        return [f"{it.name} now takes {days_text(duration(it))}"];
    }
    if command == "join" {
        who = find_person(ns.person);
        t = find_team(ns.team);
        join_team(who, t);
        return [f"{who.name} is in {t.name}"];
    }
    if command == "leave" {
        who = find_person(ns.person);
        t = find_team(ns.team);
        leave_team(who, t);
        return [f"{who.name} left {t.name}"];
    }
    if command == "done" {
        it = find_item(ns.item);
        mark_done(it);
        return [f"{it.name} is done"];
    }
    if command == "reopen" {
        it = find_item(ns.item);
        reopen(it);
        return [f"{it.name} is open again"];
    }
    if command == "assign" {
        who = find_person(ns.person);
        it = find_item(ns.task);
        role: str = ns.role;
        assign(who, it, role);
        return [f"{who.name} is {role} on {it.name}"];
    }
    if command == "unassign" {
        who = find_person(ns.person);
        it = find_item(ns.task);
        unassign(who, it);
        return [f"{who.name} is off {it.name}"];
    }
    if command == "wait" {
        it = find_item(ns.item);
        prereq = find_item(ns.prereq);
        gap: int = ns.gap;
        reason: str = ns.reason;
        safe_wait(it, prereq, gap, reason);
        extra = wait_text(Wait(other=prereq, gap=gap, reason=reason));
        return [f"{it.name} waits for {prereq.name} {extra}".rstrip()];
    }
    if command == "unwait" {
        it = find_item(ns.item);
        prereq = find_item(ns.prereq);
        remove_wait(it, prereq);
        return [f"{it.name} no longer waits for {prereq.name}"];
    }
    if command == "blocked-by" {
        it = find_item(ns.item);
        return show_reach(
            blocked_by(it),
            f"{it.name} can start now: it waits for nothing",
            f"before {it.name} can start:",
            False,
        )
            + loop_note(it);
    }
    if command == "impact" {
        it = find_item(ns.item);
        return show_reach(
            impact(it),
            f"nothing moves if {it.name} slips",
            f"if {it.name} slips, these move:",
            True,
        )
            + loop_note(it);
    }
    if command == "ready" {
        rows = [[it.name, kind_of(it), time_text(it), who_text(it)] for it in ready()];
        return table(rows) or ["nothing open can start today"];
    }
    if command == "unowned" {
        it = find_item(ns.item);
        r = unowned(it);
        if r is None {
            return [f"everything open that {it.name} waits on has a lead"];
        }
        missing = "no lead" if isinstance(r.it, Task) else "no approver";
        return [f"{r.it.name}: {kind_of(r.it)}, {steps_text(r.steps)} back, open, {missing}"];
    }
    if command == "schedule" {
        return cmd_schedule(ns.slip);
    }
    if command == "list" {
        what: str = ns.what;
        if what == "items" {
            return list_items();
        }
        if what == "people" {
            return list_people();
        }
        if what == "teams" {
            return list_teams();
        }
        return list_holidays();
    }
    if command == "show" {
        what: str = ns.what;
        if what == "item" {
            return show_item(find_item(ns.name));
        }
        if what == "person" {
            return show_person(find_person(ns.name));
        }
        return show_team(find_team(ns.name));
    }
    raise PlanError(f"unknown command {command}");
}

impl main(argv: list[str]) -> int {
    found_problems = False;
    ns = build_parser().parse_args(argv);
    status = 0;
    try {
        for line in execute(ns) {
            print(line);
        }
        status = 1 if found_problems else 0;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        status = 1;
    }
    return status;
}

impl steps_text(n: int) -> str {
    return "1 step" if n == 1 else f"{n} steps";
}

impl show_reach(found: list[Reach], none_text: str, head: str, open_only: bool) -> list[str] {
    rows: list[list[str]] = [];
    for r in found {
        if open_only and is_done(r.it) {
            continue;
        }
        rows.append([steps_text(r.steps), r.it.name, kind_of(r.it), status_of(r.it)]);
    }
    if not rows {
        return [none_text];
    }
    return [head] + ["  " + line for line in table(rows)];
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl schedule_lines(s: Schedule) -> list[str] {
    p = project();
    first = s.cal.day(0);
    end = s.end_date();
    if end is None {
        return [f"{p.name}: everything is done; nothing left to schedule from {day_text(first)}"];
    }
    out = [
        f"{p.name}: starts {day_text(first)}, finishes {day_text(end)} ({s.finish} working "
        f"day{'' if s.finish == 1 else 's'})",
    ];
    rows: list[list[str]] = [["", "start", "finish", "item", "kind", "takes", "slack"]];
    for slot in s.slots {
        reached = slot.days == 0;
        rows.append([
            "*" if slot.critical() else "",
            "" if reached else day_text(s.start_date(slot)),
            day_text(s.finish_date(slot) if not reached else s.start_date(slot)),
            slot.it.name,
            kind_of(slot.it),
            "no time" if reached else days_text(slot.days),
            days_text(slot.slack()),
        ]);
    }
    out.extend(table(rows));
    out.append("* on the longest chain: no room to slip");
    return out;
}

impl cmd_schedule(slip: str | None) -> list[str] {
    base = make_schedule({});
    if slip is None {
        return schedule_lines(base);
    }
    (it, n) = parse_slip(slip);
    alt = make_schedule({it.name: n});
    out = [f"as if {it.name} took {days_text(n)} more:"] + schedule_lines(alt);
    old = base.end_date();
    new = alt.end_date();
    moved = alt.finish - base.finish;
    if old is None or new is None {
        return out;
    }
    if moved == 0 {
        out.append(
            f"the project still finishes {day_text(old)}: {it.name} has room to slip {days_text(n)}"
        );
    } else {
        out.append(
            f"the project finish moves {moved} working day{'' if moved == 1 else 's'} later, from "
            f"{day_text(old)} to {day_text(new)} ({(new - old).days} calendar days)",
        );
    }
    return out;
}

impl cmd_check(path: str, problems: list[str]) -> list[str] {
    out = list(problems);
    for names in find_loops() {
        out.append(f"loop: {loop_text(names)}");
    }
    if not out {
        return [f"{path}: no problems found"];
    }
    found_problems = True;
    return [f"{path}: {len(out)} problem{'' if len(out) == 1 else 's'}"] + [
        "  " + line
        for line in out
    ];
}

impl loop_note(it: Item) -> list[str] {
    names = loop_through(it);
    if not names {
        return [];
    }
    return [f"{it.name} is in a loop, so it waits for itself: {loop_text(names)}"];
}
