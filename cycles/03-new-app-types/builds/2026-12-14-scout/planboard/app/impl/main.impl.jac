impl run(argv: list[str]) -> int {
    if not COMMANDS {
        setup_commands();
    }
    try {
        inv = parse_args(argv);
        if inv.command == "" {
            if inv.wants_help {
                say(help_text());
                return 0;
            }
            warn("planboard: no command given");
            warn("Try 'planboard --help'.");
            return 2;
        }
        if inv.wants_help {
            say(command_help(COMMANDS[inv.command]));
            return 0;
        }
        return dispatch(inv);
    } except UsageError as bad {
        warn(f"planboard: {bad}");
        if TRYING != "" {
            warn(f"Try 'planboard {TRYING} --help'.");
        } else {
            warn("Try 'planboard --help'.");
        }
        return 2;
    } except PlanError as wrong {
        warn(f"planboard: {wrong}");
        return 1;
    } except OSError as failed {
        warn(f"planboard: {failed}");
        return 1;
    }
}

impl parse_args(argv: list[str]) -> Invocation {
    inv = Invocation();
    cmd: Command | None = None;
    only_args = False;
    i = 0;
    while i < len(argv) {
        token = argv[i];
        i += 1;
        if only_args or not token.startswith("-") or token == "-" {
            if cmd is None {
                if token == "help" and not only_args {
                    inv.wants_help = True;
                    continue;
                }
                if token not in COMMANDS {
                    raise UsageError(f"unknown command '{token}'");
                }
                cmd = COMMANDS[token];
                inv.command = token;
                TRYING = token;
            } else {
                inv.args.append(token);
            }
            continue;
        }
        if token == "--" {
            only_args = True;
            continue;
        }
        if token == "-h" or token == "--help" {
            inv.wants_help = True;
            continue;
        }
        if not token.startswith("--") {
            raise UsageError(f"unknown option '{token}'");
        }
        (name, eq, value) = token[2:].partition("=");
        takes_value = name == "file" or (cmd is not None and name in cmd.values);
        takes_flag = cmd is not None and name in cmd.flags;
        if takes_flag {
            if eq != "" {
                raise UsageError(f"--{name} takes no value");
            }
            if name not in inv.flags {
                inv.flags.append(name);
            }
            continue;
        }
        if not takes_value {
            if cmd is None {
                raise UsageError(f"unknown option '--{name}' (options go after the command)");
            }
            raise UsageError(f"'{cmd.name}' has no option '--{name}'");
        }
        if eq == "" {
            if i >= len(argv) {
                raise UsageError(f"--{name} needs a value");
            }
            value = argv[i];
            i += 1;
        }
        if name == "file" {
            if value == "" {
                raise UsageError("--file needs a file name");
            }
            inv.file = value;
        } else {
            if name in inv.opts {
                raise UsageError(f"--{name} is given twice");
            }
            inv.opts[name] = value;
        }
    }
    if cmd is not None and not inv.wants_help {
        if len(inv.args) < cmd.min_args {
            raise UsageError(f"'{cmd.name}' needs more: {cmd.usage.splitlines()[0]}");
        }
        if len(inv.args) > cmd.max_args {
            raise UsageError(f"'{cmd.name}' was given too much: {cmd.usage.splitlines()[0]}");
        }
    }
    if inv.wants_help and inv.command == "" and inv.args {
        raise UsageError("help takes one command");
    }
    return inv;
}

