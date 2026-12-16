impl command(subs: any, shared: any, name: str, summary: str, detail: str) -> any {
    return subs.add_parser(
        name,
        parents=[shared],
        help=summary,
        description=summary + "\n\n" + detail if detail else summary,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
}

impl build_parser -> any {
    top = argparse.ArgumentParser(
        prog="planboard",
        description="Planboard keeps a project plan in a JSON file and answers questions about "
            "it:\n"
            "what holds an item up, what slips when it slips, and when the project can finish.",
        epilog="Every command reads plan.json in the current folder, or the file given with "
            "--file.\n"
            "Run `planboard COMMAND --help` for what a command takes.\n"
            "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command "
            "line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    top.add_argument(
        "--file", default="plan.json", metavar="PATH", help="the plan file (default: plan.json)"
    );
    shared = argparse.ArgumentParser(add_help=False);
    shared.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json)",
    );
    subs = top.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    subs.required = True;

    p = command(
        subs,
        shared,
        "init",
        "start an empty plan",
        "Writes a new plan with a project name and a start date. It refuses to replace\n"
        "a plan that is there already unless --force is given.",
    );
    p.add_argument("name", help="the project's name");
    p.add_argument("--start", required=True, metavar="DATE", help="the start date, YYYY-MM-DD");
    p.add_argument("--force", action="store_true", help="replace a plan that is there already");

    p = command(subs, shared, "add-person", "add a person", "");
    p.add_argument("name", help="the person's name");

    p = command(subs, shared, "add-team", "add a team", "");
    p.add_argument("name", help="the team's name");

    p = command(
        subs, shared, "join", "put a person in a team", "A person can be in several teams."
    );
    p.add_argument("person");
    p.add_argument("team");

    p = command(subs, shared, "leave", "take a person out of a team", "");
    p.add_argument("person");
    p.add_argument("team");

    p = command(
        subs,
        shared,
        "add-task",
        "add a task",
        "A task takes its estimate in working days, and can have a lead and helpers.",
    );
    p.add_argument("name", help="the task's name");
    p.add_argument(
        "--estimate", required=True, type=int, metavar="DAYS", help="working days, 1 or more"
    );

    p = command(
        subs,
        shared,
        "add-approval",
        "add an approval",
        "An approval always takes 1 working day and has exactly one approver.",
    );
    p.add_argument("name", help="the approval's name");
    p.add_argument("--approver", required=True, metavar="PERSON", help="who approves it");

    p = command(
        subs,
        shared,
        "add-milestone",
        "add a milestone",
        "A milestone takes no time and has nobody assigned. It is done as soon as\n"
        "everything it waits for is done, and can never be marked done by hand.",
    );
    p.add_argument("name", help="the milestone's name");

    p = command(
        subs,
        shared,
        "add-holiday",
        "add a holiday",
        "Working days are Monday to Friday, less the plan's holidays.",
    );
    p.add_argument("date", metavar="DATE", help="YYYY-MM-DD");

    p = command(
        subs,
        shared,
        "done",
        "mark a task or an approval as done",
        "A milestone cannot be marked: it is done when everything it waits for is done.",
    );
    p.add_argument("item");

    p = command(subs, shared, "reopen", "mark a task or an approval as not done", "");
    p.add_argument("item");

    p = command(
        subs,
        shared,
        "list",
        "list items, people, teams or holidays",
        "One a line, in the order they were added.",
    );
    p.add_argument("what", choices=["items", "people", "teams", "holidays"]);

    p = command(
        subs,
        shared,
        "show",
        "show one item with everything known about it",
        "Its kind, estimate and status, who is on it, what it waits for directly and\n"
        "what waits for it directly, each with its gap and reason.",
    );
    p.add_argument("item");

    p = command(
        subs,
        shared,
        "person",
        "show a person: their teams, and their open items with their role",
        "",
    );
    p.add_argument("name");

    p = command(
        subs, shared, "team", "show a team: its members, and how many open items each one leads", ""
    );
    p.add_argument("name");

    p = command(
        subs,
        shared,
        "assign",
        "put a person on a task as lead or as helper",
        "A task has one lead at most and any number of helpers. A person has one role\n"
        "on a task: assigning them again changes it.",
    );
    p.add_argument("item", help="the task");
    p.add_argument("person");
    role = p.add_mutually_exclusive_group(required=True);
    role.add_argument("--lead", action="store_true", help="as the task's lead");
    role.add_argument("--helper", action="store_true", help="as a helper");

    p = command(subs, shared, "unassign", "take a person off a task", "");
    p.add_argument("item", help="the task");
    p.add_argument("person");

    p = command(
        subs,
        shared,
        "wait",
        "say that ITEM waits for ON",
        "ITEM cannot start until ON is finished, and then not for GAP more working days.\n"
        "A wait that would make a loop is refused, and the loop is named. Saying it\n"
        "again changes its gap and reason.",
    );
    p.add_argument("item", help="the item that waits");
    p.add_argument("on", metavar="ON", help="the item it waits for");
    p.add_argument(
        "--gap", type=int, default=0, metavar="DAYS", help="working days between them (default 0)"
    );
    p.add_argument("--reason", default="", metavar="TEXT", help="why, as \"needs 2 days to cure\"");

    p = command(subs, shared, "unwait", "say that ITEM no longer waits for ON", "");
    p.add_argument("item");
    p.add_argument("on", metavar="ON");

    p = command(
        subs,
        shared,
        "blocked-by",
        "everything that has to finish before ITEM can start",
        "However far back, nearest first, each with how many steps away it is.",
    );
    p.add_argument("item");

    p = command(
        subs,
        shared,
        "impact",
        "everything that moves if ITEM slips",
        "However far forward, nearest first, each with how many steps away it is.",
    );
    p.add_argument("item");

    command(
        subs,
        shared,
        "ready",
        "the open items that could start today",
        "Those whose every item they wait for is done.",
    );

    p = command(
        subs,
        shared,
        "unowned",
        "the nearest open task ITEM waits on that has no lead",
        "Looks back from ITEM, directly or not, and stops at the first open task with no\n"
        "lead it finds.",
    );
    p.add_argument("item");

    p = command(
        subs,
        shared,
        "schedule",
        "the earliest dates of every open item, and the project's finish",
        "Counts working days from the project's start, with the estimates, the gaps and\n"
        "the holidays. Items marked * are on the longest chain: they have no room to slip.\n"
        "With --if ITEM+N, schedules as if ITEM took N more working days, and says how\n"
        "far the project's finish moves.",
    );
    p.add_argument(
        "--if", dest="what_if", metavar="ITEM+N", help="as if ITEM took N more working days"
    );

    command(
        subs,
        shared,
        "check",
        "report every problem in a plan file",
        "For a plan edited by hand: loops, approvals with no approver or with an\n"
        "estimate, milestones with people, names that do not exist, and values that are\n"
        "not what they should be. Exits 1 when it finds any.",
    );
    return top;
}

