impl positive_int(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"{n} is not 1 or more");
    }
    return n;
}

impl count_int(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"{n} is not 0 or more");
    }
    return n;
}

impl date_arg(text: str) -> str {
    if not is_date(text) {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date written YYYY-MM-DD");
    }
    return text;
}

impl build_parser -> argparse.ArgumentParser {
    raw = argparse.RawDescriptionHelpFormatter;
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        metavar="PATH",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    parser = argparse.ArgumentParser(
        prog="planboard",
        formatter_class=raw,
        description="Keep a project plan in one JSON file and ask it questions: what holds an item "
            "up,\n"
            "what slips when an item slips, and when the whole plan can finish.",
        epilog="Exit status: 0 when the command worked, 1 when the plan or a name is wrong,\n"
            "2 when the command line is wrong.\n\n"
            "`planboard COMMAND --help` explains one command.\n\n"
            "A first plan:\n"
            "  planboard init Apollo 2027-01-04\n"
            "  planboard add-person ann\n"
            "  planboard add-task design --estimate 3\n"
            "  planboard add-task build --estimate 5\n"
            "  planboard wait build design --gap 1 --reason \"review the design\"\n"
            "  planboard schedule",
    );
    parser.add_argument(
        "--file",
        metavar="PATH",
        default="plan.json",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = parser.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;

    def cmd(name: str, short: str, long: str) -> argparse.ArgumentParser {
        return sub.add_parser(
            name, help=short, description=long, parents=[common], formatter_class=raw
        );
    }

    p = cmd(
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date.\n"
        "Refuses to replace a plan that is there unless --force is given.",
    );
    p.add_argument("name", help="the project's name");
    p.add_argument("start", type=date_arg, help="the first day of the project, YYYY-MM-DD");
    p.add_argument("--force", action="store_true", help="replace a plan that is there");

    p = cmd("add-person", "add a person", "Add a person to the plan.");
    p.add_argument("name", help="the person's name");

    p = cmd(
        "add-team",
        "add a team",
        "Add a team to the plan. `planboard join PERSON TEAM` puts people in it.",
    );
    p.add_argument("name", help="the team's name");

    p = cmd(
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    p.add_argument("person", help="the person");
    p.add_argument("team", help="the team");

    p = cmd("leave", "take a person out of a team", "Take a person out of a team.");
    p.add_argument("person", help="the person");
    p.add_argument("team", help="the team");

    p = cmd(
        "add-task",
        "add a task",
        "Add a task: work that takes an estimate of working days.\n"
        "People are put on it with `planboard assign`.",
    );
    p.add_argument("name", help="the task's name");
    p.add_argument(
        "--estimate",
        required=True,
        type=positive_int,
        metavar="DAYS",
        help="working days it takes, 1 or more",
    );

    p = cmd(
        "add-approval",
        "add an approval",
        "Add an approval: it always takes 1 working day, has exactly one approver\n"
        "and has no estimate.",
    );
    p.add_argument("name", help="the approval's name");
    p.add_argument(
        "--approver", required=True, metavar="PERSON", help="the one person who approves it"
    );

    p = cmd(
        "add-milestone",
        "add a milestone",
        "Add a milestone: it takes no time, has nobody assigned, and is done as soon as\n"
        "everything it waits for is done.",
    );
    p.add_argument("name", help="the milestone's name");

    p = cmd(
        "add-holiday",
        "add a day off",
        "Add a holiday: a day that is not a working day. Working days are Monday to\n"
        "Friday, minus the holidays.",
    );
    p.add_argument("date", type=date_arg, help="the day, YYYY-MM-DD");

    p = cmd(
        "done",
        "mark a task or approval done",
        "Mark a task or an approval done. A milestone cannot be marked: it is done as\n"
        "soon as everything it waits for is done.",
    );
    p.add_argument("item", help="the task or approval");

    p = cmd(
        "reopen",
        "mark a task or approval not done",
        "Mark a task or an approval as not done again.",
    );
    p.add_argument("item", help="the task or approval");

    p = cmd(
        "items",
        "list the work items",
        "List the work items, one a line: name, kind, working days, status and who is on it.",
    );
    p.add_argument("--open", action="store_true", help="only the items that are not done");

    cmd("people", "list the people", "List the people, one a line, with their teams.");

    cmd("teams", "list the teams", "List the teams, one a line, with their members.");

    p = cmd(
        "show",
        "show one item",
        "Show one item: its kind, estimate and status, who is on it, what it waits for\n"
        "directly and what waits for it directly, each with its gap and reason.",
    );
    p.add_argument("item", help="the item");

    p = cmd(
        "person",
        "show one person",
        "Show one person: their teams, and their open items with their role on each.",
    );
    p.add_argument("name", help="the person");

    p = cmd(
        "team",
        "show one team",
        "Show one team: its members, and how many open items each one leads.",
    );
    p.add_argument("name", help="the team");

    p = cmd(
        "assign",
        "put a person on an item",
        "Put a person on an item. A task has at most one lead and any number of helpers;\n"
        "an approval has exactly one approver (--approver replaces the one it has);\n"
        "a milestone has nobody.",
    );
    p.add_argument("item", help="the task or approval");
    p.add_argument("person", help="the person");
    role = p.add_mutually_exclusive_group(required=True);
    role.add_argument(
        "--lead", dest="role", action="store_const", const="lead", help="as the task's lead"
    );
    role.add_argument(
        "--helper",
        dest="role",
        action="store_const",
        const="helper",
        help="as a helper on the task",
    );
    role.add_argument(
        "--approver",
        dest="role",
        action="store_const",
        const="approver",
        help="as the approval's approver",
    );

    p = cmd(
        "unassign",
        "take a person off an item",
        "Take a person off an item, whatever their role on it.",
    );
    p.add_argument("item", help="the item");
    p.add_argument("person", help="the person");

    p = cmd(
        "wait",
        "say that one item waits for another",
        "Say that ITEM waits for ON: ITEM cannot start until ON is done, and then not\n"
        "before GAP more working days. Saying it again changes the gap or the reason that is "
        "given.\n"
        "A wait that would make a loop is refused, and the loop is named.\n\n"
        "Example:\n"
        "  planboard wait paint plaster --gap 2 --reason \"needs 2 days to cure\"",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("on", help="the item it waits for");
    p.add_argument(
        "--gap",
        type=count_int,
        default=None,
        metavar="DAYS",
        help="working days between ON finishing and ITEM starting (default 0)",
    );
    p.add_argument("--reason", default=None, help="why it waits, in a few words");

    p = cmd(
        "unwait",
        "say that one item no longer waits for another",
        "Take away the wait of ITEM for ON.",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("on", help="the item it waits for");

    p = cmd(
        "blocked-by",
        "everything that has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back,\n"
        "nearest first, each with how many steps away it is and whether it is done.\n"
        "An item reached by several paths is listed once, at its nearest.",
    );
    p.add_argument("item", help="the item");

    p = cmd(
        "impact",
        "everything that moves if an item slips",
        "List every open item that moves if ITEM slips, however far forward, nearest\n"
        "first, each with how many steps away it is. An item reached by several paths\n"
        "is listed once. `planboard schedule --if ITEM+N` says by how much each moves.",
    );
    p.add_argument("item", help="the item");

    cmd(
        "ready",
        "the open items that could start today",
        "List the open items that could start today: everything they wait for is done.",
    );

    p = cmd(
        "unowned",
        "the nearest item an item waits on that has no owner",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has\n"
        "no lead (for an approval: no approver). The search stops at the first one.\n"
        "Milestones are passed through: nobody is ever assigned to one.",
    );
    p.add_argument("item", help="the item");

    p = cmd(
        "schedule",
        "the earliest dates of every open item, and the finish",
        "Give the earliest start and finish date of every open item, from the project\n"
        "start date, the estimates (an approval takes 1 working day, a milestone none),\n"
        "the gaps and the working days (Monday to Friday, minus the holidays), and the\n"
        "date the project finishes. Items marked * are on the longest chain: they have\n"
        "no room to slip. Slack is how many working days an item can slip before the\n"
        "finish moves. Done items are finished and hold nothing up.\n\n"
        "With --if ITEM+N: the same, as if ITEM took N more working days, with how far\n"
        "each item and the project finish move.\n\n"
        "Example:\n"
        "  planboard schedule --if design+3",
    );
    p.add_argument(
        "--if",
        dest="slip",
        type=slip_arg,
        default=None,
        metavar="ITEM+N",
        help="as if ITEM took N more working days",
    );

    cmd(
        "check",
        "report every problem in a plan file",
        "Read a plan file, for instance one edited by hand, and report every problem,\n"
        "one a line: loops of waits (each named), approvals with no approver or with an\n"
        "estimate, milestones with people on them, names that do not exist, duplicate\n"
        "names and values of the wrong kind. Exit status 0 when there is none, 1 when\n"
        "there is any.",
    );

    return parser;
}

impl table(rows: list[list[str]], indent: str = "") -> list[str] {
    if not rows {
        return [];
    }
    widths: list[int] = [];
    for row in rows {
        for (i, cell) in enumerate(row) {
            if i < len(widths) {
                widths[i] = max(widths[i], len(cell));
            } else {
                widths.append(len(cell));
            }
        }
    }
    lines: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[i]) for (i, cell) in enumerate(row)];
        lines.append((indent + "  ".join(cells)).rstrip());
    }
    return lines;
}

impl say(lines: list[str]) {
    for line in lines {
        print(line);
    }
}

impl days_text(n: int) -> str {
    return f"{n} working day{'' if n == 1 else 's'}";
}

impl status_text(it: Item, state: dict[str, bool]) -> str {
    return "done" if state.get(it.name, False) else "open";
}

impl who_text(it: Item) -> str {
    if isinstance(it, Approval) {
        approvers = approvers_of(it);
        return f"approver {approvers[0].name}" if approvers else "no approver";
    }
    if isinstance(it, Milestone) {
        return "";
    }
    lead = lead_of(it);
    parts = [f"lead {lead.name}" if lead is not None else "no lead"];
    helpers = [p.name for p in helpers_of(it)];
    if helpers {
        parts.append(f"helpers {', '.join(helpers)}");
    }
    return ", ".join(parts);
}

impl describe(it: Item, state: dict[str, bool]) -> str {
    if isinstance(it, Task) {
        size = days_text(it.estimate if it.estimate is not None else 0);
    } elif isinstance(it, Approval) {
        size = days_text(1);
    } else {
        size = "no time";
    }
    return f"{kind_of(it)}, {size}, {status_text(it, state)}";
}

impl wait_rows(edges: list[WaitsFor], forward: bool, state: dict[str, bool]) -> list[list[str]] {
    rows: list[list[str]] = [];
    for e in edges {
        other = wait_target(e) if forward else wait_source(e);
        row = [other.name, kind_of(other), status_text(other, state), f"gap {e.gap}"];
        if e.reason {
            row.append(e.reason);
        }
        rows.append(row);
    }
    return rows;
}

impl cmd_init(args: any, path: str) -> int {
    force: bool = args.force;
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} is there already; use --force to replace it");
    }
    name: str = args.name;
    if not name.strip() {
        raise PlanError("a project needs a name");
    }
    start: str = args.start;
    new_plan(name, start);
    save_plan(path);
    print(f"Started plan '{name}' in {path}, starting {start}.");
    return 0;
}

