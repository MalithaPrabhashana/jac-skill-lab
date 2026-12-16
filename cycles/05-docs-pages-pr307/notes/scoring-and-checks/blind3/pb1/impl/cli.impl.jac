impl whole_days(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"'{text}' is less than 0 working days");
    }
    return n;
}

impl command(sub: any, called: str, summary: str, detail: str) -> any {
    sp = sub.add_parser(
        called,
        help=summary,
        description=summary + ("\n\n" + detail if detail else ""),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    sp.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    return sp;
}

impl build_parser -> argparse.ArgumentParser {
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Planboard keeps a project plan in a JSON file and answers questions about it: "
            "what holds an item up, what slips if it slips, and when the project can finish.",
        epilog="Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the "
            "command line is wrong.\n"
            "`planboard COMMAND --help` explains a command.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    p.add_argument(
        "--file",
        default="plan.json",
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sp = command(
        sub,
        "init",
        "start an empty plan",
        "Writes a new plan file with the project's name and start date. Refuses to overwrite a "
        "plan unless --force is given.",
    );
    sp.add_argument("project", help="the project's name");
    sp.add_argument("--start", required=True, help="the project's start date, as 2027-01-04");
    sp.add_argument("--force", action="store_true", help="overwrite a plan that is there already");
    sp = command(sub, "add-person", "add a person", "");
    sp.add_argument("name", help="the person's name");
    sp = command(sub, "add-team", "add a team", "");
    sp.add_argument("name", help="the team's name");
    sp = command(sub, "join", "put a person in a team", "A person can be in several teams.");
    sp.add_argument("person", help="the person");
    sp.add_argument("team", help="the team");
    sp = command(sub, "add-task", "add a task, which has an estimate in working days", "");
    sp.add_argument("name", help="the task's name");
    sp.add_argument(
        "--estimate", required=True, type=whole_days, help="working days the task takes"
    );
    sp = command(
        sub, "add-approval", "add an approval, which takes 1 working day and has one approver", ""
    );
    sp.add_argument("name", help="the approval's name");
    sp.add_argument("--approver", required=True, help="the person who approves it");
    sp = command(
        sub,
        "add-milestone",
        "add a milestone, which takes no time and is done when all it waits for is done",
        "",
    );
    sp.add_argument("name", help="the milestone's name");
    sp = command(sub, "holiday", "add a holiday, a weekday nobody works", "");
    sp.add_argument("date", help="the day, as 2027-01-04");
    sp = command(
        sub,
        "done",
        "mark a task or an approval done",
        "A milestone cannot be marked: it is done as soon as everything it waits for is done.",
    );
    sp.add_argument("item", metavar="ITEM", help="the task or approval");
    command(
        sub,
        "items",
        "list the work items",
        "One item a line: its name, kind, days, whether it is done, and who leads or approves it.",
    );
    command(sub, "people", "list the people", "");
    command(sub, "teams", "list the teams", "");
    sp = command(
        sub,
        "show",
        "show an item and everything known about it",
        "Its kind, estimate and state; who is on it; what it waits for directly and what waits for "
        "it directly, each with its gap and reason.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item");
    sp = command(
        sub,
        "person",
        "show a person: their teams, and their open items with their role on each",
        "",
    );
    sp.add_argument("name", help="the person");
    sp = command(
        sub, "team", "show a team: its members and how many open items each one leads", ""
    );
    sp.add_argument("name", help="the team");
    sp = command(
        sub,
        "assign",
        "put a person on an item as lead, helper or approver",
        "A task has at most one lead and any number of helpers; giving a task a new lead replaces "
        "the old one. An approval has exactly one approver; assigning another replaces it. A "
        "milestone has nobody.",
    );
    sp.add_argument("item", metavar="ITEM", help="the task or approval");
    sp.add_argument("person", help="the person");
    sp.add_argument(
        "--as",
        dest="role",
        required=True,
        choices=["lead", "helper", "approver"],
        help="the person's role on the item",
    );
    sp = command(
        sub,
        "unassign",
        "take a person off an item",
        "An approval's approver cannot be taken off: assign another approver instead.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item");
    sp.add_argument("person", help="the person");
    sp = command(
        sub,
        "wait",
        "say that an item waits for another",
        "ITEM cannot start until ON is done, and then not until GAP more working days have passed. "
        "A wait that would make a loop is refused. Saying it again changes the gap and the reason.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item that waits");
    sp.add_argument("on", metavar="ON", help="the item it waits for");
    sp.add_argument(
        "--gap",
        type=whole_days,
        default=0,
        help="working days between ON finishing and ITEM starting (default 0)",
    );
    sp.add_argument("--reason", default="", help="why, as \"needs 2 days to cure\"");
    sp = command(sub, "unwait", "say that an item no longer waits for another", "");
    sp.add_argument("item", metavar="ITEM", help="the item that waits");
    sp.add_argument("on", metavar="ON", help="the item it waits for");
    sp = command(
        sub,
        "blocked-by",
        "everything that has to finish before an item can start",
        "However far back, nearest first, each with how many steps away it is. Each item is listed "
        "once, at its shortest distance.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item");
    sp = command(
        sub,
        "impact",
        "everything that moves if an item slips",
        "However far forward, nearest first, each with how many steps away it is. Items that are "
        "done already do not move, and neither does what waits on them through them.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item");
    command(
        sub,
        "check",
        "read a plan file, perhaps edited by hand, and report every problem in it",
        "Reports loops of waits, approvals with no approver or with an estimate, milestones with "
        "people or marked done, names that do not exist, and values of the wrong kind, one a line. "
        "Exits 1 when it finds any.",
    );
    command(
        sub,
        "ready",
        "the open items that could start today",
        "A task or an approval is ready when it is open and everything it waits for is done.",
    );
    sp = command(
        sub,
        "unowned",
        "the nearest open item an item waits on that has no owner",
        "Searches back from ITEM, nearest first, through everything it waits on directly or not, "
        "and stops at the first open task with no lead or open approval with no approver. "
        "Milestones need no owner.",
    );
    sp.add_argument("item", metavar="ITEM", help="the item");
    sp = command(
        sub,
        "schedule",
        "the earliest start and finish of every open item, and when the project finishes",
        "Starts from the project's start date, counts working days (Monday to Friday, less the "
        "plan's holidays), and adds each item's days and each wait's gap. Items marked * are on "
        "the longest chain: they have no room to slip. Slack is how many working days an item can "
        "slip without moving the finish.\n\n"
        "With --if ITEM+N, the schedule is worked out as if ITEM took N more working days, and "
        "says how far the project finish moves.",
    );
    sp.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        default=None,
        help="as if ITEM took N more working days",
    );
    return p;
}

