impl Out.say(text: str) {
    self.lines.append(text);
}

impl Out.warn(text: str) {
    self.errors.append(text);
}

impl Args.option(called: str) -> str | None {
    return self.opts.get(called);
}

impl Args.has_flag(called: str) -> bool {
    return called in self.flags;
}

impl commands -> list[Command] {
    return [
        Command(
            section="The plan",
            name="init",
            args="PROJECT [--start DATE]",
            summary="start an empty plan for PROJECT",
            details="Writes a new plan file with no items, people or teams. DATE is the day the "
                "project starts, as YYYY-MM-DD; it is today when left out. Refuses to overwrite a "
                "plan that is there already.",
            positionals=1,
            options=["--start"],
        ),
        Command(
            section="The plan",
            name="add-task",
            args="NAME --estimate DAYS [--lead PERSON]",
            summary="add a task that takes DAYS working days",
            details="A task is work with an estimate in working days (a whole number, at least 1). "
                "It can have one lead and any number of helpers; --lead names its lead now.",
            positionals=1,
            options=["--estimate", "--lead"],
        ),
        Command(
            section="The plan",
            name="add-approval",
            args="NAME --approver PERSON",
            summary="add an approval, signed off by PERSON",
            details="An approval always takes 1 working day, has exactly one approver and no "
                "estimate.",
            positionals=1,
            options=["--approver"],
        ),
        Command(
            section="The plan",
            name="add-milestone",
            args="NAME",
            summary="add a milestone",
            details="A milestone takes no time and has nobody assigned. It counts as done as soon "
                "as everything it waits for is done, and is never marked done by hand.",
            positionals=1,
        ),
        Command(
            section="The plan",
            name="add-person",
            args="NAME",
            summary="add a person",
            positionals=1,
        ),
        Command(
            section="The plan",
            name="add-team",
            args="NAME",
            summary="add a team",
            details="'planboard join PERSON TEAM' puts people in it.",
            positionals=1,
        ),
        Command(
            section="The plan",
            name="add-holiday",
            args="DATE",
            summary="make DATE a day nobody works",
            details="Working days are Monday to Friday, minus the holidays. DATE is YYYY-MM-DD.",
            positionals=1,
        ),
        Command(
            section="The plan",
            name="join",
            args="PERSON TEAM",
            summary="put PERSON in TEAM",
            details="A person can be in several teams.",
            positionals=2,
        ),
        Command(
            section="The plan",
            name="done",
            args="ITEM",
            summary="mark a task or an approval done",
            details="A milestone cannot be marked: it is done as soon as everything it waits for "
                "is done.",
            positionals=1,
        ),
        Command(
            section="The plan",
            name="items",
            args="",
            summary="list the items",
            details="One item a line: its name, kind, working days, whether it is open or done, "
                "and who leads or approves it.",
        ),
        Command(
            section="The plan", name="people", args="", summary="list the people, with their teams"
        ),
        Command(
            section="The plan", name="teams", args="", summary="list the teams, with their members"
        ),
        Command(section="The plan", name="holidays", args="", summary="list the holidays"),
        Command(
            section="Who and what",
            name="assign",
            args="ITEM PERSON (--lead | --helper | --approver)",
            summary="put PERSON on ITEM in a role",
            details="A task has one lead at most and any number of helpers. An approval has "
                "exactly one approver: --approver replaces the one it has.",
            positionals=2,
            flags=["--lead", "--helper", "--approver"],
        ),
        Command(
            section="Who and what",
            name="unassign",
            args="ITEM PERSON",
            summary="take PERSON off ITEM",
            positionals=2,
        ),
        Command(
            section="Who and what",
            name="wait",
            args="ITEM OTHER [--gap DAYS] [--reason TEXT]",
            summary="say that ITEM waits for OTHER",
            details="ITEM cannot start until OTHER is done, and then not for another DAYS working "
                "days (0 when left out). TEXT says why, as \"needs 2 days to cure\". A wait that "
                "would make a loop is refused, and the loop is named.",
            positionals=2,
            options=["--gap", "--reason"],
        ),
        Command(
            section="Who and what",
            name="unwait",
            args="ITEM OTHER",
            summary="say that ITEM no longer waits for OTHER",
            positionals=2,
        ),
        Command(
            section="Who and what",
            name="show",
            args="ITEM",
            summary="everything known about one item",
            details="What it is, who is on it, what it waits for directly and what waits for it "
                "directly, each with its gap and reason.",
            positionals=1,
        ),
        Command(
            section="Who and what",
            name="person",
            args="NAME",
            summary="a person's teams, and their open items with their role on each",
            positionals=1,
        ),
        Command(
            section="Who and what",
            name="team",
            args="NAME",
            summary="a team's members, and how many open items each one leads",
            positionals=1,
        ),
        Command(
            section="Chains",
            name="blocked-by",
            args="ITEM",
            summary="everything that has to finish before ITEM can start",
            details="Follows what ITEM waits for, and what that waits for, however far back. Each "
                "item is listed once, nearest first, with how many steps away it is and whether it "
                "is done.",
            positionals=1,
        ),
        Command(
            section="Chains",
            name="impact",
            args="ITEM",
            summary="everything that moves if ITEM slips",
            details="Follows what waits for ITEM, and what waits for that, however far forward. "
                "Each item is listed once, nearest first, with how many steps away it is.",
            positionals=1,
        ),
        Command(
            section="Chains",
            name="ready",
            args="",
            summary="the open items that could start today",
            details="An open task or approval is ready when everything it waits for is done.",
        ),
        Command(
            section="Chains",
            name="unowned",
            args="ITEM",
            summary="the nearest open item ITEM waits on that has no lead",
            details="Looks back from ITEM, nearest first, and stops at the first open task with no "
                "lead (or open approval with no approver).",
            positionals=1,
        ),
        Command(
            section="Schedule",
            name="schedule",
            args="[--if ITEM+N]",
            summary="the earliest start and finish of every open item, and the project finish",
            details="Working days are Monday to Friday, minus the plan's holidays. Every open item "
                "starts as early as the project start, the estimates, the gaps and the calendar "
                "allow. Items marked * are on the longest chain: they have no room to slip, and "
                "slack is how many working days the others can slip before the finish moves. With "
                "--if ITEM+N the schedule is worked out as if ITEM took N more working days, and "
                "it says how far the project finish moves.",
            options=["--if"],
        ),
        Command(
            section="Bad plans",
            name="check",
            args="",
            summary="report every problem in a plan file edited by hand",
            details="Reads the plan and lists every problem it finds, one a line: loops (naming "
                "the items in each), approvals with no approver or with an estimate, milestones "
                "with people, names that do not exist, and anything else the file should not hold. "
                "The exit status is 0 when there is none and 1 when there is any. Commands that "
                "change the plan refuse to save over one with problems; commands that only read it "
                "still answer, with a warning.",
        ),
    ];
}