impl cmd_add(args: any, path: str) -> int {
    command: str = args.command;
    open_plan(path);
    if command == "add-person" {
        name: str = args.name;
        add_person(name);
        print(f"Added person {name}.");
    } elif command == "add-team" {
        name: str = args.name;
        add_team(name);
        print(f"Added team {name}.");
    } elif command == "add-task" {
        name: str = args.name;
        estimate: int = args.estimate;
        add_item("task", name, estimate, None);
        print(f"Added task {name}, {days_text(estimate)}.");
    } elif command == "add-approval" {
        name: str = args.name;
        approver: str = args.approver;
        add_item("approval", name, None, approver);
        print(f"Added approval {name}, approved by {approver}.");
    } elif command == "add-milestone" {
        name: str = args.name;
        add_item("milestone", name, None, None);
        print(f"Added milestone {name}.");
    } else {
        day: str = args.date;
        if add_holiday(day) {
            print(f"Added holiday {day}.");
        } else {
            print(f"{day} is a holiday already.");
        }
    }
    save_plan(path);
    return 0;
}

impl cmd_join(args: any, path: str) -> int {
    open_plan(path);
    who: str = args.person;
    called: str = args.team;
    command: str = args.command;
    if command == "join" {
        if join_team(who, called) {
            print(f"{who} is now in team {called}.");
        } else {
            print(f"{who} is in team {called} already.");
        }
    } elif leave_team(who, called) {
        print(f"{who} has left team {called}.");
    } else {
        print(f"{who} is not in team {called}.");
    }
    save_plan(path);
    return 0;
}