impl execute(argv: list[str]) -> Outcome {
    result = Outcome();
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        result.code = 0 if e.code is None else int(e.code);
        return result;
    }
    called: str | None = args.command;
    if called is None {
        result.err.append(parser.format_usage().rstrip());
        result.err.append("planboard: error: name a command; `planboard --help` lists them");
        result.code = 2;
        return result;
    }
    path: str = args.file;
    try {
        run_command(called, args, path, result);
    } except UsageError as e {
        result.err.append(f"planboard {called}: error: {e}");
        result.code = 2;
    } except PlanError as e {
        result.err.append(f"planboard: {e}");
        result.code = 1;
    } except Exception as e {
        result.err.append(f"planboard: could not {called}: {type(e).__name__}: {e}");
        result.code = 1;
    }
    return result;
}

impl run_command(called: str, args: any, path: str, result: Outcome) {
    if called == "init" {
        result.out = cmd_init(args, path);
        return;
    }
    problems = load_plan(path);
    if called == "check" {
        found = problems + [f"loop: {loop_text(c)}" for c in find_loops()];
        result.out = check_lines(path, found);
        result.code = 1 if found else 0;
        return;
    }
    if problems {
        if called in CHANGES {
            raise PlanError(
                f"{path} has {len(problems)} problem(s) to fix by hand before it can be changed: "
                f"`planboard check` lists them",
            );
        }
        result.err.append(
            f"warning: {path} has {len(problems)} problem(s): `planboard check` lists them"
        );
    }
    loops = find_loops();
    if loops and called not in CHANGES {
        for c in loops {
            result.err.append(f"warning: the plan has a loop: {loop_text(c)}");
        }
    }
    result.out = answer(called, args);
    if called in CHANGES {
        save_plan(path);
    }
}