impl run(argv: list[str]) -> int {
    parser = build_parser();
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        if e.code is None {
            return 0;
        }
        code: int = e.code;
        return code;
    }
    path: str = args.file;
    chosen: str = args.command;
    try {
        return dispatch(chosen, args, path);
    } except UsageError as e {
        print(f"planboard {chosen}: error: {e}", file=sys.stderr);
        print(f"run `planboard {chosen} --help` for what it takes", file=sys.stderr);
        return 2;
    } except PlanError as e {
        print(f"planboard: {e}", file=sys.stderr);
        return 1;
    }
}

impl dispatch(chosen: str, args: any, path: str) -> int {
    match chosen {
        case "init":
            return cmd_init(args, path);
        case "add-person":
            return cmd_add_person(args, path);
        case "add-team":
            return cmd_add_team(args, path);
        case "join":
            return cmd_join(args, path);
        case "leave":
            return cmd_leave(args, path);
        case "add-task":
            return cmd_add_item(args, path, "task");
        case "add-approval":
            return cmd_add_item(args, path, "approval");
        case "add-milestone":
            return cmd_add_item(args, path, "milestone");
        case "add-holiday":
            return cmd_add_holiday(args, path);
        case "done":
            return cmd_done(args, path, True);
        case "reopen":
            return cmd_done(args, path, False);
        case "list":
            return cmd_list(args, path);
        case "show":
            return cmd_show(args, path);
        case "person":
            return cmd_person(args, path);
        case "team":
            return cmd_team(args, path);
        case "assign":
            return cmd_assign(args, path);
        case "unassign":
            return cmd_unassign(args, path);
        case "wait":
            return cmd_wait(args, path);
        case "unwait":
            return cmd_unwait(args, path);
        case "blocked-by":
            return cmd_blocked_by(args, path);
        case "impact":
            return cmd_impact(args, path);
        case "ready":
            return cmd_ready(args, path);
        case "unowned":
            return cmd_unowned(args, path);
        case "schedule":
            return cmd_schedule(args, path);
        case "check":
            return cmd_check(args, path);
        case _:
            raise UsageError(f"unknown command '{chosen}'");
    }
}