impl find_command(called: str) -> Command | None {
    for cmd in commands() {
        if cmd.name == called {
            return cmd;
        }
    }
    return None;
}

impl overview -> list[str] {
    lines = [
        "planboard: keep a project plan and ask it about chains of work",
        "",
        "usage: planboard [--file PATH] COMMAND [ARGUMENTS]",
    ];
    section = "";
    for cmd in commands() {
        if cmd.section != section {
            section = cmd.section;
            lines.append("");
            lines.append(section + ":");
        }
        lines.append(f"  {cmd.name} {cmd.args}".rstrip());
        lines.append(f"      {cmd.summary}");
    }
    lines.extend([
        "",
        "The plan is plan.json in the current folder, or the file --file names.",
        "'planboard COMMAND --help' explains one command.",
        "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command "
        "line is wrong.",
    ]);
    return lines;
}

impl help_of(cmd: Command) -> list[str] {
    usage = f"usage: planboard [--file PATH] {cmd.name}";
    if cmd.args {
        usage += " " + cmd.args;
    }
    lines = [usage, "", cmd.summary[0].upper() + cmd.summary[1:] + "."];
    if cmd.details {
        lines.append("");
        lines.extend(textwrap.wrap(cmd.details, width=78));
    }
    lines.append("");
    lines.extend(
        textwrap.wrap(
            "--file PATH names the plan file; it is plan.json in the current folder when left out. "
            "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command "
            "line is wrong.",
            width=78,
        ),
    );
    return lines;
}