impl answer(called: str, args: any) -> list[str] {
    if called == "add-person" {
        p = add_person(args.name);
        return [f"added person {p.name}"];
    }
    if called == "add-team" {
        t = add_team(args.name);
        return [f"added team {t.name}"];
    }
    if called == "join" {
        return cmd_join(args.person, args.team);
    }
    if called == "add-task" {
        it = add_item(Task(name=args.name, estimate=args.estimate));
        return [f"added task {it.name} ({days(it.duration())})"];
    }
    if called == "add-approval" {
        approver = find_person(args.approver);
        it = add_item(Approval(name=args.name));
        approver +>:Approves:+> it;
        return [f"added approval {it.name}, approved by {approver.name}"];
    }
    if called == "add-milestone" {
        it = add_item(Milestone(name=args.name));
        return [f"added milestone {it.name}"];
    }
    if called == "holiday" {
        day: str = args.date;
        if add_holiday(day) {
            return [f"added holiday {day}"];
        }
        return [f"{day} is already a holiday"];
    }
    if called == "done" {
        return cmd_done(find_item(args.item));
    }
    if called == "items" {
        return list_items();
    }
    if called == "people" {
        return list_people();
    }
    if called == "teams" {
        return list_teams();
    }
    if called == "show" {
        return show_item(find_item(args.item));
    }
    if called == "person" {
        return show_person(find_person(args.name));
    }
    if called == "team" {
        return show_team(find_team(args.name));
    }
    if called == "assign" {
        return cmd_assign(find_item(args.item), find_person(args.person), args.role);
    }
    if called == "unassign" {
        return cmd_unassign(find_item(args.item), find_person(args.person));
    }
    if called == "wait" {
        return cmd_wait(find_item(args.item), find_item(args.on), args.gap, args.reason);
    }
    if called == "unwait" {
        return cmd_unwait(find_item(args.item), find_item(args.on));
    }
    if called == "blocked-by" {
        return show_blocked_by(find_item(args.item));
    }
    if called == "impact" {
        return show_impact(find_item(args.item));
    }
    if called == "ready" {
        return show_ready();
    }
    if called == "unowned" {
        return show_unowned(find_item(args.item));
    }
    if called == "schedule" {
        return show_schedule(args.what_if);
    }
    raise UsageError(f"unknown command '{called}'");
}

impl cmd_init(args: any, path: str) -> list[str] {
    called: str = args.project;
    start: str = args.start;
    if os.path.exists(path) and not args.force {
        raise PlanError(f"{path} holds a plan already: give --force to start over");
    }
    if called.strip() == "" {
        raise PlanError("the project needs a name");
    }
    new_plan(called, start);
    save_plan(path);
    return [f"started plan '{called}' in {path}, starting {weekday_date(start)}"];
}

impl cmd_join(who: str, team: str) -> list[str] {
    p = find_person(who);
    t = find_team(team);
    if join_team(p, t) {
        return [f"{p.name} joined {t.name}"];
    }
    return [f"{p.name} is already in {t.name}"];
}

impl cmd_done(it: Item) -> list[str] {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done as soon as everything it waits for is done, "
            f"and cannot be marked by hand",
        );
    }
    if it.done {
        return [f"{it.name} was already done"];
    }
    it.done = True;
    out = [f"marked {it.name} done"];
    still = [d.name for d in waits_on(it) if is_open(d)];
    if still {
        out.append(f"note: it waits for items that are still open: {', '.join(still)}");
    }
    return out;
}