impl open_plan(path: str, writing: bool) -> Loaded {
    loaded = load_file(path);
    if loaded.problems {
        count = len(loaded.problems);
        noun = "problem" if count == 1 else "problems";
        if writing {
            raise PlanError(
                f"{path} has {count} {noun}, so it is left as it is: run `planboard check` to see "
                f"them",
            );
        }
        print(
            f"planboard: warning: {path} has {count} {noun}: run `planboard check` to see them",
            file=sys.stderr,
        );
    }
    return loaded;
}

impl columns(rows: list[list[str]]) -> list[str] {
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

impl days_text(n: int) -> str {
    return "1 working day" if n == 1 else f"{n} working days";
}

impl names_text(names: list[str]) -> str {
    return ", ".join(names) if names else "nobody";
}

impl status_text(item: Item) -> str {
    return "done" if is_done(item) else "open";
}

impl who_text(item: Item) -> str {
    if isinstance(item, Task) {
        lead = lead_of(item);
        text = f"lead {lead.name}" if lead is not None else "no lead";
        helpers = [h.name for h in helpers_of(item)];
        if helpers {
            text += f", helpers {', '.join(helpers)}";
        }
        return text;
    }
    if isinstance(item, Approval) {
        approver = approver_of(item);
        return f"approver {approver.name}" if approver is not None else "no approver";
    }
    return "";
}

impl wait_text(name: str, link: WaitsFor) -> str {
    text = name;
    if link.gap {
        text += f"  gap {days_text(link.gap)}";
    }
    if link.reason {
        text += f"  ({link.reason})";
    }
    return text;
}

impl cmd_init(args: any, path: str) -> int {
    name: str = args.name;
    start: str = args.start;
    force: bool = args.force;
    if not name.strip() {
        raise UsageError("the project needs a name");
    }
    if not is_date(start) {
        raise UsageError(f"--start '{start}' is not a date (YYYY-MM-DD)");
    }
    if os.path.exists(path) and not force {
        raise PlanError(f"there is a plan at {path} already: use --force to replace it");
    }
    new_project(name, start);
    save_file(path);
    print(f"started plan '{name}', starting {start}, in {path}");
    return 0;
}

impl cmd_add_person(args: any, path: str) -> int {
    name: str = args.name;
    if not name.strip() {
        raise UsageError("a person needs a name");
    }
    open_plan(path, True);
    if [root --> [?:Person, name == args.name]] {
        raise PlanError(f"there is a person named '{name}' already");
    }
    root ++> Person(name=name);
    save_file(path);
    print(f"added person {name}");
    return 0;
}

impl cmd_add_team(args: any, path: str) -> int {
    name: str = args.name;
    if not name.strip() {
        raise UsageError("a team needs a name");
    }
    open_plan(path, True);
    if [root --> [?:Team, name == args.name]] {
        raise PlanError(f"there is a team named '{name}' already");
    }
    root ++> Team(name=name);
    save_file(path);
    print(f"added team {name}");
    return 0;
}

impl cmd_join(args: any, path: str) -> int {
    open_plan(path, True);
    person = find_person(args.person);
    team = find_team(args.team);
    if team in [person ->:MemberOf:->] {
        print(f"{person.name} is in team {team.name} already");
        return 0;
    }
    person +>:MemberOf:+> team;
    save_file(path);
    print(f"{person.name} joined team {team.name}");
    return 0;
}

impl cmd_leave(args: any, path: str) -> int {
    open_plan(path, True);
    person = find_person(args.person);
    team = find_team(args.team);
    if team not in [person ->:MemberOf:->] {
        raise PlanError(f"{person.name} is not in team {team.name}");
    }
    person del ->:MemberOf:-> team;
    save_file(path);
    print(f"{person.name} left team {team.name}");
    return 0;
}

impl cmd_add_item(args: any, path: str, kind: str) -> int {
    name: str = args.name;
    if not name.strip() {
        raise UsageError(f"a {kind} needs a name");
    }
    estimate = 0;
    if kind == "task" {
        estimate = args.estimate;
        if estimate < 1 {
            raise UsageError("--estimate must be 1 working day or more");
        }
    }
    open_plan(path, True);
    if [root --> [?:Item, name == args.name]] {
        raise PlanError(f"there is an item named '{name}' already");
    }
    if kind == "task" {
        root ++> Task(name=name, estimate=estimate);
        print(f"added task {name}, {days_text(estimate)}");
    } elif kind == "approval" {
        approver = find_person(args.approver);
        approval = root ++> Approval(name=name);
        approver +>:Approves:+> approval;
        print(f"added approval {name}, approver {approver.name}");
    } else {
        root ++> Milestone(name=name);
        print(f"added milestone {name}");
    }
    save_file(path);
    return 0;
}

impl cmd_add_holiday(args: any, path: str) -> int {
    day: str = args.date;
    if not is_date(day) {
        raise UsageError(f"'{day}' is not a date (YYYY-MM-DD)");
    }
    loaded = open_plan(path, True);
    if day in loaded.project.holidays {
        print(f"{day} is a holiday already");
        return 0;
    }
    loaded.project.holidays.append(day);
    loaded.project.holidays.sort();
    save_file(path);
    print(f"added holiday {day}");
    return 0;
}

impl cmd_done(args: any, path: str, done: bool) -> int {
    open_plan(path, True);
    item = find_item(args.item);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"'{item.name}' is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    word = "done" if done else "open";
    if item.done == done {
        print(f"{item.name} is {word} already");
        return 0;
    }
    item.done = done;
    save_file(path);
    print(f"{item.name} is now {word}");
    if done {
        still = [p.name for p in [item ->:WaitsFor:->] if is_open(p)];
        if still {
            print(f"note: it waits for items that are still open: {', '.join(still)}");
        }
    }
    return 0;
}

impl cmd_list(args: any, path: str) -> int {
    loaded = open_plan(path, False);
    what: str = args.what;
    if what == "items" {
        rows: list[list[str]] = [];
        for item in items() {
            size = days_text(duration_of(item)) if not isinstance(item, Milestone) else "-";
            rows.append([item.name, kind_of(item), size, status_text(item), who_text(item)]);
        }
        if not rows {
            print("no items");
        }
        for line in columns(rows) {
            print(line);
        }
    } elif what == "people" {
        if not people() {
            print("no people");
        }
        for person in people() {
            print(person.name);
        }
    } elif what == "teams" {
        if not teams() {
            print("no teams");
        }
        rows: list[list[str]] = [];
        for team in teams() {
            count = len([team <-:MemberOf:<-]);
            rows.append([team.name, f"{count} {'member' if count == 1 else 'members'}"]);
        }
        for line in columns(rows) {
            print(line);
        }
    } else {
        if not loaded.project.holidays {
            print("no holidays");
        }
        for day in loaded.project.holidays {
            print(day);
        }
    }
    return 0;
}

impl cmd_show(args: any, path: str) -> int {
    open_plan(path, False);
    item = find_item(args.item);
    print(f"item: {item.name}");
    print(f"kind: {kind_of(item)}");
    if not isinstance(item, Milestone) {
        print(f"takes: {days_text(duration_of(item))}");
    } else {
        print("takes: no time");
    }
    print(f"status: {status_text(item)}");
    if isinstance(item, Task) {
        lead = lead_of(item);
        print(f"lead: {lead.name if lead is not None else 'nobody'}");
        print(f"helpers: {names_text([h.name for h in helpers_of(item)])}");
    } elif isinstance(item, Approval) {
        approver = approver_of(item);
        print(f"approver: {approver.name if approver is not None else 'nobody'}");
    }
    before = waits_for(item);
    print("waits for:" if before else "waits for: nothing");
    for link in before {
        target = wait_target(link);
        print(f"  {wait_text(target.name, link)}  [{status_text(target)}]");
    }
    after = waited_by(item);
    print("waited for by:" if after else "waited for by: nothing");
    for link in after {
        source = wait_source(link);
        print(f"  {wait_text(source.name, link)}  [{status_text(source)}]");
    }
    return 0;
}

impl cmd_person(args: any, path: str) -> int {
    open_plan(path, False);
    person = find_person(args.name);
    print(f"person: {person.name}");
    print(f"teams: {', '.join([t.name for t in [person ->:MemberOf:->]]) or 'none'}");
    rows: list[list[str]] = [];
    for item in items() {
        if is_done(item) {
            continue;
        }
        if isinstance(item, Task) {
            if person in [item <-:Leads:<-] {
                rows.append([item.name, "lead"]);
            } elif person in [item <-:Helps:<-] {
                rows.append([item.name, "helper"]);
            }
        } elif isinstance(item, Approval) and person in [item <-:Approves:<-] {
            rows.append([item.name, "approver"]);
        }
    }
    print("open items:" if rows else "open items: none");
    for line in columns(rows) {
        print("  " + line);
    }
    return 0;
}

impl cmd_team(args: any, path: str) -> int {
    open_plan(path, False);
    team = find_team(args.name);
    print(f"team: {team.name}");
    members = [team <-:MemberOf:<-];
    print("members:" if members else "members: none");
    rows: list[list[str]] = [];
    for person in members {
        led = len([t for t in [person ->:Leads:->] if is_open(t)]);
        rows.append([person.name, f"leads {led} open {'item' if led == 1 else 'items'}"]);
    }
    for line in columns(rows) {
        print("  " + line);
    }
    return 0;
}

impl cmd_assign(args: any, path: str) -> int {
    open_plan(path, True);
    item = find_item(args.item);
    person = find_person(args.person);
    if not isinstance(item, Task) {
        raise PlanError(
            f"'{item.name}' is {'an approval' if isinstance(item, Approval) else 'a milestone'}: "
            f"only tasks have a lead and helpers",
        );
    }
    as_lead: bool = args.lead;
    if as_lead {
        lead = lead_of(item);
        if lead is not None and lead is not person {
            raise PlanError(f"{item.name} has lead {lead.name} already: unassign them first");
        }
        if lead is person {
            print(f"{person.name} leads {item.name} already");
            return 0;
        }
        person del ->:Helps:-> item;
        person +>:Leads:+> item;
        print(f"{person.name} now leads {item.name}");
    } else {
        if person in [item <-:Helps:<-] {
            print(f"{person.name} helps on {item.name} already");
            return 0;
        }
        person del ->:Leads:-> item;
        person +>:Helps:+> item;
        print(f"{person.name} now helps on {item.name}");
    }
    save_file(path);
    return 0;
}

impl cmd_unassign(args: any, path: str) -> int {
    open_plan(path, True);
    item = find_item(args.item);
    person = find_person(args.person);
    if not isinstance(item, Task) {
        raise PlanError(f"'{item.name}' is not a task: only tasks have a lead and helpers");
    }
    if person not in [item <-:Leads:<-] and person not in [item <-:Helps:<-] {
        raise PlanError(f"{person.name} is not on {item.name}");
    }
    person del ->:Leads:-> item;
    person del ->:Helps:-> item;
    save_file(path);
    print(f"{person.name} is off {item.name}");
    return 0;
}

impl cmd_wait(args: any, path: str) -> int {
    gap: int = args.gap;
    reason: str = args.reason;
    if gap < 0 {
        raise UsageError("--gap must be 0 working days or more");
    }
    open_plan(path, True);
    item = find_item(args.item);
    target = find_item(args.on);
    existing = [edge item ->:WaitsFor:-> target];
    if existing {
        existing[0].gap = gap;
        existing[0].reason = reason;
        save_file(path);
        print(f"{item.name} waits for {wait_text(target.name, existing[0])}");
        return 0;
    }
    cycle = loop_if_waits(item, target);
    if cycle {
        raise PlanError(
            f"{item.name} cannot wait for {target.name}: that would make a loop, "
            f"{loop_text(cycle)} (each waits for the next)",
        );
    }
    item +>:WaitsFor(gap=gap, reason=reason):+> target;
    save_file(path);
    print(f"{item.name} now waits for {wait_text(target.name, waits_for(item)[-1])}");
    return 0;
}

impl cmd_unwait(args: any, path: str) -> int {
    open_plan(path, True);
    item = find_item(args.item);
    target = find_item(args.on);
    if target not in [item ->:WaitsFor:->] {
        raise PlanError(f"{item.name} does not wait for {target.name}");
    }
    item del ->:WaitsFor:-> target;
    save_file(path);
    print(f"{item.name} no longer waits for {target.name}");
    return 0;
}

impl print_reached(found: list[Reached], none_text: str) {
    if not found {
        print(none_text);
        return;
    }
    rows: list[list[str]] = [];
    for r in found {
        rows.append([
            f"{r.steps} {'step' if r.steps == 1 else 'steps'}",
            r.item.name,
            kind_of(r.item),
            status_text(r.item),
        ]);
    }
    for line in columns(rows) {
        print(line);
    }
}

impl cmd_blocked_by(args: any, path: str) -> int {
    open_plan(path, False);
    item = find_item(args.item);
    print_reached(blocked_by(item), f"{item.name} waits for nothing");
    cycle = cycle_through(item);
    if cycle {
        print(f"note: {item.name} is in a loop, {loop_text(cycle)}: run `planboard check`");
    }
    return 0;
}

impl cmd_impact(args: any, path: str) -> int {
    open_plan(path, False);
    item = find_item(args.item);
    print_reached(impact_of(item), f"nothing waits for {item.name}");
    cycle = cycle_through(item);
    if cycle {
        print(f"note: {item.name} is in a loop, {loop_text(cycle)}: run `planboard check`");
    }
    return 0;
}

impl cmd_ready(args: any, path: str) -> int {
    open_plan(path, False);
    found = ready_items();
    if not found {
        print("no open item can start: each one waits for something open");
        return 0;
    }
    rows: list[list[str]] = [];
    for item in found {
        rows.append([item.name, kind_of(item), days_text(duration_of(item)), who_text(item)]);
    }
    for line in columns(rows) {
        print(line);
    }
    return 0;
}

impl cmd_unowned(args: any, path: str) -> int {
    open_plan(path, False);
    item = find_item(args.item);
    found = unowned_behind(item);
    if found is None {
        print(f"every open task {item.name} waits on has a lead");
        return 0;
    }
    print(
        f"{found.item.name}  {found.steps} {'step' if found.steps == 1 else 'steps'} back  open "
        f"task with no lead",
    );
    return 0;
}

impl parse_what_if(text: str) -> tuple[str, int] {
    (name, plus, count) = text.rpartition("+");
    if not plus or not name or not count.isdigit() {
        raise UsageError(f"--if takes ITEM+N, as build+3, not '{text}'");
    }
    return (name, int(count));
}

impl print_timeline(plan: Timeline) {
    if not plan.slots {
        print("nothing is open: every item is done");
        return;
    }
    rows: list[list[str]] = [];
    for slot in plan.slots {
        slack = "no slack" if slot.slack == 0 else f"slack {days_text(slot.slack)}";
        rows.append([
            "*" if slot.slack == 0 else " ",
            slot.item.name,
            kind_of(slot.item),
            plan.start_day(slot).isoformat(),
            plan.finish_day(slot).isoformat(),
            slack,
        ]);
    }
    for line in columns(rows) {
        print(line);
    }
    print(f"project finishes {plan.end_day().isoformat()}, after {days_text(plan.end)}");
    print("* marks the longest chain: those items have no room to slip");
}

impl cmd_schedule(args: any, path: str) -> int {
    loaded = open_plan(path, False);
    what_if: str | None = args.what_if;
    extra: dict[str, int] = {};
    if what_if is not None {
        (name, more) = parse_what_if(what_if);
        item = find_item(name);
        if is_done(item) {
            raise PlanError(f"{item.name} is done: it cannot slip");
        }
        before = schedule({});
        extra[item.name] = more;
        after = schedule(extra);
        print(
            f"project {loaded.project.name}, starting {loaded.project.start}, as if {item.name} "
            f"took {days_text(more)} more",
        );
        print_timeline(after);
        moved = after.end - before.end;
        if moved == 0 {
            print(f"the finish does not move: it stays {before.end_day().isoformat()}");
        } else {
            print(
                f"the finish moves by {days_text(moved)}: from {before.end_day().isoformat()} to "
                f"{after.end_day().isoformat()}",
            );
        }
        return 0;
    }
    plan = schedule(extra);
    print(f"project {loaded.project.name}, starting {loaded.project.start}");
    print_timeline(plan);
    return 0;
}

impl cmd_check(args: any, path: str) -> int {
    loaded = load_file(path);
    found = problems_in(loaded);
    for problem in found {
        print(problem);
    }
    if found {
        print(f"{path}: {len(found)} {'problem' if len(found) == 1 else 'problems'}");
        return 1;
    }
    counts = [
        (len(items()), "item", "items"),
        (len(people()), "person", "people"),
        (len(teams()), "team", "teams"),
    ];
    said = ", ".join([f"{n} {one if n == 1 else many}" for (n, one, many) in counts]);
    print(f"{path} is fine: {said}, no loops");
    return 0;
}