impl dispatch(inv: Invocation) -> int {
    name = inv.command;
    if name == "init" {
        return cmd_init(inv);
    }
    if name == "add" {
        return cmd_add(inv);
    }
    if name == "join" or name == "leave" {
        return cmd_join(inv);
    }
    if name == "holiday" {
        return cmd_holiday(inv);
    }
    if name == "estimate" {
        return cmd_estimate(inv);
    }
    if name == "done" or name == "reopen" {
        return cmd_done(inv);
    }
    if name == "assign" {
        return cmd_assign(inv);
    }
    if name == "unassign" {
        return cmd_unassign(inv);
    }
    if name == "wait" {
        return cmd_wait(inv);
    }
    if name == "unwait" {
        return cmd_unwait(inv);
    }
    if name == "list" {
        return cmd_list(inv);
    }
    if name == "show" {
        return cmd_show(inv);
    }
    if name == "blocked-by" or name == "impact" {
        return cmd_chain(inv);
    }
    if name == "ready" {
        return cmd_ready(inv);
    }
    if name == "unowned" {
        return cmd_unowned(inv);
    }
    if name == "schedule" {
        return cmd_schedule(inv);
    }
    if name == "check" {
        return cmd_check(inv);
    }
    raise UsageError(f"unknown command '{name}'");
}

impl help_text -> str {
    lines = [
        "planboard: keep a project plan and ask it about chains of work",
        "",
        "Usage: planboard [--file PLAN] COMMAND [ARGUMENTS] [OPTIONS]",
        "",
        "The plan is plan.json in the current folder, or the file --file names.",
        "",
        "Commands:",
    ];
    width = max([len(n) for n in COMMANDS.keys()]);
    for cmd in COMMANDS.values() {
        lines.append(f"  {cmd.name.ljust(width)}  {cmd.summary}");
    }
    lines.extend([
        "",
        "Exit status: 0 when it worked, 1 when the plan or a name is wrong,",
        "2 when the command line is wrong.",
        "",
        "'planboard COMMAND --help' explains one command.",
    ]);
    return "\n".join(lines);
}

impl command_help(cmd: Command) -> str {
    lines = [f"Usage: {cmd.usage}", "", cmd.summary + "."];
    if cmd.details != "" {
        lines.extend(["", cmd.details]);
    }
    lines.extend(["", "Every command takes --file PLAN to use another plan than plan.json."]);
    return "\n".join(lines);
}

impl whole(text: str, what: str) -> int {
    if text == "" or not text.isdigit() {
        raise UsageError(f"{what} should be a whole number of working days, not '{text}'");
    }
    return int(text);
}

impl plural(n: int, word: str) -> str {
    if n == 1 {
        return f"{n} {word}";
    }
    return f"{n} {word}s";
}

impl days_text(n: int) -> str {
    return plural(n, "working day");
}