impl cmd_assign(it: Item, p: Person, role: str) -> list[str] {
    if isinstance(it, Milestone) {
        raise PlanError(f"'{it.name}' is a milestone: nobody is assigned to a milestone");
    }
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(f"'{it.name}' is an approval: it has an approver, not a {role}");
        }
        old = approver_of(it);
        if old == p {
            return [f"{p.name} already approves {it.name}"];
        }
        if old is not None {
            old del ->:Approves:-> it;
        }
        p +>:Approves:+> it;
        if old is not None {
            return [f"{p.name} now approves {it.name}, in place of {old.name}"];
        }
        return [f"{p.name} now approves {it.name}"];
    }
    if role == "approver" {
        raise PlanError(f"'{it.name}' is a task: only an approval has an approver");
    }
    lead = lead_of(it);
    if role == "lead" {
        if lead == p {
            return [f"{p.name} already leads {it.name}"];
        }
        p del ->:Helps:-> it;
        if lead is not None {
            lead del ->:Leads:-> it;
        }
        p +>:Leads:+> it;
        if lead is not None {
            return [f"{p.name} now leads {it.name}, in place of {lead.name}"];
        }
        return [f"{p.name} now leads {it.name}"];
    }
    if p in helpers_of(it) {
        return [f"{p.name} already helps on {it.name}"];
    }
    out: list[str] = [];
    if lead == p {
        p del ->:Leads:-> it;
        out.append(f"note: {p.name} no longer leads {it.name}, which has no lead now");
    }
    p +>:Helps:+> it;
    return [f"{p.name} now helps on {it.name}"] + out;
}

impl cmd_unassign(it: Item, p: Person) -> list[str] {
    if isinstance(it, Approval) and approver_of(it) == p {
        raise PlanError(
            f"{p.name} is the approver of '{it.name}', and an approval has exactly one: assign "
            f"another approver instead",
        );
    }
    if lead_of(it) == p {
        p del ->:Leads:-> it;
        return [f"{p.name} no longer leads {it.name}"];
    }
    if p in helpers_of(it) {
        p del ->:Helps:-> it;
        return [f"{p.name} no longer helps on {it.name}"];
    }
    raise PlanError(f"{p.name} is not on '{it.name}'");
}