impl split_file(argv: list[str]) -> tuple[str, list[str]] {
    path = "plan.json";
    rest: list[str] = [];
    i = 0;
    while i < len(argv) {
        word = argv[i];
        if word == "--" {
            rest.extend(argv[i:]);
            break;
        }
        if word == "--file" {
            if i + 1 >= len(argv) or argv[i + 1] == "" {
                raise UsageError("--file needs a path");
            }
            path = argv[i + 1];
            i += 2;
            continue;
        }
        if word.startswith("--file=") {
            path = word[len("--file="):];
            if path == "" {
                raise UsageError("--file needs a path");
            }
            i += 1;
            continue;
        }
        rest.append(word);
        i += 1;
    }
    return (path, rest);
}

impl parse_args(cmd: Command, words: list[str]) -> Args {
    a = Args();
    i = 0;
    plain = False;
    while i < len(words) {
        word = words[i];
        i += 1;
        if not plain and word == "--" {
            plain = True;
            continue;
        }
        if not plain and word.startswith("--") {
            (key, eq, value) = word.partition("=");
            if key in cmd.options {
                if eq == "" {
                    if i >= len(words) {
                        raise UsageError(f"{key} needs a value");
                    }
                    value = words[i];
                    i += 1;
                }
                if key in a.opts {
                    raise UsageError(f"{key} is given twice");
                }
                a.opts[key] = value;
                continue;
            }
            if key in cmd.flags and eq == "" {
                if key not in a.flags {
                    a.flags.append(key);
                }
                continue;
            }
            raise UsageError(f"{cmd.name} has no option {key}");
        }
        a.words.append(word);
    }
    if len(a.words) > cmd.positionals {
        extra = a.words[cmd.positionals];
        raise UsageError(f"{cmd.name} does not take '{extra}'");
    }
    if len(a.words) < cmd.positionals {
        raise UsageError(f"{cmd.name} needs {cmd.args.split(' [')[0]}");
    }
    return a;
}

impl whole(text: str, what: str, least: int) -> int {
    stripped = text.strip();
    if stripped == "" or not stripped.lstrip("-").isdigit() {
        raise UsageError(f"{what} should be a whole number, not '{text}'");
    }
    n = int(stripped);
    if n < least {
        raise UsageError(f"{what} should be at least {least}, not {n}");
    }
    return n;
}