impl cmd_done(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.item;
    command: str = args.command;
    finished = command == "done";
    it = set_done(called, finished);
    save_plan(path);
    if not finished {
        print(f"{called} is open again.");
        return 0;
    }
    print(f"{called} is done.");
    state = done_map();
    still = [wait_target(e).name for e in waits_of(it) if not state[wait_target(e).name]];
    if still {
        print(f"Note: it waits for items that are still open: {', '.join(still)}.");
    }
    return 0;
}

impl cmd_items(args: any, path: str) -> int {
    open_plan(path);
    only_open: bool = args.open;
    state = done_map();
    rows: list[list[str]] = [];
    for it in items() {
        if only_open and state[it.name] {
            continue;
        }
        if isinstance(it, Task) {
            size = f"{it.estimate}d";
        } elif isinstance(it, Approval) {
            size = "1d";
        } else {
            size = "0d";
        }
        rows.append([it.name, kind_of(it), size, status_text(it, state), who_text(it)]);
    }
    if not rows {
        print("No open items." if only_open else "No items yet.");
        return 0;
    }
    say(table(rows));
    return 0;
}

impl cmd_people(args: any, path: str) -> int {
    open_plan(path);
    rows: list[list[str]] = [];
    for p in people() {
        in_teams = [t.name for t in teams_of(p)];
        rows.append([p.name, f"teams: {', '.join(in_teams)}" if in_teams else "no team"]);
    }
    if not rows {
        print("No people yet.");
        return 0;
    }
    say(table(rows));
    return 0;
}