impl cmd_wait(it: Item, on: Item, gap: int, reason: str) -> list[str] {
    cycle = would_loop(it, on);
    if cycle {
        raise PlanError(
            f"refused: if {it.name} waited for {on.name} the plan would have a loop: "
            f"{loop_text(cycle)}",
        );
    }
    link = wait_link(it, on);
    if link is not None {
        link.gap = gap;
        link.reason = reason;
        return [f"{it.name} already waits for {on.name}: now {wait_terms(gap, reason)}"];
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> on;
    return [
        f"{it.name} now waits for {on.name}"
            + (f" ({wait_terms(gap, reason)})" if gap or reason else ""),
    ];
}

impl cmd_unwait(it: Item, on: Item) -> list[str] {
    if wait_link(it, on) is None {
        raise PlanError(f"'{it.name}' does not wait for '{on.name}'");
    }
    it del ->:WaitsFor:-> on;
    return [f"{it.name} no longer waits for {on.name}"];
}

impl wait_terms(gap: int, reason: str) -> str {
    parts = [f"gap {days(gap)}"];
    if reason {
        parts.append(f"reason: {reason}");
    }
    return ", ".join(parts);
}

impl days(n: int) -> str {
    return f"{n} working day" + ("" if n == 1 else "s");
}

impl weekday_date(text: str) -> str {
    return parse_day(text).strftime("%a %Y-%m-%d");
}

impl state_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl describe(it: Item) -> str {
    if isinstance(it, Milestone) {
        return "milestone";
    }
    return f"{it.kind()}, {days(it.duration())}";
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

impl people_on(it: Item) -> str {
    parts: list[str] = [];
    ap = approver_of(it);
    if ap is not None {
        parts.append(f"approver {ap.name}");
    }
    lead = lead_of(it);
    if lead is not None {
        parts.append(f"lead {lead.name}");
    } elif isinstance(it, Task) {
        parts.append("no lead");
    }
    helpers = helpers_of(it);
    if helpers {
        parts.append("helpers " + ", ".join([h.name for h in helpers]));
    }
    return "; ".join(parts);
}

impl list_items -> list[str] {
    listed = items();
    if not listed {
        return ["no items yet: add one with add-task, add-approval or add-milestone"];
    }
    rows: list[list[str]] = [];
    for it in listed {
        size = "-" if isinstance(it, Milestone) else f"{it.duration()}d";
        rows.append([it.name, it.kind(), size, state_of(it), people_on(it)]);
    }
    return table(rows);
}

impl list_people -> list[str] {
    listed = people();
    if not listed {
        return ["no people yet: add one with add-person"];
    }
    rows: list[list[str]] = [];
    for p in listed {
        team_names = [t.name for t in teams_of(p)];
        rows.append([p.name, "teams: " + (", ".join(team_names) if team_names else "none")]);
    }
    return table(rows);
}

impl list_teams -> list[str] {
    listed = teams();
    if not listed {
        return ["no teams yet: add one with add-team"];
    }
    rows: list[list[str]] = [];
    for t in listed {
        names = [p.name for p in members_of(t)];
        rows.append([t.name, "members: " + (", ".join(names) if names else "none")]);
    }
    return table(rows);
}

impl wait_rows(pairs: list[tuple[Item, Item]], shown: list[Item]) -> list[str] {
    rows: list[list[str]] = [];
    for (i, (waiter, on)) in enumerate(pairs) {
        link = wait_link(waiter, on);
        gap = 0 if link is None else link.gap;
        reason = "" if link is None else link.reason;
        other = shown[i];
        rows.append(["  " + other.name, other.kind(), state_of(other), f"gap {days(gap)}", reason]);
    }
    return table(rows);
}

impl show_item(it: Item) -> list[str] {
    out = [f"{it.name} ({describe(it)}, {state_of(it)})"];
    if isinstance(it, Approval) {
        ap = approver_of(it);
        out.append("approver: " + ("none" if ap is None else ap.name));
    }
    if isinstance(it, Task) {
        lead = lead_of(it);
        out.append("lead: " + ("none" if lead is None else lead.name));
        helpers = [h.name for h in helpers_of(it)];
        out.append("helpers: " + (", ".join(helpers) if helpers else "none"));
    }
    if isinstance(it, Milestone) {
        out.append("people: none (a milestone has nobody assigned)");
    }
    ons = waits_on(it);
    if ons {
        out.append("waits for:");
        out.extend(wait_rows([(it, on) for on in ons], ons));
    } else {
        out.append("waits for: nothing");
    }
    waiters = waited_by(it);
    if waiters {
        out.append("waited for by:");
        out.extend(wait_rows([(w, it) for w in waiters], waiters));
    } else {
        out.append("waited for by: nothing");
    }
    return out;
}

impl role_on(p: Person, it: Item) -> str {
    if approver_of(it) == p {
        return "approver";
    }
    if lead_of(it) == p {
        return "lead";
    }
    if p in helpers_of(it) {
        return "helper";
    }
    return "";
}

impl show_person(p: Person) -> list[str] {
    out = [p.name];
    team_names = [t.name for t in teams_of(p)];
    out.append("teams: " + (", ".join(team_names) if team_names else "none"));
    rows: list[list[str]] = [];
    for it in items() {
        role = role_on(p, it);
        if role and is_open(it) {
            rows.append(["  " + it.name, it.kind(), role]);
        }
    }
    if rows {
        out.append("open items:");
        out.extend(table(rows));
    } else {
        out.append("open items: none");
    }
    return out;
}

impl show_team(t: Team) -> list[str] {
    out = [t.name];
    members = members_of(t);
    if not members {
        out.append("members: none");
        return out;
    }
    out.append("members:");
    rows: list[list[str]] = [];
    for p in members {
        led = len([it for it in items() if lead_of(it) == p and is_open(it)]);
        rows.append(["  " + p.name, f"leads {led} open item" + ("" if led == 1 else "s")]);
    }
    out.extend(table(rows));
    return out;
}

impl step_rows(reached: list[Step]) -> list[str] {
    rows: list[list[str]] = [];
    for st in reached {
        rows.append([
            st.item.name,
            st.item.kind(),
            state_of(st.item),
            f"{st.steps} step" + ("" if st.steps == 1 else "s") + " away",
        ]);
    }
    return table(rows);
}

impl show_blocked_by(it: Item) -> list[str] {
    w = blocked_by(it);
    if not w.reached {
        return [f"nothing: {it.name} waits for no other item"];
    }
    return step_rows(w.reached);
}

impl show_impact(it: Item) -> list[str] {
    if is_done(it) {
        return [f"nothing: {it.name} is done, so it cannot slip"];
    }
    w = impact_of(it);
    if not w.reached {
        return [f"nothing: no open item waits for {it.name}"];
    }
    return step_rows(w.reached);
}

impl show_ready -> list[str] {
    ready = ready_items();
    if not ready {
        return ["nothing is ready: every open item waits for something still open"];
    }
    rows: list[list[str]] = [];
    for it in ready {
        rows.append([it.name, it.kind(), f"{it.duration()}d", people_on(it)]);
    }
    return table(rows);
}

impl show_unowned(it: Item) -> list[str] {
    st = nearest_unowned(it);
    if st is None {
        return [f"none: every open task and approval {it.name} waits on has an owner"];
    }
    role = "approver" if isinstance(st.item, Approval) else "lead";
    away = f"{st.steps} step" + ("" if st.steps == 1 else "s") + " away";
    return [f"{st.item.name}  {st.item.kind()}  {away}  open, no {role}"];
}

impl parse_what_if(text: str) -> tuple[str, int] {
    (called, plus, more) = text.rpartition("+");
    if not plus or not called {
        raise UsageError(f"--if takes ITEM+N, as build+3, not '{text}'");
    }
    try {
        n = int(more);
    } except ValueError {
        raise UsageError(f"--if takes ITEM+N with N a whole number of working days, not '{text}'");
    }
    if n < 0 {
        raise UsageError(f"--if takes ITEM+N with N at least 0, not '{text}'");
    }
    return (called, n);
}

impl schedule_lines(sched: Schedule) -> list[str] {
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for s in sched.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            s.item.kind(),
            sched.starts(s).strftime("%a %Y-%m-%d"),
            sched.finishes(s).strftime("%a %Y-%m-%d"),
            str(s.slack()),
        ]);
    }
    out = table(rows);
    out.append(
        f"project finishes {sched.finish().strftime('%a %Y-%m-%d')}, after {days(sched.end)}"
    );
    out.append("* = on the longest chain: no room to slip");
    return out;
}