impl day_of(text: str, what: str) -> date {
    d = parse_date(text);
    if d is None {
        raise UsageError(f"{what} should be a date like 2027-01-04, not '{text}'");
    }
    return d;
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
        cells = [cell.ljust(widths[i]) for (i, cell) in enumerate(row)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl days(n: int) -> str {
    return plural(n, "working day", "working days");
}

impl plural(n: int, one: str, many: str) -> str {
    if n == 1 {
        return f"1 {one}";
    }
    return f"{n} {many}";
}

impl status(it: Item) -> str {
    if is_done(it) {
        return "done";
    }
    return "open";
}

impl open_plan(path: str, writing: bool, out: Out) -> Plan {
    plan = load_plan(path);
    problems = plan_problems(plan);
    if problems {
        count = plural(len(problems), "problem", "problems");
        if writing {
            raise PlanError(
                f"{path} has {count}, so it is left as it is; 'planboard check' lists them"
            );
        }
        out.warn(f"warning: {path} has {count}; 'planboard check' lists them");
    }
    return plan;
}

impl run(argv: list[str], out: Out) -> int {
    try {
        (path, words) = split_file(argv);
        if not words or words[0] in ["--help", "-h", "help"] {
            if len(words) > 1 {
                topic = find_command(words[1]);
                if topic is None {
                    raise UsageError(f"there is no command '{words[1]}'");
                }
                for line in help_of(topic) {
                    out.say(line);
                }
                return 0;
            }
            for line in overview() {
                if words {
                    out.say(line);
                } else {
                    out.warn(line);
                }
            }
            return 0 if words else 2;
        }
        cmd = find_command(words[0]);
        if cmd is None {
            raise UsageError(f"there is no command '{words[0]}'");
        }
        if "--help" in words[1:] or "-h" in words[1:] {
            for line in help_of(cmd) {
                out.say(line);
            }
            return 0;
        }
        dispatch(cmd, parse_args(cmd, words[1:]), path, out);
        return 0;
    } except UsageError as e {
        out.warn(f"planboard: {e}");
        out.warn("'planboard --help' lists the commands; 'planboard COMMAND --help' explains one");
        return 2;
    } except PlanError as e {
        out.warn(f"planboard: {e}");
        return 1;
    } except Exception as e {
        out.warn(f"planboard: something went wrong: {e}");
        return 1;
    }
}

impl dispatch(cmd: Command, a: Args, path: str, out: Out) {
    match cmd.name {
        case "init":
            do_init(a, path, out);
        case "add-task":
            do_add_task(a, path, out);
        case "add-approval":
            do_add_approval(a, path, out);
        case "add-milestone":
            do_add_milestone(a, path, out);
        case "add-person":
            do_add_person(a, path, out);
        case "add-team":
            do_add_team(a, path, out);
        case "add-holiday":
            do_add_holiday(a, path, out);
        case "join":
            do_join(a, path, out);
        case "done":
            do_done(a, path, out);
        case "assign":
            do_assign(a, path, out);
        case "unassign":
            do_unassign(a, path, out);
        case "wait":
            do_wait(a, path, out);
        case "unwait":
            do_unwait(a, path, out);
        case "items":
            do_items(a, path, out);
        case "people":
            do_people(a, path, out);
        case "teams":
            do_teams(a, path, out);
        case "holidays":
            do_holidays(a, path, out);
        case "show":
            do_show(a, path, out);
        case "person":
            do_person(a, path, out);
        case "team":
            do_team(a, path, out);
        case "blocked-by":
            do_blocked_by(a, path, out);
        case "impact":
            do_impact(a, path, out);
        case "ready":
            do_ready(a, path, out);
        case "unowned":
            do_unowned(a, path, out);
        case "schedule":
            do_schedule(a, path, out);
        case "check":
            do_check(a, path, out);
        case _:
            raise UsageError(f"there is no command '{cmd.name}'");
    }
}

impl do_init(a: Args, path: str, out: Out) {
    project = a.words[0].strip();
    if project == "" {
        raise UsageError("the project needs a name");
    }
    start = date.today();
    given = a.option("--start");
    if given is not None {
        start = day_of(given, "--start");
    }
    if os.path.exists(path) {
        raise PlanError(f"{path} is there already; it is left as it is");
    }
    plan = new_plan(project, start, path);
    save_plan(plan);
    out.say(f"started plan '{project}' in {path}, starting {start.strftime('%a %Y-%m-%d')}");
}

impl do_add_task(a: Args, path: str, out: Out) {
    given = a.option("--estimate");
    if given is None {
        raise UsageError("add-task needs --estimate DAYS");
    }
    estimate = whole(given, "--estimate", 1);
    plan = open_plan(path, True, out);
    lead_name = a.option("--lead");
    lead: Person | None = None;
    if lead_name is not None {
        lead = plan.person(lead_name);
    }
    made = plan.add_task(a.words[0], estimate);
    if lead is not None {
        plan.assign(made, lead, "lead");
    }
    save_plan(plan);
    line = f"added task '{made.name}', {days(estimate)}";
    if lead is not None {
        line += f", led by {lead.name}";
    }
    out.say(line);
}

impl do_add_approval(a: Args, path: str, out: Out) {
    given = a.option("--approver");
    if given is None {
        raise UsageError("add-approval needs --approver PERSON");
    }
    plan = open_plan(path, True, out);
    signer = plan.person(given);
    made = plan.add_approval(a.words[0], signer);
    save_plan(plan);
    out.say(f"added approval '{made.name}', approved by {signer.name}");
}

impl do_add_milestone(a: Args, path: str, out: Out) {
    plan = open_plan(path, True, out);
    made = plan.add_milestone(a.words[0]);
    save_plan(plan);
    out.say(f"added milestone '{made.name}'");
}

impl do_add_person(a: Args, path: str, out: Out) {
    called = a.words[0].strip();
    if called == "" {
        raise UsageError("a person needs a name");
    }
    plan = open_plan(path, True, out);
    plan.add_person(called);
    save_plan(plan);
    out.say(f"added person {called}");
}

impl do_add_team(a: Args, path: str, out: Out) {
    called = a.words[0].strip();
    if called == "" {
        raise UsageError("a team needs a name");
    }
    plan = open_plan(path, True, out);
    plan.add_team(called);
    save_plan(plan);
    out.say(f"added team {called}");
}

impl do_add_holiday(a: Args, path: str, out: Out) {
    day = day_of(a.words[0], "the holiday");
    plan = open_plan(path, True, out);
    plan.add_holiday(day);
    save_plan(plan);
    note = "";
    if day.weekday() >= 5 {
        note = "; it is a weekend day, so nothing changes";
    }
    out.say(f"added holiday {day.strftime('%a %Y-%m-%d')}{note}");
}

impl do_join(a: Args, path: str, out: Out) {
    plan = open_plan(path, True, out);
    who = plan.person(a.words[0]);
    group = plan.team(a.words[1]);
    plan.join(who, group);
    save_plan(plan);
    out.say(f"{who.name} is now in team {group.name}");
}

impl do_done(a: Args, path: str, out: Out) {
    plan = open_plan(path, True, out);
    it = plan.item(a.words[0]);
    if plan.mark_done(it) {
        save_plan(plan);
        out.say(f"'{it.name}' is done");
    } else {
        out.say(f"'{it.name}' was done already");
    }
}

impl do_assign(a: Args, path: str, out: Out) {
    if len(a.flags) != 1 {
        raise UsageError("assign needs one of --lead, --helper or --approver");
    }
    role = a.flags[0][2:];
    plan = open_plan(path, True, out);
    it = plan.item(a.words[0]);
    who = plan.person(a.words[1]);
    plan.assign(it, who, role);
    save_plan(plan);
    out.say(f"{who.name} is now the {role} of '{it.name}'");
}

impl do_unassign(a: Args, path: str, out: Out) {
    plan = open_plan(path, True, out);
    it = plan.item(a.words[0]);
    who = plan.person(a.words[1]);
    role = role_on(who, it);
    plan.unassign(it, who);
    save_plan(plan);
    out.say(f"{who.name} is no longer the {role} of '{it.name}'");
}

impl do_wait(a: Args, path: str, out: Out) {
    gap = 0;
    given = a.option("--gap");
    if given is not None {
        gap = whole(given, "--gap", 0);
    }
    reason = (a.option("--reason") or "").strip();
    plan = open_plan(path, True, out);
    waiter = plan.item(a.words[0]);
    on = plan.item(a.words[1]);
    cycle = loop_if_waits(waiter, on);
    if cycle {
        raise PlanError(
            f"refused: '{waiter.name}' waiting for '{on.name}' would make a loop: "
            f"{loop_text(cycle)}",
        );
    }
    plan.add_wait(waiter, on, gap, reason);
    save_plan(plan);
    line = f"'{waiter.name}' now waits for '{on.name}'";
    if gap {
        line += f", then {days(gap)} more";
    }
    if reason {
        line += f" ({reason})";
    }
    out.say(line);
}

impl do_unwait(a: Args, path: str, out: Out) {
    plan = open_plan(path, True, out);
    waiter = plan.item(a.words[0]);
    on = plan.item(a.words[1]);
    plan.remove_wait(waiter, on);
    save_plan(plan);
    out.say(f"'{waiter.name}' no longer waits for '{on.name}'");
}

impl do_items(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    rows: list[list[str]] = [];
    for it in plan.items() {
        who = "";
        lead = lead_of(it);
        approver = approver_of(it);
        if lead is not None {
            who = f"lead {lead.name}";
        } elif approver is not None {
            who = f"approver {approver.name}";
        } elif isinstance(it, Task) {
            who = "no lead";
        } elif isinstance(it, Approval) {
            who = "no approver";
        }
        size = "-" if isinstance(it, Milestone) else days(it.duration());
        rows.append([it.name, it.kind(), size, status(it), who]);
    }
    if not rows {
        out.say("no items yet; 'planboard add-task' adds one");
        return;
    }
    for line in table(rows) {
        out.say(line);
    }
}

impl do_people(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    rows: list[list[str]] = [];
    for who in plan.people() {
        groups = [t.name for t in teams_of(who)];
        rows.append([who.name, "teams: " + (", ".join(groups) or "none")]);
    }
    if not rows {
        out.say("no people yet; 'planboard add-person' adds one");
        return;
    }
    for line in table(rows) {
        out.say(line);
    }
}

impl do_teams(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    rows: list[list[str]] = [];
    for group in plan.teams() {
        names = [p.name for p in members_of(group)];
        rows.append([group.name, "members: " + (", ".join(names) or "none")]);
    }
    if not rows {
        out.say("no teams yet; 'planboard add-team' adds one");
        return;
    }
    for line in table(rows) {
        out.say(line);
    }
}

impl do_holidays(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    if not plan.holidays {
        out.say("no holidays");
        return;
    }
    for day in plan.holidays {
        out.say(day.strftime("%a %Y-%m-%d"));
    }
}

impl do_show(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    it = plan.item(a.words[0]);
    head = f"{it.name}: {it.kind()}";
    if isinstance(it, Milestone) {
        head += ", takes no time";
    } else {
        head += ", " + days(it.duration());
    }
    out.say(f"{head}, {status(it)}");
    if isinstance(it, Task) {
        lead = lead_of(it);
        out.say("lead: " + (lead.name if lead is not None else "none"));
        helpers = [p.name for p in helpers_of(it)];
        out.say("helpers: " + (", ".join(helpers) or "none"));
    } elif isinstance(it, Approval) {
        approver = approver_of(it);
        out.say("approver: " + (approver.name if approver is not None else "none"));
    } else {
        out.say("nobody is assigned: a milestone is done when everything it waits for is done");
    }
    def link(e: Waits | None) -> str {
        if e is None or (e.gap == 0 and e.reason == "") {
            return "";
        }
        parts: list[str] = [];
        if e.gap {
            parts.append(f"gap {days(e.gap)}");
        }
        if e.reason {
            parts.append(e.reason);
        }
        return "  (" + ": ".join(parts) + ")";
    }
    before = waits_for(it);
    if before {
        out.say("waits for:");
        for other in before {
            out.say(f"  {other.name}  [{status(other)}]{link(wait_edge(it, other))}");
        }
    } else {
        out.say("waits for: nothing");
    }
    after = waited_on_by(it);
    if after {
        out.say("waited on by:");
        for other in after {
            out.say(f"  {other.name}  [{status(other)}]{link(wait_edge(other, it))}");
        }
    } else {
        out.say("waited on by: nothing");
    }
}

impl do_person(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    who = plan.person(a.words[0]);
    out.say(who.name);
    groups = [t.name for t in teams_of(who)];
    out.say("teams: " + (", ".join(groups) or "none"));
    rows: list[list[str]] = [];
    for it in plan.items() {
        role = role_on(who, it);
        if role != "" and not is_done(it) {
            rows.append(["  " + it.name, it.kind(), role]);
        }
    }
    if not rows {
        out.say("open items: none");
        return;
    }
    out.say("open items:");
    for line in table(rows) {
        out.say(line);
    }
}

impl do_team(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    group = plan.team(a.words[0]);
    members = members_of(group);
    out.say(f"{group.name}: {plural(len(members), 'member', 'members')}");
    rows: list[list[str]] = [];
    for who in members {
        leads = 0;
        for it in [who ->:Leads:->] {
            if not is_done(it) {
                leads += 1;
            }
        }
        rows.append(["  " + who.name, "leads " + plural(leads, "open item", "open items")]);
    }
    for line in table(rows) {
        out.say(line);
    }
}

impl plan_problems(plan: Plan) -> list[str] {
    found = list(plan.problems);
    groups = tangles(plan);
    for (i, cycle) in enumerate(loops(plan)) {
        text = "loop: " + loop_text(cycle);
        rest = [it.name for it in groups[i] if it not in cycle];
        if rest {
            text += "; caught up in it too: " + ", ".join(rest);
        }
        found.append(text);
    }
    return found;
}

impl hop_rows(hops: list[Hop]) -> list[list[str]] {
    return [
        ["  " + plural(h.steps, "step", "steps"), h.item.name, h.item.kind(), status(h.item)]
        for h in hops
    ];
}

impl do_blocked_by(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    it = plan.item(a.words[0]);
    hops = blocked_by(it);
    if not hops {
        out.say(f"'{it.name}' waits for nothing");
        return;
    }
    left = len([h for h in hops if not is_done(h.item)]);
    out.say(
        f"'{it.name}' waits for {plural(len(hops), 'item', 'items')}, {left} still open, nearest "
        f"first:",
    );
    for line in table(hop_rows(hops)) {
        out.say(line);
    }
}

impl do_impact(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    it = plan.item(a.words[0]);
    hops = impact(it);
    if not hops {
        out.say(f"nothing waits for '{it.name}': if it slips, nothing else moves");
        return;
    }
    out.say(
        f"if '{it.name}' slips, {plural(len(hops), 'item moves', 'items move')}, nearest first:"
    );
    for line in table(hop_rows(hops)) {
        out.say(line);
    }
}

impl do_ready(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    found = ready(plan);
    if not found {
        out.say("nothing could start today");
        return;
    }
    rows: list[list[str]] = [];
    for it in found {
        who = "";
        lead = lead_of(it);
        approver = approver_of(it);
        if lead is not None {
            who = f"lead {lead.name}";
        } elif approver is not None {
            who = f"approver {approver.name}";
        } elif isinstance(it, Task) {
            who = "no lead";
        }
        rows.append(["  " + it.name, it.kind(), days(it.duration()), who]);
    }
    out.say(f"{plural(len(found), 'item', 'items')} could start today:");
    for line in table(rows) {
        out.say(line);
    }
}

impl do_unowned(a: Args, path: str, out: Out) {
    plan = open_plan(path, False, out);
    it = plan.item(a.words[0]);
    hop = unowned(it);
    if hop is None {
        out.say(f"everything '{it.name}' waits on is done or has a lead");
        return;
    }
    missing = "approver" if isinstance(hop.item, Approval) else "lead";
    away = plural(hop.steps, "step", "steps");
    out.say(
        f"{hop.item.name}  ({hop.item.kind()}, {away} back from '{it.name}') is open and has no "
        f"{missing}",
    );
}

impl when(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl slip_of(text: str) -> tuple[str, int] {
    (name, plus, n) = text.rpartition("+");
    if plus == "" or name.strip() == "" {
        raise UsageError(f"--if takes ITEM+N, as build+3, not '{text}'");
    }
    return (name, whole(n, "the N of --if ITEM+N", 0));
}

impl timeline_lines(line: Timeline) -> list[str] {
    cal = line.calendar;
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for s in line.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            s.item.kind(),
            when(s.first_day(cal)),
            when(s.last_day(cal)),
            str(s.slack()),
        ]);
    }
    return table(rows);
}