impl cmd_teams(args: any, path: str) -> int {
    open_plan(path);
    rows: list[list[str]] = [];
    for t in teams() {
        members = [p.name for p in members_of(t)];
        rows.append([t.name, f"members: {', '.join(members)}" if members else "no members"]);
    }
    if not rows {
        print("No teams yet.");
        return 0;
    }
    say(table(rows));
    return 0;
}

impl cmd_show(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.item;
    it = item(called);
    state = done_map();
    print(f"{it.name}: {describe(it, state)}");
    if isinstance(it, Approval) {
        approvers = [p.name for p in approvers_of(it)];
        print(f"approver: {names_text(approvers)}");
    } elif isinstance(it, Task) {
        lead = lead_of(it);
        print(f"lead: {lead.name if lead is not None else 'nobody'}");
        print(f"helpers: {names_text([p.name for p in helpers_of(it)])}");
    } else {
        print("people: none (a milestone has nobody assigned)");
    }
    ups = wait_rows(waits_of(it), True, state);
    if ups {
        print("waits for:");
        say(table(ups, "  "));
    } else {
        print("waits for: nothing");
    }
    downs = wait_rows(waiters_of(it), False, state);
    if downs {
        print("waited on by:");
        say(table(downs, "  "));
    } else {
        print("waited on by: nothing");
    }
    return 0;
}

impl cmd_person(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.name;
    p = person(called);
    state = done_map();
    print(p.name);
    in_teams = [t.name for t in teams_of(p)];
    print(f"teams: {', '.join(in_teams) if in_teams else 'none'}");
    rows: list[list[str]] = [];
    for it in items() {
        if state[it.name] {
            continue;
        }
        role = "";
        if p in [it <-:Leads:<-] {
            role = "lead";
        } elif p in helpers_of(it) {
            role = "helper";
        } elif p in approvers_of(it) {
            role = "approver";
        }
        if role {
            rows.append([it.name, kind_of(it), role]);
        }
    }
    if rows {
        print("open items:");
        say(table(rows, "  "));
    } else {
        print("open items: none");
    }
    return 0;
}