impl show_schedule(what_if: str | None) -> list[str] {
    wanted: tuple[str, int] | None = None;
    if what_if is not None {
        wanted = parse_what_if(what_if);
    }
    pr = project();
    base = make_schedule({});
    if not base.slots {
        return [f"{pr.name}: every item is done, so there is nothing left to schedule"];
    }
    if wanted is None {
        return [f"{pr.name}: {len(base.slots)} open items, starting {weekday_date(pr.start)}"]
            + schedule_lines(base);
    }
    (called, more) = wanted;
    it = find_item(called);
    if is_done(it) {
        raise PlanError(f"'{it.name}' is done already, so it cannot take longer");
    }
    changed = make_schedule({it.name: more});
    out = [
        f"{pr.name}, as if {it.name} took {more} more working day"
            + ("" if more == 1 else "s")
            + f" ({it.duration() + more} in all):",
    ];
    out.extend(schedule_lines(changed));
    moved = changed.end - base.end;
    if moved == 0 {
        slot = base.slot_of(it);
        room = 0 if slot is None else slot.slack();
        out.append(
            f"the project finish does not move: it stays {base.finish().strftime('%a %Y-%m-%d')} "
            f"({it.name} has {days(room)} of slack)",
        );
    } else {
        calendar_days = (changed.finish() - base.finish()).days;
        out.append(
            f"the project finish moves by {days(moved)} ({calendar_days} calendar "
            f"day{"" if calendar_days == 1 else "s"}): from "
            f"{base.finish().strftime('%a %Y-%m-%d')} to "
            f"{changed.finish().strftime('%a %Y-%m-%d')}",
        );
    }
    return out;
}

impl check_lines(path: str, found: list[str]) -> list[str] {
    if not found {
        return [f"{path}: no problems found"];
    }
    return found + [f"{path}: {len(found)} problem" + ("" if len(found) == 1 else "s")];
}