impl table(rows: list[list[str]]) -> list[str] {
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

impl say(line: str) {
    print(line);
}

impl warn(line: str) {
    print(line, file=sys.stderr);
}

impl open_plan(inv: Invocation) -> Plan {
    plan = load_plan(inv.file);
    if plan.problems {
        warn(f"planboard: warning: {inv.file} has problems; `planboard check` lists them");
    }
    return plan;
}

impl open_plan_to_change(inv: Invocation) -> Plan {
    plan = load_plan(inv.file);
    if plan.problems {
        raise PlanError(
            f"{inv.file} has {plural(len(plan.problems), 'problem')} that a change would lose; "
            f"`planboard check` lists them, fix them by hand first",
        );
    }
    return plan;
}

impl cmd_init(inv: Invocation) -> int {
    project = inv.args[0].strip();
    if project == "" {
        raise UsageError("the project needs a name");
    }
    if "start" not in inv.opts {
        raise UsageError("init needs --start YYYY-MM-DD");
    }
    start = parse_date(inv.opts["start"]);
    if os.path.exists(inv.file) and "force" not in inv.flags {
        raise PlanError(f"{inv.file} exists already; give --force to replace it");
    }
    save_plan(new_plan(inv.file, project, start));
    say(f"Started plan '{project}' in {inv.file}, starting {start.strftime('%a %Y-%m-%d')}.");
    return 0;
}

impl cmd_add(inv: Invocation) -> int {
    kind = inv.args[0];
    name = inv.args[1];
    allowed: dict[str, list[str]] = {
        "person": [],
        "team": [],
        "task": ["estimate"],
        "approval": ["approver"],
        "milestone": [],
    };
    if kind not in allowed {
        raise UsageError(f"cannot add '{kind}': add a person, team, task, approval or milestone");
    }
    for opt in inv.opts.keys() {
        if opt not in allowed[kind] {
            raise UsageError(f"--{opt} is not for {article(kind)}");
        }
    }
    if kind == "task" and "estimate" not in inv.opts {
        raise UsageError("a task needs --estimate DAYS");
    }
    if kind == "approval" and "approver" not in inv.opts {
        raise UsageError("an approval needs --approver PERSON");
    }
    estimate = 0;
    if kind == "task" {
        estimate = whole(inv.opts["estimate"], "--estimate");
    }
    plan = open_plan_to_change(inv);
    if kind == "person" {
        plan.add_person(name);
        say(f"Added person {name}.");
    } elif kind == "team" {
        plan.add_team(name);
        say(f"Added team {name}.");
    } elif kind == "task" {
        plan.add_task(name, estimate);
        say(f"Added task {name} ({days_text(estimate)}).");
    } elif kind == "approval" {
        plan.add_approval(name, inv.opts["approver"]);
        say(f"Added approval {name} (approver {inv.opts['approver']}).");
    } else {
        plan.add_milestone(name);
        say(f"Added milestone {name}.");
    }
    save_plan(plan);
    return 0;
}

impl cmd_join(inv: Invocation) -> int {
    plan = open_plan_to_change(inv);
    (who, group) = (inv.args[0], inv.args[1]);
    if inv.command == "join" {
        if plan.join(who, group) {
            say(f"{who} is now in {group}.");
        } else {
            say(f"{who} is in {group} already.");
        }
    } elif plan.leave(who, group) {
        say(f"{who} has left {group}.");
    } else {
        say(f"{who} was not in {group}.");
    }
    save_plan(plan);
    return 0;
}

impl cmd_holiday(inv: Invocation) -> int {
    day = parse_date(inv.args[0]);
    plan = open_plan_to_change(inv);
    if plan.add_holiday(day) {
        note = "";
        if day.weekday() >= 5 {
            note = " (a weekend day, so nothing changes)";
        }
        say(f"Added holiday {day.strftime('%a %Y-%m-%d')}{note}.");
    } else {
        say(f"{day.isoformat()} is a holiday already.");
    }
    save_plan(plan);
    return 0;
}

impl cmd_estimate(inv: Invocation) -> int {
    days = whole(inv.args[1], "the estimate");
    plan = open_plan_to_change(inv);
    plan.set_estimate(inv.args[0], days);
    save_plan(plan);
    say(f"{inv.args[0]} is now estimated at {days_text(days)}.");
    return 0;
}

impl cmd_done(inv: Invocation) -> int {
    plan = open_plan_to_change(inv);
    finished = inv.command == "done";
    plan.mark_done(inv.args[0], finished);
    save_plan(plan);
    if finished {
        say(f"{inv.args[0]} is done.");
    } else {
        say(f"{inv.args[0]} is open again.");
    }
    return 0;
}

impl cmd_assign(inv: Invocation) -> int {
    if len(inv.flags) > 1 {
        raise UsageError("give one of --lead, --helper or --approver");
    }
    plan = open_plan_to_change(inv);
    it = plan.item(inv.args[0]);
    role = "";
    if inv.flags {
        role = inv.flags[0];
    } elif isinstance(it, Approval) {
        role = "approver";
    } else {
        raise UsageError("say how: --lead or --helper");
    }
    message = plan.assign(inv.args[0], inv.args[1], role);
    save_plan(plan);
    say(message + ".");
    return 0;
}

impl cmd_unassign(inv: Invocation) -> int {
    plan = open_plan_to_change(inv);
    if plan.unassign(inv.args[0], inv.args[1]) {
        say(f"{inv.args[1]} is off {inv.args[0]}.");
    } else {
        say(f"{inv.args[1]} was not on {inv.args[0]}.");
    }
    save_plan(plan);
    return 0;
}

impl cmd_wait(inv: Invocation) -> int {
    gap = 0;
    if "gap" in inv.opts {
        gap = whole(inv.opts["gap"], "--gap");
    }
    reason = inv.opts.get("reason", "").strip();
    plan = open_plan_to_change(inv);
    (name, before) = (inv.args[0], inv.args[1]);
    it = plan.item(name);
    first = plan.item(before);
    if plan.wait_edge(it, first) is None {
        loop = loop_if_waits(it, first);
        if loop {
            raise PlanError(
                f"refused: {name} waiting for {before} would make a loop: {loop_text(loop)}"
            );
        }
    }
    is_new = plan.add_wait(name, before, gap, reason);
    save_plan(plan);
    detail = "";
    if gap > 0 {
        detail = f", then a gap of {days_text(gap)}";
    }
    if reason != "" {
        detail += f": {reason}";
    }
    if is_new {
        say(f"{name} waits for {before}{detail}.");
    } else {
        say(f"{name} waits for {before} (updated){detail}.");
    }
    return 0;
}

impl cmd_unwait(inv: Invocation) -> int {
    plan = open_plan_to_change(inv);
    if plan.unwait(inv.args[0], inv.args[1]) {
        say(f"{inv.args[0]} no longer waits for {inv.args[1]}.");
    } else {
        say(f"{inv.args[0]} did not wait for {inv.args[1]}.");
    }
    save_plan(plan);
    return 0;
}

impl item_line(plan: Plan, it: Item, done: dict[str, bool]) -> list[str] {
    length = "-";
    if not isinstance(it, Milestone) {
        length = f"{it.days()}d";
    }
    state = "open";
    if done.get(it.name, False) {
        state = "done";
    }
    who = "";
    if isinstance(it, Approval) {
        approver = plan.approver_of(it);
        if approver is not None {
            who = f"approver {approver.name}";
        } else {
            who = "no approver";
        }
    } elif isinstance(it, Task) {
        lead = plan.lead_of(it);
        if lead is not None {
            who = f"lead {lead.name}";
        } else {
            who = "no lead";
        }
        helpers = plan.helpers_of(it);
        if helpers {
            who += ", helpers " + ", ".join([h.name for h in helpers]);
        }
    }
    return [it.name, it.kind(), length, state, who];
}

impl cmd_list(inv: Invocation) -> int {
    what = "items";
    if inv.args {
        what = inv.args[0];
    }
    if what not in ["items", "people", "teams", "holidays"] {
        raise UsageError(f"cannot list '{what}': list items, people, teams or holidays");
    }
    plan = open_plan(inv);
    if what == "items" {
        if not plan.items {
            say("No items yet.");
            return 0;
        }
        done = plan.done_states();
        for line in table([item_line(plan, it, done) for it in plan.items.values()]) {
            say(line);
        }
    } elif what == "people" {
        if not plan.people {
            say("No people yet.");
            return 0;
        }
        rows: list[list[str]] = [];
        for who in plan.people.values() {
            teams = [t.name for t in plan.teams_of(who)];
            label = "no team";
            if teams {
                label = ", ".join(teams);
            }
            rows.append([who.name, label]);
        }
        for line in table(rows) {
            say(line);
        }
    } elif what == "teams" {
        if not plan.teams {
            say("No teams yet.");
            return 0;
        }
        rows: list[list[str]] = [];
        for group in plan.teams.values() {
            members = [m.name for m in plan.members_of(group)];
            label = "no members";
            if members {
                label = ", ".join(members);
            }
            rows.append([group.name, label]);
        }
        for line in table(rows) {
            say(line);
        }
    } else {
        if not plan.holidays {
            say("No holidays.");
            return 0;
        }
        for day in plan.holidays {
            say(day.strftime("%a %Y-%m-%d"));
        }
    }
    return 0;
}

impl cmd_show(inv: Invocation) -> int {
    plan = open_plan(inv);
    if len(inv.args) == 2 {
        (what, name) = (inv.args[0], inv.args[1]);
        if what == "item" {
            return show_item(plan, plan.item(name));
        }
        if what == "person" {
            return show_person(plan, plan.person(name));
        }
        if what == "team" {
            return show_team(plan, plan.team(name));
        }
        raise UsageError(f"cannot show '{what}': show item, person or team NAME");
    }
    name = inv.args[0];
    if name in plan.items {
        return show_item(plan, plan.items[name]);
    }
    if name in plan.people {
        return show_person(plan, plan.people[name]);
    }
    if name in plan.teams {
        return show_team(plan, plan.teams[name]);
    }
    raise PlanError(f"no item, person or team named '{name}'");
}

impl show_item(plan: Plan, it: Item) -> int {
    done = plan.done_states();
    state = "open";
    if done.get(it.name, False) {
        state = "done";
    }
    if isinstance(it, Milestone) {
        say(f"{it.name}: milestone, {state}");
        say("nobody is assigned to a milestone");
    } else {
        say(f"{it.name}: {it.kind()}, {days_text(it.days())}, {state}");
    }
    if isinstance(it, Approval) {
        approver = plan.approver_of(it);
        if approver is not None {
            say(f"approver: {approver.name}");
        } else {
            say("approver: none");
        }
    } elif isinstance(it, Task) {
        lead = plan.lead_of(it);
        if lead is not None {
            say(f"lead: {lead.name}");
        } else {
            say("lead: none");
        }
        helpers = [h.name for h in plan.helpers_of(it)];
        if helpers {
            say("helpers: " + ", ".join(helpers));
        } else {
            say("helpers: none");
        }
    }
    befores = [edge it ->:WaitsFor:->];
    if befores {
        say("waits for:");
        rows: list[list[str]] = [];
        for link in befores {
            rows.append(wait_row(link, [link -->][0], done));
        }
        for line in table(rows) {
            say("  " + line);
        }
    } else {
        say("waits for: nothing");
    }
    afters = [edge it <-:WaitsFor:<-];
    if afters {
        say("waited on by:");
        rows: list[list[str]] = [];
        for link in afters {
            rows.append(wait_row(link, [link <--][0], done));
        }
        for line in table(rows) {
            say("  " + line);
        }
    } else {
        say("waited on by: nothing");
    }
    return 0;
}

impl wait_row(link: WaitsFor, other: Item, done: dict[str, bool]) -> list[str] {
    state = "open";
    if done.get(other.name, False) {
        state = "done";
    }
    gap = "no gap";
    if link.gap > 0 {
        gap = f"gap {days_text(link.gap)}";
    }
    return [other.name, other.kind(), state, gap, link.reason];
}

impl role_of(plan: Plan, it: Item, who: Person) -> str {
    if plan.approver_of(it) is who {
        return "approver";
    }
    if plan.lead_of(it) is who {
        return "lead";
    }
    if who in plan.helpers_of(it) {
        return "helper";
    }
    return "";
}

impl show_person(plan: Plan, who: Person) -> int {
    say(f"{who.name}: person");
    teams = [t.name for t in plan.teams_of(who)];
    if teams {
        say("teams: " + ", ".join(teams));
    } else {
        say("teams: none");
    }
    done = plan.done_states();
    rows: list[list[str]] = [];
    for it in plan.items.values() {
        role = role_of(plan, it, who);
        if role != "" and not done.get(it.name, False) {
            rows.append([it.name, it.kind(), role]);
        }
    }
    if rows {
        say("open items:");
        for line in table(rows) {
            say("  " + line);
        }
    } else {
        say("open items: none");
    }
    return 0;
}

impl show_team(plan: Plan, group: Team) -> int {
    members = plan.members_of(group);
    say(f"{group.name}: team of {plural(len(members), 'member')}");
    if not members {
        return 0;
    }
    done = plan.done_states();
    rows: list[list[str]] = [];
    for who in members {
        leads = 0;
        for it in plan.items.values() {
            if plan.owner_of(it) is who and not done.get(it.name, False) {
                leads += 1;
            }
        }
        rows.append([who.name, f"leads {plural(leads, 'open item')}"]);
    }
    for line in table(rows) {
        say("  " + line);
    }
    return 0;
}

impl define(cmd: Command) {
    COMMANDS[cmd.name] = cmd;
}

impl setup_commands {
    define(
        Command(
            name="init",
            usage="planboard init PROJECT --start YYYY-MM-DD [--force]",
            summary="Start an empty plan with a project name and a start date",
            details="Writes a new plan file. It refuses to replace a plan that is there\n"
                "unless --force is given.",
            values=["start"],
            flags=["force"],
            min_args=1,
            max_args=1,
        ),
    );
    define(
        Command(
            name="add",
            usage="planboard add person NAME\n"
                "       planboard add team NAME\n"
                "       planboard add task NAME --estimate DAYS\n"
                "       planboard add approval NAME --approver PERSON\n"
                "       planboard add milestone NAME",
            summary="Add a person, a team or a work item",
            details="Every name in a plan is used once, whatever it names.\n"
                "A task takes an estimate in working days. An approval takes 1 working day\n"
                "and has exactly one approver. A milestone takes no time and nobody is\n"
                "assigned to it: it is done when everything it waits for is done.",
            values=["estimate", "approver"],
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="join",
            usage="planboard join PERSON TEAM",
            summary="Put a person in a team (a person can be in several)",
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="leave",
            usage="planboard leave PERSON TEAM",
            summary="Take a person out of a team",
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="holiday",
            usage="planboard holiday YYYY-MM-DD",
            summary="Add a holiday: a weekday nobody works",
            min_args=1,
            max_args=1,
            changes=True,
        ),
    );
    define(
        Command(
            name="estimate",
            usage="planboard estimate TASK DAYS",
            summary="Change a task's estimate in working days",
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="done",
            usage="planboard done ITEM",
            summary="Mark a task or an approval as done",
            details="A milestone cannot be marked: it is done when everything it waits for is done.",
            min_args=1,
            max_args=1,
            changes=True,
        ),
    );
    define(
        Command(
            name="reopen",
            usage="planboard reopen ITEM",
            summary="Mark a task or an approval as not done",
            min_args=1,
            max_args=1,
            changes=True,
        ),
    );
    define(
        Command(
            name="assign",
            usage="planboard assign TASK PERSON --lead\n"
                "       planboard assign TASK PERSON --helper\n"
                "       planboard assign APPROVAL PERSON --approver",
            summary="Put a person on an item as lead, helper or approver",
            details="A task has one lead at most and any number of helpers. An approval has\n"
                "exactly one approver: assigning another replaces the first. Nobody is\n"
                "assigned to a milestone.",
            flags=["lead", "helper", "approver"],
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="unassign",
            usage="planboard unassign TASK PERSON",
            summary="Take a person off a task",
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="wait",
            usage="planboard wait ITEM BEFORE [--gap DAYS] [--reason TEXT]",
            summary="Say that ITEM waits for BEFORE to finish",
            details="ITEM can start once BEFORE is finished and GAP more working days have\n"
                "passed (0 when not given). Saying it again for the same two items\n"
                "replaces the gap and the reason. A wait that would make a loop, ITEM\n"
                "waiting for itself at any distance, is refused and the loop is named.",
            values=["gap", "reason"],
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="unwait",
            usage="planboard unwait ITEM BEFORE",
            summary="Remove the wait of ITEM for BEFORE",
            min_args=2,
            max_args=2,
            changes=True,
        ),
    );
    define(
        Command(
            name="list",
            usage="planboard list [items|people|teams|holidays]",
            summary="List the items (the default), the people, the teams or the holidays",
            max_args=1,
        ),
    );
    define(
        Command(
            name="show",
            usage="planboard show NAME\n       planboard show item|person|team NAME",
            summary="Show everything known about an item, a person or a team",
            details="An item: its kind, estimate and state, who is on it, what it waits for\n"
                "and what waits for it, each with gap and reason.\n"
                "A person: their teams, and their open items with their role on each.\n"
                "A team: its members and how many open items each one leads (an\n"
                "approval's approver counts as its lead).",
            min_args=1,
            max_args=2,
        ),
    );
    define(
        Command(
            name="blocked-by",
            usage="planboard blocked-by ITEM",
            summary="Everything that has to finish before ITEM can start, nearest first",
            details="Follows waits back as far as they go and lists each item once, with how\n"
                "many steps away it is (1 is a direct wait) and whether it is done.",
            min_args=1,
            max_args=1,
        ),
    );
    define(
        Command(
            name="impact",
            usage="planboard impact ITEM",
            summary="Everything that moves if ITEM slips, nearest first",
            details="Follows what waits for ITEM forward as far as it goes and lists each open\n"
                "item once, with how many steps away it is.",
            min_args=1,
            max_args=1,
        ),
    );
    define(
        Command(
            name="ready",
            usage="planboard ready",
            summary="The open items that could start today: everything they wait for is done",
        ),
    );
    define(
        Command(
            name="unowned",
            usage="planboard unowned ITEM",
            summary="The nearest open item ITEM waits on that has no lead",
            details="Looks back from ITEM, nearest first, at everything it waits for directly\n"
                "or not, and stops at the first open task with no lead or open approval\n"
                "with no approver. Milestones have nobody by design and are passed over.",
            min_args=1,
            max_args=1,
        ),
    );
    define(
        Command(
            name="schedule",
            usage="planboard schedule [--if ITEM+N]",
            summary="The earliest start and finish of every open item, and the project's finish",
            details="Counts working days, Monday to Friday less the plan's holidays, from the\n"
                "project's start date, with each estimate and each gap. Done items are\n"
                "finished already. Items marked * are on the longest chain: they have no\n"
                "room to slip. SLACK is how many working days an item can slip before the\n"
                "project finish moves.\n\n"
                "With --if ITEM+N it schedules as if ITEM took N more working days, and says\n"
                "how far the project finish moves.",
            values=["if"],
        ),
    );
    define(
        Command(
            name="check",
            usage="planboard check",
            summary="Read a plan file, perhaps edited by hand, and report every problem in it",
            details="Reports loops (A waits for B, B waits for A, at any distance), approvals\n"
                "with no approver or with an estimate, milestones with people, names that\n"
                "do not exist, and anything else in the file that is not a plan. It exits\n"
                "with 1 when it finds a problem, and 0 when it finds none.",
        ),
    );
}

impl state_of(done: dict[str, bool], it: Item) -> str {
    if done.get(it.name, False) {
        return "done";
    }
    return "open";
}

impl cmd_chain(inv: Invocation) -> int {
    plan = open_plan(inv);
    it = plan.item(inv.args[0]);
    done = plan.done_states();
    rows: list[list[str]] = [];
    walk = impact(it);
    if inv.command == "blocked-by" {
        walk = blocked_by(it);
    }
    if walk.loops_back {
        warn(f"planboard: warning: {it.name} is in a loop; `planboard check` names it");
    }
    if inv.command == "blocked-by" {
        for far in reaches(walk) {
            rows.append([str(far.steps), far.item.name, far.item.kind(), state_of(done, far.item)]);
        }
        if not rows {
            say(f"{it.name} waits for nothing.");
            return 0;
        }
        say(f"{it.name} waits for {plural(len(rows), 'item')}, nearest first (steps away):");
    } else {
        for far in reaches(walk) {
            if not done.get(far.item.name, False) {
                rows.append([str(far.steps), far.item.name, far.item.kind()]);
            }
        }
        if not rows {
            say(f"Nothing moves if {it.name} slips.");
            return 0;
        }
        say(f"If {it.name} slips, {plural(len(rows), 'item')} move, nearest first (steps away):");
    }
    for line in table(rows) {
        say("  " + line);
    }
    return 0;
}

impl owner_text(plan: Plan, it: Item) -> str {
    if isinstance(it, Milestone) {
        return "";
    }
    owner = plan.owner_of(it);
    if owner is None {
        if isinstance(it, Approval) {
            return "no approver";
        }
        return "no lead";
    }
    if isinstance(it, Approval) {
        return f"approver {owner.name}";
    }
    return f"lead {owner.name}";
}

impl cmd_ready(inv: Invocation) -> int {
    plan = open_plan(inv);
    found = ready(plan);
    if not found {
        if plan.items {
            say("Nothing is ready: every open item waits for something open.");
        } else {
            say("Nothing is ready: the plan has no items.");
        }
        return 0;
    }
    say(f"{plural(len(found), 'item')} could start today:");
    rows = [[it.name, it.kind(), days_text(it.days()), owner_text(plan, it)] for it in found];
    for line in table(rows) {
        say("  " + line);
    }
    return 0;
}

impl cmd_unowned(inv: Invocation) -> int {
    plan = open_plan(inv);
    it = plan.item(inv.args[0]);
    hit = nearest_unowned(plan, it);
    if hit is None {
        say(f"Every open item {it.name} waits on has a lead.");
        return 0;
    }
    who = "lead";
    if isinstance(hit.item, Approval) {
        who = "approver";
    }
    say(
        f"{hit.item.name} ({hit.item.kind()}, {plural(hit.steps, 'step')} back from {it.name}) is "
        f"open and has no {who}.",
    );
    return 0;
}

impl day_text(day: date) -> str {
    return day.strftime("%a %Y-%m-%d");
}

impl cmd_schedule(inv: Invocation) -> int {
    extra: dict[str, int] = {};
    slipping = "";
    if "if" in inv.opts {
        (slipping, plus, amount) = inv.opts["if"].rpartition("+");
        if plus == "" or slipping == "" {
            raise UsageError(f"--if takes ITEM+N, such as design+3, not '{inv.opts['if']}'");
        }
        extra[slipping] = whole(amount, "the N of --if ITEM+N");
    }
    plan = open_plan(inv);
    if slipping != "" {
        it = plan.item(slipping);
        if plan.done_states().get(it.name, False) {
            raise PlanError(f"{it.name} is done: it cannot slip any more");
        }
    }
    base = build_timeline(plan, {});
    timeline = base;
    if slipping != "" {
        timeline = build_timeline(plan, extra);
        say(f"As if {slipping} took {days_text(extra[slipping])} more:");
    }
    calendar = timeline.calendar;
    if not timeline.slots {
        say(f"Everything in {plan.project} is done.");
        return 0;
    }
    rows = [["", "ITEM", "KIND", "DAYS", "START", "FINISH", "SLACK"]];
    for slot in timeline.slots {
        mark = "";
        if slot.slack == 0 {
            mark = "*";
        }
        length = str(slot.days);
        if isinstance(slot.item, Milestone) {
            length = "-";
        }
        rows.append([
            mark,
            slot.item.name,
            slot.item.kind(),
            length,
            day_text(calendar.day(slot.start_index())),
            day_text(calendar.day(slot.finish_index())),
            str(slot.slack),
        ]);
    }
    for line in table(rows) {
        say(line);
    }
    finish = calendar.day(timeline.finish_index());
    say(f"{plan.project} finishes {day_text(finish)}.");
    say("* on the longest chain: no room to slip.");
    if slipping != "" {
        moved = timeline.finish_index() - base.finish_index();
        was = day_text(calendar.day(base.finish_index()));
        if moved == 0 {
            say(f"The finish does not move (it stays {was}): {slipping} had room to slip.");
        } else {
            say(f"The finish moves {days_text(moved)} later, from {was}.");
        }
    }
    return 0;
}

impl cmd_check(inv: Invocation) -> int {
    problems: list[str] = [];
    try {
        plan = load_plan(inv.file);
        problems.extend(plan.problems);
        for loop in find_loops(plan) {
            problems.append(f"loop: {loop_text(loop)}");
        }
        problems.extend(plan.shape_problems());
    } except PlanError as unreadable {
        problems.append(str(unreadable));
    }
    if not problems {
        say(f"{inv.file}: no problems found.");
        return 0;
    }
    say(f"{inv.file}: {plural(len(problems), 'problem')}:");
    for line in problems {
        say(f"  {line}");
    }
    return 1;
}