impl cmd_team(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.name;
    t = team(called);
    state = done_map();
    print(t.name);
    rows: list[list[str]] = [];
    for p in members_of(t) {
        leads = len([it for it in [p ->:Leads:->] if not state[it.name]]);
        rows.append([p.name, f"leads {leads} open item{'' if leads == 1 else 's'}"]);
    }
    if rows {
        print("members:");
        say(table(rows, "  "));
    } else {
        print("members: none");
    }
    return 0;
}

impl cmd_assign(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.item;
    who: str = args.person;
    command: str = args.command;
    if command == "assign" {
        role: str = args.role;
        print(assign(called, who, role) + ".");
    } elif unassign(called, who) {
        print(f"{who} is off {called}.");
    } else {
        print(f"{who} is not on {called}.");
    }
    save_plan(path);
    return 0;
}

impl cmd_wait(args: any, path: str) -> int {
    open_plan(path);
    waiter: str = args.item;
    on: str = args.on;
    command: str = args.command;
    if command == "unwait" {
        if remove_wait(waiter, on) {
            print(f"{waiter} no longer waits for {on}.");
        } else {
            print(f"{waiter} does not wait for {on}.");
        }
        save_plan(path);
        return 0;
    }
    gap: int | None = args.gap;
    reason: str | None = args.reason;
    had = item(on) in [wait_target(e) for e in waits_of(item(waiter))];
    e = add_wait(waiter, on, gap, reason);
    save_plan(path);
    detail = f", gap {days_text(e.gap)}" if e.gap else ", no gap";
    if e.reason {
        detail += f" ({e.reason})";
    }
    print(f"{waiter} waits for {on}{detail}{' (updated)' if had else ''}.");
    return 0;
}

impl step_rows(found: list[Step], state: dict[str, bool]) -> list[list[str]] {
    return [
        [
            f"{s.steps} step{'' if s.steps == 1 else 's'}",
            s.it.name,
            kind_of(s.it),
            status_text(s.it, state),
        ]
        for s in found
    ];
}

impl cmd_chain(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.item;
    command: str = args.command;
    state = done_map();
    if command == "blocked-by" {
        found = blocked_by(called);
        if not found {
            print(f"{called} waits for nothing.");
            return 0;
        }
        print(
            f"{called} waits for {len(found)} item{'' if len(found) == 1 else 's'}, nearest first:"
        );
    } else {
        found = impact(called);
        if not found {
            print(f"Nothing moves if {called} slips.");
            return 0;
        }
        print(
            f"If {called} slips, {len(found)} open item{'' if len(found) == 1 else 's'} move, "
            f"nearest first:",
        );
    }
    say(table(step_rows(found, state), "  "));
    return 0;
}

impl cmd_ready(args: any, path: str) -> int {
    open_plan(path);
    found = ready();
    if not found {
        print("Nothing is ready to start.");
        return 0;
    }
    say(table([[it.name, kind_of(it), who_text(it)] for it in found]));
    return 0;
}

impl cmd_unowned(args: any, path: str) -> int {
    open_plan(path);
    called: str = args.item;
    item(called);
    hit = unowned(called);
    if hit is None {
        print(f"Every open item {called} waits on has an owner.");
        return 0;
    }
    what = "approver" if isinstance(hit.it, Approval) else "lead";
    print(
        f"{hit.it.name} ({kind_of(hit.it)}, {hit.steps} step{'' if hit.steps == 1 else 's'} back) "
        f"is open and has no {what}.",
    );
    return 0;
}

impl slip_arg(text: str) -> tuple[str, int] {
    (called, plus, more) = text.rpartition("+");
    if not plus or not called or not more.isdigit() {
        raise argparse.ArgumentTypeError(
            f"'{text}' is not ITEM+N, an item and a whole number of working days"
        );
    }
    return (called, int(more));
}

impl day_text(d: date | None) -> str {
    if d is None {
        return "-";
    }
    names = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return f"{names[d.weekday()]} {d.isoformat()}";
}

