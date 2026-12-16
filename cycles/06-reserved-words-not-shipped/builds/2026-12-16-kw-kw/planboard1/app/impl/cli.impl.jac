impl commands -> list[Command] {
    return [
        Command(
            name="init",
            usage="planboard init PROJECT --start YYYY-MM-DD [--force]",
            summary="start an empty plan",
            details="Writes a new, empty plan for PROJECT, which starts on the given date.\n"
                "It refuses to replace a plan that is there already, unless --force is given.",
            valued=["--start"],
            flags=["--force"],
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="add",
            usage="planboard add person NAME\n"
                "       planboard add team NAME\n"
                "       planboard add task NAME --estimate DAYS\n"
                "       planboard add approval NAME --approver PERSON\n"
                "       planboard add milestone NAME",
            summary="add a person, a team or a work item",
            details="A task takes DAYS working days (a whole number, 1 or more).\n"
                "An approval always takes 1 working day and has exactly one approver.\n"
                "A milestone takes no time, has nobody on it, and is done as soon as\n"
                "everything it waits for is done.",
            valued=["--estimate", "--approver"],
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="join",
            usage="planboard join PERSON TEAM",
            summary="put a person in a team",
            details="A person can be in any number of teams.",
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="leave",
            usage="planboard leave PERSON TEAM",
            summary="take a person out of a team",
            details="The person stays in the plan, and in their other teams.",
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="done",
            usage="planboard done ITEM",
            summary="mark a task or an approval as done",
            details="A milestone cannot be marked: it is done when everything it waits for is done.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="reopen",
            usage="planboard reopen ITEM",
            summary="mark a task or an approval as open again",
            details="Undoes `planboard done ITEM`.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="list",
            usage="planboard list items|people|teams",
            summary="list the plan's items, people or teams",
            details="One a line, in the order they were added.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="show",
            usage="planboard show ITEM",
            summary="everything known about one item",
            details="Its kind, estimate and status, who is on it, what it waits for directly\n"
                "and what waits for it directly, each with its gap and reason.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="person",
            usage="planboard person NAME",
            summary="a person's teams and open items",
            details="Each open item is shown with the person's role on it: lead, helper or "
                "approver.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="team",
            usage="planboard team NAME",
            summary="a team's members and how many open items each leads",
            details="Members are listed in the order they joined.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="assign",
            usage="planboard assign PERSON ITEM --lead|--helper|--approver",
            summary="put a person on an item",
            details="A task has one lead at most and any number of helpers.\n"
                "An approval has exactly one approver: --approver replaces the one it has.\n"
                "Nobody is assigned to a milestone.",
            flags=["--lead", "--helper", "--approver"],
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="unassign",
            usage="planboard unassign PERSON ITEM",
            summary="take a person off a task",
            details="Removes them as lead or helper.",
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="wait",
            usage="planboard wait ITEM ON [--gap DAYS] [--reason TEXT]",
            summary="say that ITEM waits for ON",
            details="ITEM cannot start until ON is done, and then DAYS working days more (0 by "
                "default).\n"
                "The reason is free text, such as \"needs 2 days to cure\".\n"
                "A wait that would make a loop is refused, and the loop is named.\n"
                "Saying it again for the same two items changes its gap and reason.",
            valued=["--gap", "--reason"],
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="unwait",
            usage="planboard unwait ITEM ON",
            summary="say that ITEM no longer waits for ON",
            details="Removes the wait between the two items.",
            min_pos=2,
            max_pos=2,
        ),
        Command(
            name="blocked-by",
            usage="planboard blocked-by ITEM",
            summary="everything that has to finish before ITEM can start",
            details="However far back, nearest first, each with how many steps away it is.\n"
                "Each item is listed once, at its shortest distance.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="impact",
            usage="planboard impact ITEM",
            summary="everything that moves if ITEM slips",
            details="However far forward, nearest first, each with how many steps away it is.\n"
                "Each item is listed once, at its shortest distance.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="ready",
            usage="planboard ready",
            summary="the open items that could start today",
            details="An open item is ready when everything it waits for is done.",
        ),
        Command(
            name="unowned",
            usage="planboard unowned ITEM",
            summary="the nearest open item ITEM waits on that has no lead",
            details="Searches what ITEM waits for, directly or not, nearest first, and stops at\n"
                "the first open task with no lead (or approval with no approver).\n"
                "Milestones are passed through: nobody leads a milestone.",
            min_pos=1,
            max_pos=1,
        ),
        Command(
            name="holiday",
            usage="planboard holiday add|remove YYYY-MM-DD\n       planboard holiday list",
            summary="add, remove or list holidays",
            details="Working days are Monday to Friday, minus the plan's holidays.",
            min_pos=1,
            max_pos=2,
        ),
        Command(
            name="schedule",
            usage="planboard schedule [--if ITEM+DAYS]",
            summary="earliest start and finish of every open item, and the project finish",
            details="Items start on the project's start date or later, after what they wait for "
                "and\n"
                "its gap, on working days. Items marked * are on the longest chain: they have no\n"
                "room to slip. Slack is how many working days an item can slip without moving\n"
                "the finish.\n\n"
                "--if ITEM+DAYS schedules as if ITEM took DAYS more working days, and says how "
                "far\n"
                "the project finish moves.",
            valued=["--if"],
        ),
        Command(
            name="check",
            usage="planboard check",
            summary="report every problem in a plan file",
            details="For a plan edited by hand: loops, approvals with no approver or with an "
                "estimate,\n"
                "milestones with people or an estimate, tasks without a valid estimate, names\n"
                "that do not exist, names used twice, bad dates. Exits 1 if there is any problem.",
        ),
    ];
}