impl do_schedule(a: Args, path: str, out: Out) {
    slip = a.option("--if");
    extra: dict[str, int] = {};
    slipped: Item | None = None;
    plan = open_plan(path, False, out);
    if slip is not None {
        (name, n) = slip_of(slip);
        slipped = plan.item(name);
        if is_done(slipped) {
            raise PlanError(f"'{slipped.name}' is done, so it cannot slip");
        }
        extra[slipped.name] = n;
    }
    before = schedule(plan, {});
    line = schedule(plan, extra);
    first = line.calendar.day(0);
    finish = line.finish();
    if finish is None {
        out.say(
            f"{plan.project or 'the project'}: no open items, so there is nothing left to schedule"
        );
        return;
    }
    if slipped is not None {
        out.say(f"as if '{slipped.name}' took {days(extra[slipped.name])} more:");
    }
    out.say(
        f"{plan.project or 'the project'}: starts {when(first)}, finishes {when(finish)} "
        f"({days(line.end)})",
    );
    for text in timeline_lines(line) {
        out.say(text);
    }
    out.say(
        "* on the longest chain: no room to slip. slack: working days an item can slip before the "
        "finish moves",
    );
    if slipped is not None {
        moved = line.end - before.end;
        was = before.finish();
        was_text = when(was) if was is not None else "-";
        if moved == 0 {
            held = before.slot_of(slipped);
            room = held.slack() if held is not None else 0;
            out.say(
                f"the project finish stays {was_text}: '{slipped.name}' has {days(room)} of slack"
            );
        } else {
            out.say(
                f"the project finish moves from {was_text} to {when(finish)}: {days(moved)} later"
            );
        }
    }
}

impl do_check(a: Args, path: str, out: Out) {
    plan = load_plan(path);
    found = plan_problems(plan);
    if not found {
        out.say(f"{path}: no problems found");
        return;
    }
    for text in found {
        out.say(text);
    }
    raise PlanError(f"{path} has {plural(len(found), 'problem', 'problems')}");
}