impl schedule_rows(plan: Schedule, base: Schedule | None) -> list[list[str]] {
    head = ["", "item", "kind", "days", "start", "finish", "slack"];
    if base is not None {
        head.append("moves");
    }
    rows = [head];
    for s in plan.slots {
        row = [
            "*" if s.critical() else "",
            s.it.name,
            kind_of(s.it),
            str(s.length),
            day_text(plan.start_day(s)),
            day_text(plan.finish_day(s)),
            str(s.slack()),
        ];
        if base is not None {
            old = base.slot(s.it.name);
            moved = s.early_finish - old.early_finish if old is not None else 0;
            row.append(f"+{moved}" if moved > 0 else ("" if moved == 0 else str(moved)));
        }
        rows.append(row);
    }
    return rows;
}

impl cmd_schedule(args: any, path: str) -> int {
    open_plan(path);
    proj = project();
    slip: tuple[str, int] | None = args.slip;
    base = make_schedule({});
    if slip is None {
        if not base.slots {
            print(f"{proj.name}: every item is done.");
            return 0;
        }
        print(
            f"{proj.name} starts {day_text(base.calendar.day(0))} and can finish "
            f"{day_text(base.end_day())}, {days_text(base.finish)} from the start.",
        );
        say(table(schedule_rows(base, None)));
        print("* on the longest chain: no room to slip");
        return 0;
    }
    (called, more) = slip;
    it = item(called);
    if done_map()[it.name] {
        raise PlanError(f"'{called}' is done, so it cannot slip");
    }
    after = make_schedule({called: more});
    print(f"{proj.name}, as if {called} took {days_text(more)} more:");
    say(table(schedule_rows(after, base)));
    print("* on the longest chain: no room to slip");
    moved = after.finish - base.finish;
    if moved == 0 {
        print(
            f"The project finish does not move: {day_text(base.end_day())}. The slip fits in the "
            f"slack of {called}.",
        );
    } else {
        print(
            f"The project finish moves from {day_text(base.end_day())} to "
            f"{day_text(after.end_day())}: {days_text(moved)} later.",
        );
    }
    return 0;
}

impl cmd_check(args: any, path: str) -> int {
    problems = load_text(read_text(path));
    if not problems {
        print(f"{path}: no problems.");
        return 0;
    }
    for p in problems {
        print(p.text);
    }
    print(f"{path}: {len(problems)} problem{'' if len(problems) == 1 else 's'}.");
    return 1;
}

impl dispatch(command: str, args: any, path: str) -> int {
    if command == "check" {
        return cmd_check(args, path);
    }
    if command == "schedule" {
        return cmd_schedule(args, path);
    }
    if command in ["blocked-by", "impact"] {
        return cmd_chain(args, path);
    }
    if command == "ready" {
        return cmd_ready(args, path);
    }
    if command == "unowned" {
        return cmd_unowned(args, path);
    }
    if command == "init" {
        return cmd_init(args, path);
    }
    if command.startswith("add-") {
        return cmd_add(args, path);
    }
    if command in ["join", "leave"] {
        return cmd_join(args, path);
    }
    if command in ["done", "reopen"] {
        return cmd_done(args, path);
    }
    if command == "items" {
        return cmd_items(args, path);
    }
    if command == "people" {
        return cmd_people(args, path);
    }
    if command == "teams" {
        return cmd_teams(args, path);
    }
    if command == "show" {
        return cmd_show(args, path);
    }
    if command == "person" {
        return cmd_person(args, path);
    }
    if command == "team" {
        return cmd_team(args, path);
    }
    if command in ["assign", "unassign"] {
        return cmd_assign(args, path);
    }
    if command in ["wait", "unwait"] {
        return cmd_wait(args, path);
    }
    print(f"planboard: error: unknown command '{command}'", file=sys.stderr);
    return 2;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        if code is None {
            return 0;
        }
        if isinstance(code, int) {
            return code;
        }
        return 2;
    }
    path: str = args.file;
    command: str = args.command;
    try {
        return dispatch(command, args, path);
    } except PlanError as e {
        print(f"planboard: error: {e}", file=sys.stderr);
        return 1;
    }
}