impl find_command(called: str) -> Command | None {
    for c in commands() {
        if c.name == called {
            return c;
        }
    }
    return None;
}

impl main_help -> list[str] {
    lines = [
        "planboard: a project plan, and the questions about its chains",
        "",
        "usage: planboard [--file PATH] COMMAND [ARGS]",
        "",
        "The plan is plan.json in the current folder, or the file given with --file.",
        "",
        "commands:",
    ];
    width = max([len(c.name) for c in commands()]);
    for c in commands() {
        lines.append(f"  {c.name.ljust(width)}  {c.summary}");
    }
    lines.extend([
        "",
        "`planboard COMMAND --help` explains a command.",
        "Exit status: 0 when it worked, 1 when the plan or a name is wrong,",
        "2 when the command line is wrong.",
    ]);
    return lines;
}

impl command_help(c: Command) -> list[str] {
    lines = [f"usage: {c.usage}", "", f"{c.summary[0].upper()}{c.summary[1:]}."];
    lines.extend(c.details.split("\n"));
    lines.extend(["", "Every command takes --file PATH to use a plan other than ./plan.json."]);
    return lines;
}

impl parse_args(c: Command, args: list[str]) -> Args {
    a = Args();
    i = 0;
    while i < len(args) {
        arg = args[i];
        if arg.startswith("--") {
            name = arg;
            value: str | None = None;
            if "=" in arg {
                (name, _, rest) = arg.partition("=");
                value = rest;
            }
            if name in c.valued {
                if value is None {
                    if i + 1 >= len(args) {
                        raise UsageError(f"{name} needs a value");
                    }
                    i += 1;
                    value = args[i];
                }
                if name in a.opts {
                    raise UsageError(f"{name} is given twice");
                }
                a.opts[name] = value;
            } elif name in c.flags {
                if value is not None {
                    raise UsageError(f"{name} takes no value");
                }
                if name not in a.flags {
                    a.flags.append(name);
                }
            } else {
                raise UsageError(f"`{c.name}` has no option {name}");
            }
        } else {
            a.pos.append(arg);
        }
        i += 1;
    }
    if len(a.pos) < c.min_pos {
        raise UsageError(f"`{c.name}` needs more arguments");
    }
    if len(a.pos) > c.max_pos {
        raise UsageError(
            f"`{c.name}` takes at most {c.max_pos} argument(s), and was given {len(a.pos)}"
        );
    }
    return a;
}

