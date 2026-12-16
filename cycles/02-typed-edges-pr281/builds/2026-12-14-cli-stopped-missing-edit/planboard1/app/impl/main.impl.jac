impl file_option(p: argparse.ArgumentParser, top: bool) {
    if top {
        p.add_argument(
            "--file",
            default="plan.json",
            metavar="PATH",
            help="the plan file to use (default: plan.json in the current folder)",
        );
    } else {
        p.add_argument(
            "--file",
            default=argparse.SUPPRESS,
            metavar="PATH",
            help="the plan file to use (default: plan.json in the current folder)",
        );
    }
}

impl command(subs: any, called: str, summary: str, detail: str) -> argparse.ArgumentParser {
    p: argparse.ArgumentParser = subs.add_parser(called, help=summary, description=detail);
    file_option(p, False);
    return p;
}

impl make_parser -> argparse.ArgumentParser {
    top = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan in a JSON file and answer questions about it: what holds "
            "an item up, what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what one command takes.",
    );
    file_option(top, True);
    subs = top.add_subparsers(dest="command", metavar="COMMAND");
    p = command(
        subs,
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to overwrite a plan "
        "that exists, unless --force is given.",
    );
    p.add_argument("project", help="the project's name");
    p.add_argument("--start", required=True, metavar="YYYY-MM-DD", help="the date work starts");
    p.add_argument("--force", action="store_true", help="replace a plan file that exists");
    p = command(
        subs,
        "add",
        "add a work item, a person or a team",
        "Add a work item (task, approval or milestone), a person or a team. Every name in a plan "
        "is used once.",
    );
    kinds = p.add_subparsers(dest="kind", metavar="KIND", required=True);
    k: argparse.ArgumentParser = kinds.add_parser(
        "task",
        help="a piece of work with an estimate in working days",
        description="Add a task: work with an estimate in working days.",
    );
    file_option(k, False);
    k.add_argument("name", help="the task's name");
    k.add_argument(
        "--days",
        type=int,
        required=True,
        metavar="N",
        help="the estimate in working days (1 or more)",
    );
    k = kinds.add_parser(
        "approval",
        help="a sign-off: one approver, always 1 working day",
        description="Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    file_option(k, False);
    k.add_argument("name", help="the approval's name");
    k.add_argument("--approver", required=True, metavar="PERSON", help="the person who approves");
    k = kinds.add_parser(
        "milestone",
        help="a point in time: no estimate, nobody assigned",
        description="Add a milestone: it takes no time, has nobody assigned, and is done as soon "
            "as everything it waits for is done.",
    );
    file_option(k, False);
    k.add_argument("name", help="the milestone's name");
    k = kinds.add_parser(
        "person", help="someone who works on the plan", description="Add a person."
    );
    file_option(k, False);
    k.add_argument("name", help="the person's name");
    k = kinds.add_parser(
        "team",
        help="a group of people",
        description="Add a team. Put people in it with `planboard join`.",
    );
    file_option(k, False);
    k.add_argument("name", help="the team's name");
    p = command(
        subs,
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    p.add_argument("person");
    p.add_argument("team");
    p = command(subs, "leave", "take a person out of a team", "Take a person out of a team.");
    p.add_argument("person");
    p.add_argument("team");
    p = command(
        subs,
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval as done. A milestone cannot be marked: it is done when "
        "everything it waits for is done.",
    );
    p.add_argument("item");
    p.add_argument("--undo", action="store_true", help="mark it open again");
    p = command(
        subs,
        "list",
        "list items, people, teams or holidays",
        "List the plan's items, people, teams or holidays, one a line.",
    );
    p.add_argument("what", choices=["items", "people", "teams", "holidays"]);
    p = command(
        subs,
        "show",
        "show one item, person or team",
        "Show one item, person or team with everything known about it.",
    );
    p.add_argument("what", choices=["item", "person", "team"]);
    p.add_argument("name");
    return top;
}

impl pad(text: str, width: int) -> str {
    return text + " " * max(0, width - len(text));
}

impl widest(names: list[str]) -> int {
    return max([len(n) for n in names] + [1]);
}

impl state_of(i: Item) -> str {
    return "done" if is_done(i) else "open";
}

impl who_on(i: Item) -> str {
    if isinstance(i, Task) {
        lead = lead_of(i);
        parts: list[str] = [];
        if lead is not None {
            parts.append(f"lead {lead.name}");
        }
        helpers = helpers_of(i);
        if helpers {
            parts.append("helpers " + ", ".join([h.name for h in helpers]));
        }
        return "; ".join(parts) if parts else "no lead";
    }
    if isinstance(i, Approval) {
        appr = approver_of(i);
        return f"approver {appr.name}" if appr is not None else "no approver";
    }
    return "";
}

impl estimate_text(i: Item) -> str {
    if isinstance(i, Task) {
        return f"{i.estimate}d";
    }
    if isinstance(i, Approval) {
        return "1d";
    }
    return "-";
}

impl list_items -> list[str] {
    items = all_items();
    if not items {
        return ["no items yet"];
    }
    w = widest([i.name for i in items]);
    return [
        f"{pad(i.name, w)}  {pad(i.kind(), 9)}  {pad(estimate_text(i), 4)}  {state_of(i)}  "
        f"{who_on(i)}".rstrip()
        for i in items
    ];
}

impl list_people -> list[str] {
    people = all_people();
    if not people {
        return ["no people yet"];
    }
    w = widest([p.name for p in people]);
    lines: list[str] = [];
    for p in people {
        teams = [t.name for t in teams_of(p)];
        lines.append(f"{pad(p.name, w)}  {', '.join(teams) if teams else '(no team)'}");
    }
    return lines;
}

impl list_teams -> list[str] {
    teams = all_teams();
    if not teams {
        return ["no teams yet"];
    }
    w = widest([t.name for t in teams]);
    lines: list[str] = [];
    for t in teams {
        members = [m.name for m in members_of(t)];
        lines.append(f"{pad(t.name, w)}  {', '.join(members) if members else '(no members)'}");
    }
    return lines;
}

impl open_roles(p: Person) -> list[tuple[Item, str]] {
    found: list[tuple[Item, str]] = [];
    for i in all_items() {
        if is_done(i) {
            continue;
        }
        if isinstance(i, Task) {
            if lead_of(i) is p {
                found.append((i, "lead"));
            } elif p in helpers_of(i) {
                found.append((i, "helper"));
            }
        } elif isinstance(i, Approval) and approver_of(i) is p {
            found.append((i, "approver"));
        }
    }
    return found;
}

impl show_item(i: Item) -> list[str] {
    lines = [f"{i.name}: {i.kind()}"];
    if isinstance(i, Task) {
        lines.append(f"  estimate: {i.estimate} working days");
    } elif isinstance(i, Approval) {
        lines.append("  takes: 1 working day");
    } else {
        lines.append("  takes: no time");
    }
    if isinstance(i, Milestone) {
        lines.append(
            f"  state: {state_of(i)} (a milestone is done when everything it waits for is done)"
        );
    } else {
        lines.append(f"  state: {state_of(i)}");
    }
    if isinstance(i, Task) {
        lead = lead_of(i);
        lines.append(f"  lead: {lead.name if lead is not None else '(none)'}");
        helpers = helpers_of(i);
        lines.append(f"  helpers: {', '.join([h.name for h in helpers]) if helpers else '(none)'}");
    } elif isinstance(i, Approval) {
        appr = approver_of(i);
        lines.append(f"  approver: {appr.name if appr is not None else '(none)'}");
    }
    return lines;
}

impl show_person(p: Person) -> list[str] {
    lines = [f"{p.name}: person"];
    teams = [t.name for t in teams_of(p)];
    lines.append(f"  teams: {', '.join(teams) if teams else '(none)'}");
    roles = open_roles(p);
    if roles {
        lines.append("  open items:");
        for (i, role) in roles {
            lines.append(f"    {i.name} ({i.kind()}) as {role}");
        }
    } else {
        lines.append("  open items: (none)");
    }
    return lines;
}

impl show_team(t: Team) -> list[str] {
    lines = [f"{t.name}: team"];
    members = members_of(t);
    if not members {
        lines.append("  members: (none)");
        return lines;
    }
    lines.append("  members, with how many open items each leads:");
    w = widest([m.name for m in members]);
    for m in members {
        leads = len([r for r in open_roles(m) if r[1] == "lead"]);
        lines.append(f"    {pad(m.name, w)}  {leads}");
    }
    return lines;
}

impl dispatch(cmd: str, args: any, path: str) -> list[str] {
    if cmd == "init" {
        start: str = args.start;
        if parse_date(start) is None {
            raise UsageError(f"--start {start} is not a date (YYYY-MM-DD)");
        }
        if os.path.exists(path) and not args.force {
            raise PlanError(f"{path} already exists; pass --force to replace it");
        }
        new_plan(str(args.project), start);
        save(path);
        return [f"started plan '{args.project}' in {path}, starting {start}"];
    }
    load(path);
    out: list[str] = [];
    if cmd == "add" {
        kind: str = args.kind;
        called: str = args.name;
        if kind == "task" {
            days: int = args.days;
            add_task(called, days);
            out.append(f"added task {called} ({days} working days)");
        } elif kind == "approval" {
            who = find_person(str(args.approver));
            add_approval(called, who);
            out.append(f"added approval {called}, approved by {who.name}");
        } elif kind == "milestone" {
            add_milestone(called);
            out.append(f"added milestone {called}");
        } elif kind == "person" {
            add_person(called);
            out.append(f"added person {called}");
        } else {
            add_team(called);
            out.append(f"added team {called}");
        }
    } elif cmd == "join" {
        who = find_person(str(args.person));
        team = find_team(str(args.team));
        join_team(who, team);
        out.append(f"{who.name} is now in {team.name}");
    } elif cmd == "leave" {
        who = find_person(str(args.person));
        team = find_team(str(args.team));
        leave_team(who, team);
        out.append(f"{who.name} is no longer in {team.name}");
    } elif cmd == "done" {
        item = find_item(str(args.item));
        undo: bool = args.undo;
        mark_done(item, not undo);
        out.append(f"{item.name} is {'open again' if undo else 'done'}");
    } elif cmd == "list" {
        what: str = args.what;
        if what == "items" {
            return list_items();
        } elif what == "people" {
            return list_people();
        } elif what == "teams" {
            return list_teams();
        }
        days_off = plan_node().holidays;
        return days_off or ["no holidays"];
    } elif cmd == "show" {
        what: str = args.what;
        called = str(args.name);
        if what == "item" {
            return show_item(find_item(called));
        } elif what == "person" {
            return show_person(find_person(called));
        }
        return show_team(find_team(called));
    }
    save(path);
    return out;
}

impl execute(argv: list[str]) -> Outcome {
    parser = make_parser();
    result = Outcome();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        result.status = 0 if e.code in (0, None) else 2;
        return result;
    }
    cmd = args.command;
    if cmd is None {
        result.err = parser.format_help().rstrip("\n").split("\n");
        result.status = 2;
        return result;
    }
    path: str = args.file;
    try {
        result.out = dispatch(str(cmd), args, path);
    } except UsageError as e {
        result.err = [f"planboard {cmd}: error: {e}"];
        result.status = 2;
    } except PlanError as e {
        result.err = [f"planboard: {e}"];
        result.status = 1;
    }
    return result;
}