impl to_count(text: str, what: str) -> int {
    t = text.strip();
    if t == "" or not t.isdigit() {
        raise UsageError(f"{what} must be a whole number of days, 0 or more, not '{text}'");
    }
    return int(t);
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
    lines: list[str] = [];
    for row in rows {
        cells: list[str] = [];
        for (i, cell) in enumerate(row) {
            cells.append(cell if i == len(row) - 1 else cell.ljust(widths[i]));
        }
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl status_word(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl item_line(it: Item) -> list[str] {
    size = "";
    who = "";
    if isinstance(it, Task) {
        size = f"{it.estimate}d";
        lead = it.lead();
        if lead is not None {
            who = f"lead {lead.name}";
        } else {
            who = "no lead";
        }
        helpers = it.helpers();
        if helpers {
            who += ", helpers " + ", ".join([h.name for h in helpers]);
        }
    } elif isinstance(it, Approval) {
        size = "1d";
        ap = it.approver();
        who = f"approver {ap.name}" if ap is not None else "no approver";
    } else {
        size = "0d";
    }
    return [it.name, it.kind(), size, status_word(it), who];
}

impl run(argv: list[str]) -> Outcome {
    result = Outcome();
    path = "plan.json";
    rest: list[str] = [];
    wants_help = False;
    i = 0;
    while i < len(argv) {
        arg = argv[i];
        if arg == "--file" {
            if i + 1 >= len(argv) {
                result.err.append("planboard: --file needs a path");
                result.status = 2;
                return result;
            }
            path = argv[i + 1];
            i += 2;
            continue;
        }
        if arg.startswith("--file=") {
            path = arg[7:];
        } elif arg == "--help" or arg == "-h" {
            wants_help = True;
        } else {
            rest.append(arg);
        }
        i += 1;
    }
    if path == "" {
        result.err.append("planboard: --file needs a path");
        result.status = 2;
        return result;
    }
    if not rest {
        if wants_help {
            result.out = main_help();
            return result;
        }
        result.err = main_help();
        result.status = 2;
        return result;
    }
    if rest[0] == "help" {
        if len(rest) > 1 {
            hc = find_command(rest[1]);
            if hc is not None {
                result.out = command_help(hc);
                return result;
            }
        }
        result.out = main_help();
        return result;
    }
    c = find_command(rest[0]);
    if c is None {
        result.err.append(
            f"planboard: no command named '{rest[0]}'. `planboard --help` lists them."
        );
        result.status = 2;
        return result;
    }
    if wants_help {
        result.out = command_help(c);
        return result;
    }
    notes.clear();
    try {
        a = parse_args(c, rest[1:]);
        dispatch(c, a, path, result.out);
    } except UsageError as e {
        result.err.append(f"planboard {c.name}: {e}");
        result.err.append(f"usage: {c.usage}");
        result.status = 2;
    } except PlanError as e {
        result.err.append(f"planboard {c.name}: {e}");
        result.status = 1;
    } except Exception as e {
        result.err.append(
            f"planboard {c.name}: the plan could not be used: {type(e).__name__}: {e}"
        );
        result.status = 1;
    }
    result.err = list(notes) + result.err;
    return result;
}

impl dispatch(c: Command, a: Args, path: str, out: list[str]) {
    match c.name {
        case "init":
            cmd_init(a, path, out);
        case "add":
            cmd_add(a, path, out);
        case "join":
            cmd_join(a, path, out, True);
        case "leave":
            cmd_join(a, path, out, False);
        case "done":
            cmd_done(a, path, out, True);
        case "reopen":
            cmd_done(a, path, out, False);
        case "list":
            cmd_list(a, path, out);
        case "show":
            cmd_show(a, path, out);
        case "person":
            cmd_person(a, path, out);
        case "team":
            cmd_team(a, path, out);
        case "assign":
            cmd_assign(a, path, out);
        case "unassign":
            cmd_unassign(a, path, out);
        case "holiday":
            cmd_holiday(a, path, out);
        case "wait":
            cmd_wait(a, path, out);
        case "unwait":
            cmd_unwait(a, path, out);
        case "blocked-by":
            cmd_reach(a, path, out, True);
        case "impact":
            cmd_reach(a, path, out, False);
        case "ready":
            cmd_ready(a, path, out);
        case "unowned":
            cmd_unowned(a, path, out);
        case "schedule":
            cmd_schedule(a, path, out);
        case "check":
            cmd_check(a, path, out);
        case _:
            raise UsageError(f"`{c.name}` is not there yet");
    }
}

impl open_plan(path: str, changing: bool = False) -> Plan {
    doc = read_doc(path);
    found = problems(doc);
    if found {
        n = len(found);
        what = f"{n} problem{'s' if n != 1 else ''}";
        if changing {
            raise PlanError(
                f"{path} has {what}, so it is left as it is: `planboard check` lists them, and "
                f"they are fixed by editing the file",
            );
        }
        notes.append(f"planboard: warning: {path} has {what}: `planboard check` lists them");
    }
    return build(doc);
}

impl cmd_check(a: Args, path: str, out: list[str]) {
    doc: dict[str, any] = {};
    try {
        doc = read_doc(path);
    } except PlanError as e {
        out.append(f"{path}: 1 problem");
        out.append(f"  {e}");
        raise PlanError(f"{path} cannot be read as a plan");
    }
    found = problems(doc);
    if not found {
        out.append(f"{path}: no problems found");
        return;
    }
    n = len(found);
    out.append(f"{path}: {n} problem{'s' if n != 1 else ''}");
    for f in found {
        out.append(f"  {f}");
    }
    raise PlanError(f"{path} has {n} problem{'s' if n != 1 else ''}");
}

impl cmd_init(a: Args, path: str, out: list[str]) {
    if "--start" not in a.opts {
        raise UsageError("--start YYYY-MM-DD is needed");
    }
    start = a.opts["--start"];
    if parse_day(start) is None {
        raise UsageError(f"--start must be a date written YYYY-MM-DD, not '{start}'");
    }
    if os.path.exists(path) and "--force" not in a.flags {
        raise PlanError(f"there is a plan at {path} already: give --force to replace it");
    }
    plan = new_plan(a.pos[0], start);
    save(plan, path);
    out.append(f"started plan '{plan.project}' at {path}, starting {start}");
}

impl cmd_add(a: Args, path: str, out: list[str]) {
    what = a.pos[0];
    called = a.pos[1];
    if what not in ["person", "team", "task", "approval", "milestone"] {
        raise UsageError(f"cannot add a '{what}': add a person, team, task, approval or milestone");
    }
    if "--estimate" in a.opts and what != "task" {
        raise UsageError(
            f"only a task has an estimate"
                + (": an approval always takes 1 working day" if what == "approval" else "")
                + (": a milestone takes no time" if what == "milestone" else ""),
        );
    }
    if "--approver" in a.opts and what != "approval" {
        raise UsageError("only an approval has an approver");
    }
    estimate = 0;
    if what == "task" {
        if "--estimate" not in a.opts {
            raise UsageError("a task needs --estimate DAYS");
        }
        estimate = to_count(a.opts["--estimate"], "--estimate");
        if estimate < 1 {
            raise UsageError("--estimate must be 1 working day or more");
        }
    }
    if what == "approval" and "--approver" not in a.opts {
        raise UsageError("an approval needs --approver PERSON");
    }
    plan = open_plan(path, True);
    match what {
        case "person":
            plan.add_person(called);
            out.append(f"added person {called}");
        case "team":
            plan.add_team(called);
            out.append(f"added team {called}");
        case "task":
            plan.add_task(called, estimate);
            out.append(
                f"added task {called}, {estimate} working day{'s' if estimate != 1 else ''}"
            );
        case "approval":
            approver = a.opts["--approver"];
            plan.add_approval(called, approver);
            out.append(f"added approval {called}, approved by {approver}");
        case _:
            plan.add_milestone(called);
            out.append(f"added milestone {called}");
    }
    save(plan, path);
}

impl cmd_join(a: Args, path: str, out: list[str], joining: bool) {
    plan = open_plan(path, True);
    if joining {
        plan.join(a.pos[0], a.pos[1]);
        out.append(f"{a.pos[0]} is in team {a.pos[1]}");
    } else {
        plan.leave(a.pos[0], a.pos[1]);
        out.append(f"{a.pos[0]} has left team {a.pos[1]}");
    }
    save(plan, path);
}

impl cmd_done(a: Args, path: str, out: list[str], finishing: bool) {
    plan = open_plan(path, True);
    called = a.pos[0];
    if finishing {
        if plan.mark_done(called) {
            out.append(f"{called} is done");
        } else {
            out.append(f"{called} was done already");
        }
    } elif plan.reopen(called) {
        out.append(f"{called} is open again");
    } else {
        out.append(f"{called} was open already");
    }
    save(plan, path);
}

impl cmd_list(a: Args, path: str, out: list[str]) {
    what = a.pos[0];
    if what not in ["items", "people", "teams"] {
        raise UsageError(f"cannot list '{what}': list items, people or teams");
    }
    plan = open_plan(path);
    if what == "items" {
        rows = [item_line(it) for it in plan.items()];
        if not rows {
            out.append("no items");
        }
        out.extend(table(rows));
    } elif what == "people" {
        rows: list[list[str]] = [];
        for p in plan.people() {
            teams = [t.name for t in teams_of(p)];
            rows.append([p.name, "teams: " + (", ".join(teams) if teams else "none")]);
        }
        if not rows {
            out.append("no people");
        }
        out.extend(table(rows));
    } else {
        rows: list[list[str]] = [];
        for t in plan.teams() {
            members = [m.name for m in members_of(t)];
            rows.append([t.name, "members: " + (", ".join(members) if members else "none")]);
        }
        if not rows {
            out.append("no teams");
        }
        out.extend(table(rows));
    }
}

impl cmd_show(a: Args, path: str, out: list[str]) {
    plan = open_plan(path);
    it = plan.item(a.pos[0]);
    head = f"{it.name}: {it.kind()}";
    if isinstance(it, Task) {
        head += f", {it.estimate} working day{'s' if it.estimate != 1 else ''}";
    } elif isinstance(it, Approval) {
        head += ", 1 working day";
    } else {
        head += ", takes no time";
    }
    head += f", {status_word(it)}";
    out.append(head);
    if isinstance(it, Task) {
        lead = it.lead();
        out.append("lead: " + (lead.name if lead is not None else "none"));
        helpers = it.helpers();
        out.append("helpers: " + (", ".join([h.name for h in helpers]) if helpers else "none"));
    } elif isinstance(it, Approval) {
        ap = it.approver();
        out.append("approver: " + (ap.name if ap is not None else "none"));
    }
    ups = waits_of(it);
    out.append("waits for:" + ("" if ups else " nothing"));
    for w in ups {
        out.append("  " + wait_text(w.on, w));
    }
    downs = waits_on(it);
    out.append("waited on by:" + ("" if downs else " nothing"));
    for w in downs {
        out.append("  " + wait_text(w.waiter, w));
    }
}

impl wait_text(other: Item, w: Wait) -> str {
    text = f"{other.name} ({other.kind()}, {status_word(other)})";
    if w.gap > 0 {
        text += f", gap {w.gap} working day{'s' if w.gap != 1 else ''}";
    }
    if w.reason != "" {
        text += f", reason: {w.reason}";
    }
    return text;
}

impl cmd_person(a: Args, path: str, out: list[str]) {
    plan = open_plan(path);
    p = plan.person(a.pos[0]);
    out.append(p.name);
    teams = [t.name for t in teams_of(p)];
    out.append("teams: " + (", ".join(teams) if teams else "none"));
    rows: list[list[str]] = [];
    for it in plan.items() {
        if is_done(it) {
            continue;
        }
        role = "";
        if it.lead() == p {
            role = "lead";
        } elif p in it.helpers() {
            role = "helper";
        } elif isinstance(it, Approval) and it.approver() == p {
            role = "approver";
        }
        if role != "" {
            rows.append(["  " + it.name, it.kind(), role]);
        }
    }
    out.append("open items:" + ("" if rows else " none"));
    out.extend(table(rows));
}

impl cmd_team(a: Args, path: str, out: list[str]) {
    plan = open_plan(path);
    t = plan.team(a.pos[0]);
    out.append(t.name);
    members = members_of(t);
    out.append("members:" + ("" if members else " none"));
    rows: list[list[str]] = [];
    for m in members {
        n = len([it for it in items_led(m) if not is_done(it)]);
        rows.append(["  " + m.name, f"leads {n} open item{'s' if n != 1 else ''}"]);
    }
    out.extend(table(rows));
}

impl cmd_assign(a: Args, path: str, out: list[str]) {
    if len(a.flags) != 1 {
        raise UsageError("give exactly one of --lead, --helper or --approver");
    }
    role = a.flags[0][2:];
    plan = open_plan(path, True);
    plan.assign(a.pos[0], a.pos[1], role);
    out.append(f"{a.pos[0]} is {'the ' if role != 'helper' else 'a '}{role} on {a.pos[1]}");
    save(plan, path);
}

impl cmd_unassign(a: Args, path: str, out: list[str]) {
    plan = open_plan(path, True);
    plan.unassign(a.pos[0], a.pos[1]);
    out.append(f"{a.pos[0]} is no longer on {a.pos[1]}");
    save(plan, path);
}

impl cmd_holiday(a: Args, path: str, out: list[str]) {
    what = a.pos[0];
    if what == "list" {
        if len(a.pos) != 1 {
            raise UsageError("`holiday list` takes no date");
        }
        plan = open_plan(path);
        if not plan.holidays {
            out.append("no holidays");
        }
        for h in plan.holidays {
            d = parse_day(h);
            out.append(f"{h} {d.strftime('%A') if d is not None else ''}".rstrip());
        }
        return;
    }
    if what not in ["add", "remove"] {
        raise UsageError(f"`holiday {what}` is not a command: use add, remove or list");
    }
    if len(a.pos) != 2 {
        raise UsageError(f"`holiday {what}` needs a date");
    }
    day = a.pos[1];
    if parse_day(day) is None {
        raise UsageError(f"a holiday is a date written YYYY-MM-DD, not '{day}'");
    }
    plan = open_plan(path, True);
    if what == "add" {
        if plan.add_holiday(day) {
            out.append(f"{day} is a holiday");
        } else {
            out.append(f"{day} was a holiday already");
        }
    } elif plan.remove_holiday(day) {
        out.append(f"{day} is no longer a holiday");
    } else {
        raise PlanError(f"{day} is not one of the plan's holidays");
    }
    save(plan, path);
}

impl cmd_wait(a: Args, path: str, out: list[str]) {
    gap = to_count(a.opts.get("--gap", "0"), "--gap");
    reason = a.opts.get("--reason", "").strip();
    plan = open_plan(path, True);
    waiter = plan.item(a.pos[0]);
    on = plan.item(a.pos[1]);
    made = add_wait(waiter, on, gap, reason);
    text = f"{waiter.name} waits for {on.name}";
    if gap > 0 {
        text += f", then {gap} working day{'s' if gap != 1 else ''} more";
    }
    if reason != "" {
        text += f" ({reason})";
    }
    out.append(text if made else text + ": changed the wait there was");
    save(plan, path);
}

impl cmd_unwait(a: Args, path: str, out: list[str]) {
    plan = open_plan(path, True);
    waiter = plan.item(a.pos[0]);
    on = plan.item(a.pos[1]);
    if not unlink_wait(waiter, on) {
        raise PlanError(f"'{waiter.name}' does not wait for '{on.name}'");
    }
    out.append(f"{waiter.name} no longer waits for {on.name}");
    save(plan, path);
}

impl cmd_reach(a: Args, path: str, out: list[str], upstream: bool) {
    plan = open_plan(path);
    it = plan.item(a.pos[0]);
    found = blocked_by(it) if upstream else impact(it);
    n = len(found);
    s = "" if n == 1 else "s";
    if upstream {
        if n == 0 {
            out.append(f"{it.name} waits for nothing");
            return;
        }
        out.append(f"{n} item{s} must finish before {it.name} can start, nearest first:");
    } else {
        if n == 0 {
            out.append(f"nothing waits for {it.name}: nothing else moves if it slips");
            return;
        }
        out.append(f"{n} item{s} move if {it.name} slips, nearest first:");
    }
    rows: list[list[str]] = [];
    for r in found {
        rows.append([
            f"  {r.steps} step{'s' if r.steps != 1 else ''}",
            r.it.name,
            r.it.kind(),
            status_word(r.it),
        ]);
    }
    out.extend(table(rows));
}

impl cmd_ready(a: Args, path: str, out: list[str]) {
    plan = open_plan(path);
    found = ready(plan);
    if not found {
        out.append("nothing is ready to start");
        return;
    }
    out.extend(table([item_line(it) for it in found]));
}

impl cmd_unowned(a: Args, path: str, out: list[str]) {
    plan = open_plan(path);
    it = plan.item(a.pos[0]);
    r = unowned(it);
    if r is None {
        out.append(f"every open item {it.name} waits on has a lead");
        return;
    }
    what = "an approval with no approver"
        if isinstance(r.it, Approval)
        else "an open task with no lead";
    out.append(
        f"{r.it.name}: {what}, {r.steps} step{'s' if r.steps != 1 else ''} back from {it.name}"
    );
}

impl schedule_lines(plan: Plan, sched: Schedule) -> list[str] {
    lines: list[str] = [];
    start = sched.calendar.day(0);
    end = sched.project_finish();
    if end is None {
        lines.append(f"{plan.project}: every item is done");
        return lines;
    }
    lines.append(
        f"{plan.project}: starts {day_text(start)}, finishes {day_text(end)}, {sched.finish} "
        f"working day{'s' if sched.finish != 1 else ''}",
    );
    rows: list[list[str]] = [["", "item", "kind", "days", "start", "finish", "slack"]];
    for s in sorted(
        sched.slots, key=lambda (x: Slot) -> int { x.early_start * 100000 + x.early_finish }
    ) {
        rows.append([
            "*" if s.critical() else "",
            s.it.name,
            s.it.kind(),
            str(s.duration),
            day_text(sched.start_date(s)),
            day_text(sched.finish_date(s)),
            str(s.slack()),
        ]);
    }
    lines.extend(table(rows));
    lines.append(
        "* on the longest chain: no room to slip. slack: working days an item can slip without "
        "moving the finish.",
    );
    return lines;
}

impl cmd_schedule(a: Args, path: str, out: list[str]) {
    extra_item = "";
    extra_days = 0;
    if "--if" in a.opts {
        spec = a.opts["--if"];
        (name, plus, days) = spec.rpartition("+");
        if plus == "" or name == "" or not days.isdigit() {
            raise UsageError(f"--if takes ITEM+DAYS, such as build+3, not '{spec}'");
        }
        extra_item = name;
        extra_days = int(days);
    }
    plan = open_plan(path);
    if extra_item == "" {
        out.extend(schedule_lines(plan, make_schedule(plan)));
        return;
    }
    base = make_schedule(plan);
    changed = make_schedule(plan, extra_item, extra_days);
    out.append(
        f"as if {extra_item} took {extra_days} more working day{'s' if extra_days != 1 else ''}:"
    );
    out.extend(schedule_lines(plan, changed));
    before = base.project_finish();
    after = changed.project_finish();
    moved = changed.finish - base.finish;
    if before is None or after is None {
        return;
    }
    if moved == 0 {
        out.append(f"the project finish does not move: still {day_text(after)}");
    } else {
        cal = (after - before).days;
        out.append(
            f"the project finish moves {moved} working day{'s' if moved != 1 else ''} later ({cal} "
            f"calendar day{'s' if cal != 1 else ''}): {day_text(before)} -> {day_text(after)}",
        );
    }
}
