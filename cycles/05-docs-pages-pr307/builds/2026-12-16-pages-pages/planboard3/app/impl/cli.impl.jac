impl make_parser -> any {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        help="the plan file (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(prog="planboard", description=ABOUT);
    p.add_argument(
        "--file",
        dest="top_file",
        metavar="FILE",
        default=None,
        help="the plan file (default: plan.json in the current folder)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", required=True);

    c = sub.add_parser(
        "init",
        parents=[common],
        help="start an empty plan",
        description="Start an empty plan with a project name and a start date.",
    );
    c.add_argument("name", help="the project's name");
    c.add_argument("start", help="the first day of the project, YYYY-MM-DD");
    c.add_argument("--force", action="store_true", help="replace a plan that is there already");

    c = sub.add_parser(
        "add",
        parents=[common],
        help="add a person, a team or a work item",
        description="Add a person, a team, or a work item: a task, an approval or a milestone. "
            "Names are letters, digits, '_', '.' and '-', and one name means one thing in a plan.",
    );
    kinds = c.add_subparsers(dest="kind", metavar="KIND", required=True);
    k = kinds.add_parser(
        "person", parents=[common], help="add a person", description="Add a person."
    );
    k.add_argument("name");
    k = kinds.add_parser("team", parents=[common], help="add a team", description="Add a team.");
    k.add_argument("name");
    k = kinds.add_parser(
        "task",
        parents=[common],
        help="add a task, with an estimate in working days",
        description="Add a task. A task has an estimate in working days.",
    );
    k.add_argument("name");
    k.add_argument("--estimate", "-e", type=int, required=True, help="working days, 1 or more");
    k.add_argument("--title", default="", help="what the task is, in words");
    k = kinds.add_parser(
        "approval",
        parents=[common],
        help="add an approval, with its approver",
        description="Add an approval. An approval takes 1 working day and has exactly one approver.",
    );
    k.add_argument("name");
    k.add_argument("--approver", "-a", required=True, help="the person who approves");
    k.add_argument("--title", default="", help="what is approved, in words");
    k = kinds.add_parser(
        "milestone",
        parents=[common],
        help="add a milestone",
        description="Add a milestone. A milestone takes no time, has nobody assigned, and is done "
            "as soon as everything it waits for is done.",
    );
    k.add_argument("name");
    k.add_argument("--title", default="", help="what the milestone marks, in words");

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
        "holiday",
        parents=[common],
        help="add a holiday, a weekday nobody works",
        description="Add a holiday: a weekday that is not a working day.",
    );
    c.add_argument("date", help="YYYY-MM-DD");
    c.add_argument("--name", default="", help="what the holiday is");

    c = sub.add_parser(
        "done",
        parents=[common],
        help="mark a task or an approval done",
        description="Mark a task or an approval done. A milestone is never marked by hand: it is "
            "done when everything it waits for is done.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "reopen",
        parents=[common],
        help="mark a task or an approval open again",
        description="Mark a task or an approval open again.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "assign",
        parents=[common],
        help="put a person on a task as lead or helper",
        description="Put a person on a task, as its lead (one at most) or as a helper (any number).",
    );
    c.add_argument("item");
    c.add_argument("person");
    c.add_argument(
        "--role", choices=["lead", "helper"], default="lead", help="lead (the default) or helper"
    );

    c = sub.add_parser(
        "unassign",
        parents=[common],
        help="take a person off a task",
        description="Take a person off a task.",
    );
    c.add_argument("item");
    c.add_argument("person");

    c = sub.add_parser(
        "wait",
        parents=[common],
        help="say that one item waits for another",
        description="Say that ITEM cannot start until OTHER is done, with an optional gap in "
            "working days after OTHER finishes and a reason. A wait that would make a loop is "
            "refused.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("other", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        help="working days between OTHER finishing and ITEM starting (default 0)",
    );
    c.add_argument("--reason", default="", help="why, in words: \"needs 2 days to cure\"");

    c = sub.add_parser(
        "unwait",
        parents=[common],
        help="say that an item no longer waits for another",
        description="Take away the wait of ITEM for OTHER.",
    );
    c.add_argument("item");
    c.add_argument("other");

    c = sub.add_parser(
        "list",
        parents=[common],
        help="list items, people, teams or holidays",
        description="List the plan's items, people, teams or holidays, one a line.",
    );
    c.add_argument("what", choices=["items", "people", "teams", "holidays"]);
    c.add_argument("--open", action="store_true", help="items: only the open ones");

    c = sub.add_parser(
        "show",
        parents=[common],
        help="show an item, a person or a team",
        description="Show everything known about an item (what it waits for, what waits for it, "
            "who is on it), a person (their teams and open items) or a team (its members and how "
            "many open items each leads).",
    );
    c.add_argument("name");

    c = sub.add_parser(
        "blocked-by",
        parents=[common],
        help="everything that has to finish before ITEM can start",
        description="List everything that has to finish before ITEM can start, however far back, "
            "nearest first, each with how many steps away it is.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "impact",
        parents=[common],
        help="everything that moves if ITEM slips",
        description="List everything that moves if ITEM slips, however far forward, nearest first, "
            "each with how many steps away it is.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "ready",
        parents=[common],
        help="the open items that could start today",
        description="List the open items that could start today, because everything they wait for "
            "is done.",
    );

    c = sub.add_parser(
        "unowned",
        parents=[common],
        help="the nearest open item ITEM waits on that has no lead",
        description="Find the nearest item that ITEM waits on, directly or not, that is open and "
            "has no lead (no approver, for an approval). Milestones need no lead.",
    );
    c.add_argument("item");

    c = sub.add_parser(
        "schedule",
        parents=[common],
        help="earliest dates of every open item, and the project finish",
        description="Show the earliest start and finish of every open item, from the project start "
            "date, the estimates, the gaps and the working days (Monday to Friday, less the plan's "
            "holidays), and the date the project finishes. Items marked * are on the longest "
            "chain: they have no room to slip.",
    );
    c.add_argument(
        "--if",
        dest="what_if",
        metavar="ITEM+N",
        default=None,
        help="schedule as if ITEM took N more working days, and say how far the finish moves",
    );

    c = sub.add_parser(
        "check",
        parents=[common],
        help="report every problem in a plan file",
        description="Read the plan file, which may have been edited by hand, and report every "
            "problem: loops, approvals with no approver or with an estimate, milestones with "
            "people, names that do not exist. Exit status 1 when there is any.",
    );
    return p;
}

impl run(argv: list[str]) -> Outcome {
    parser = make_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code: any = e.code;
        return Outcome(code=code if isinstance(code, int) else 2);
    }
    out = Outcome();
    try {
        dispatch(args, out);
    } except UsageError as e {
        parser.print_usage();
        out.code = 2;
        out.error = f"planboard: error: {e}";
    } except PlanError as e {
        out.code = 1;
        out.error = f"planboard: {e}";
    }
    return out;
}

impl dispatch(args: any, out: Outcome) {
    command: str = args.command;
    chosen: any = getattr(args, "file", None);
    if chosen is None {
        chosen = args.top_file;
    }
    path: str = chosen if chosen is not None else "plan.json";
    clear_plan();
    if command == "init" {
        do_init(path, args.name, args.start, args.force, out);
        return;
    }
    if command == "check" {
        do_check(path, out);
        return;
    }
    problems = read_plan(path);
    if problems {
        raise PlanError(
            f"{path} is not a valid plan: {problems[0]}\n`planboard check` lists them all"
        );
    }
    changed = True;
    if command == "add" {
        do_add(args, out);
    } elif command == "join" {
        do_join(args.person, args.team, out);
    } elif command == "leave" {
        do_leave(args.person, args.team, out);
    } elif command == "holiday" {
        do_holiday(args.date, args.name, out);
    } elif command == "done" {
        do_done(args.item, True, out);
    } elif command == "reopen" {
        do_done(args.item, False, out);
    } elif command == "assign" {
        do_assign(args.item, args.person, args.role, out);
    } elif command == "unassign" {
        do_unassign(args.item, args.person, out);
    } elif command == "wait" {
        do_wait(args.item, args.other, args.gap, args.reason, out);
    } elif command == "unwait" {
        do_unwait(args.item, args.other, out);
    } else {
        changed = False;
        if command == "list" {
            do_list(args.what, args.open, out);
        } elif command == "show" {
            do_show(args.name, out);
        } elif command == "blocked-by" {
            do_blocked_by(args.item, out);
        } elif command == "impact" {
            do_impact(args.item, out);
        } elif command == "ready" {
            do_ready(out);
        } elif command == "unowned" {
            do_unowned(args.item, out);
        } elif command == "schedule" {
            do_schedule(args.what_if, out);
        }
    }
    if changed {
        save_plan(path);
    }
}

impl checked_name(called: str) -> str {
    if not valid_name(called) {
        raise UsageError(
            f"'{called}' is not a name: use letters, digits, '_', '.' and '-', starting with a "
            f"letter or digit",
        );
    }
    return called;
}

impl checked_date(text: str) -> str {
    if parse_date(text) is None {
        raise UsageError(f"'{text}' is not a date: write it YYYY-MM-DD");
    }
    return text;
}

impl do_init(path: str, called: str, start: str, force: bool, out: Outcome) {
    if called.strip() == "" {
        raise UsageError("the project needs a name");
    }
    checked_date(start);
    if os.path.exists(path) and not force {
        raise PlanError(f"{path} is there already; use --force to replace it");
    }
    new_plan(called, start);
    save_plan(path);
    out.lines.append(f"started plan '{called}' in {path}, starting {day_text(start)}");
}

impl day_text(text: str) -> str {
    d = parse_date(text);
    if d is None {
        return text;
    }
    return d.strftime("%a %Y-%m-%d");
}

impl do_add(args: any, out: Outcome) {
    kind: str = args.kind;
    called = checked_name(args.name);
    if name_taken(called) {
        raise PlanError(f"the name '{called}' is already used in this plan");
    }
    if kind == "person" {
        root ++> Person(name=called);
    } elif kind == "team" {
        root ++> Team(name=called);
    } elif kind == "task" {
        est: int = args.estimate;
        if est < 1 {
            raise UsageError("a task's estimate is 1 working day or more");
        }
        root ++> Task(name=called, title=args.title, estimate=est);
    } elif kind == "approval" {
        who = person(args.approver);
        ap = root ++> Approval(name=called, title=args.title);
        who +>:Approves:+> ap;
    } else {
        root ++> Milestone(name=called, title=args.title);
    }
    out.lines.append(f"added {kind} '{called}'");
}

impl do_join(who_name: str, team_name: str, out: Outcome) {
    who = person(who_name);
    tm = team(team_name);
    if who in [tm ->:Member:->] {
        out.lines.append(f"'{who.name}' is in team '{tm.name}' already");
        return;
    }
    tm +>:Member:+> who;
    out.lines.append(f"'{who.name}' joined team '{tm.name}'");
}

impl do_leave(who_name: str, team_name: str, out: Outcome) {
    who = person(who_name);
    tm = team(team_name);
    if who not in [tm ->:Member:->] {
        raise PlanError(f"'{who.name}' is not in team '{tm.name}'");
    }
    tm del ->:Member:-> who;
    out.lines.append(f"'{who.name}' left team '{tm.name}'");
}

impl do_holiday(text: str, label: str, out: Outcome) {
    checked_date(text);
    project().holidays[text] = label;
    out.lines.append(f"added holiday {day_text(text)}{' ' + label if label else ''}");
}

impl do_done(called: str, finished: bool, out: Outcome) {
    it = item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done, and is "
            f"never marked by hand",
        );
    }
    if it.done == finished {
        out.lines.append(f"'{it.name}' is {status_of(it)} already");
        return;
    }
    it.done = finished;
    out.lines.append(f"'{it.name}' is now {status_of(it)}");
}

impl item_line(it: Item) -> str {
    parts = [it.name, kind_of(it), status_of(it)];
    if isinstance(it, Task) {
        parts.append(f"{it.estimate}d");
        ld = lead_of(it);
        parts.append(f"lead {ld.name}" if ld is not None else "no lead");
    } elif isinstance(it, Approval) {
        ap = approver_of(it);
        parts.append("1d");
        parts.append(f"approver {ap.name}" if ap is not None else "no approver");
    } else {
        parts.append("0d");
    }
    if it.title {
        parts.append(f"\"{it.title}\"");
    }
    return "  ".join(parts);
}

impl do_list(what: str, only_open: bool, out: Outcome) {
    if what == "items" {
        for it in all_items() {
            if only_open and is_done(it) {
                continue;
            }
            out.lines.append(item_line(it));
        }
    } elif what == "people" {
        for p in all_people() {
            teams = [t.name for t in all_teams() if p in [t ->:Member:->]];
            out.lines.append(f"{p.name}  teams: {', '.join(teams) if teams else '-'}");
        }
    } elif what == "teams" {
        for t in all_teams() {
            members = [p.name for p in [t ->:Member:->]];
            out.lines.append(f"{t.name}  members: {', '.join(members) if members else '-'}");
        }
    } else {
        hol = project().holidays;
        for d in sorted(hol.keys()) {
            out.lines.append(f"{day_text(d)}{'  ' + hol[d] if hol[d] else ''}");
        }
    }
    if not out.lines {
        out.lines.append(f"no {what}{' open' if only_open and what == 'items' else ''}");
    }
}

impl do_show(called: str, out: Outcome) {
    it = find_item(called);
    if it is not None {
        show_item(it, out);
        return;
    }
    who = find_person(called);
    if who is not None {
        show_person(who, out);
        return;
    }
    tm = find_team(called);
    if tm is not None {
        show_team(tm, out);
        return;
    }
    raise PlanError(f"no item, person or team named '{called}'");
}

impl wait_line(other: Item, gap: int, reason: str) -> str {
    line = f"  {other.name}  {kind_of(other)}  {status_of(other)}";
    if gap {
        line += f"  gap {gap}d";
    }
    if reason {
        line += f"  \"{reason}\"";
    }
    return line;
}

impl show_item(it: Item, out: Outcome) {
    out.lines.append(f"{it.name}: {kind_of(it)}, {status_of(it)}");
    if it.title {
        out.lines.append(f"title: {it.title}");
    }
    if isinstance(it, Task) {
        out.lines.append(f"estimate: {it.estimate} working day{'' if it.estimate == 1 else 's'}");
        ld = lead_of(it);
        out.lines.append(f"lead: {ld.name if ld is not None else '-'}");
        hs = helpers_of(it);
        out.lines.append(f"helpers: {', '.join([h.name for h in hs]) if hs else '-'}");
    } elif isinstance(it, Approval) {
        out.lines.append("takes: 1 working day");
        ap = approver_of(it);
        out.lines.append(f"approver: {ap.name if ap is not None else '-'}");
    } else {
        out.lines.append("takes: no time; done when everything it waits for is done");
    }
    befores = waits_for(it);
    out.lines.append(f"waits for: {len(befores)}");
    for w in befores {
        out.lines.append(wait_line(w.other, w.gap, w.reason));
    }
    afters = waited_by(it);
    out.lines.append(f"waited for by: {len(afters)}");
    for w in afters {
        out.lines.append(wait_line(w.other, w.gap, w.reason));
    }
}

impl show_person(who: Person, out: Outcome) {
    out.lines.append(f"{who.name}: person");
    teams = [t.name for t in all_teams() if who in [t ->:Member:->]];
    out.lines.append(f"teams: {', '.join(teams) if teams else '-'}");
    work = open_work(who);
    out.lines.append(f"open items: {len(work)}");
    for (it, role) in work {
        out.lines.append(f"  {it.name}  {kind_of(it)}  {role}");
    }
}

impl open_work(who: Person) -> list[tuple[Item, str]] {
    work: list[tuple[Item, str]] = [];
    for tk in [who ->:Works:->] {
        if not is_done(tk) {
            for e in [edge who ->:Works:-> tk] {
                work.append((tk, e.role));
            }
        }
    }
    for ap in [who ->:Approves:->] {
        if not is_done(ap) {
            work.append((ap, "approver"));
        }
    }
    return work;
}

impl show_team(tm: Team, out: Outcome) {
    members = [tm ->:Member:->];
    out.lines.append(f"{tm.name}: team of {len(members)}");
    for p in members {
        leads = len([w for w in open_work(p) if w[1] == "lead"]);
        out.lines.append(f"  {p.name}  leads {leads} open item{'' if leads == 1 else 's'}");
    }
}

impl do_assign(called: str, who_name: str, role: str, out: Outcome) {
    it = item(called);
    who = person(who_name);
    if not isinstance(it, Task) {
        if isinstance(it, Approval) {
            raise PlanError(
                f"'{it.name}' is an approval: its one approver is set when it is added"
            );
        }
        raise PlanError(f"'{it.name}' is a milestone: nobody is assigned to a milestone");
    }
    for e in [edge who ->:Works:-> it] {
        raise PlanError(f"'{who.name}' is on '{it.name}' already, as {e.role}");
    }
    if role == "lead" {
        ld = lead_of(it);
        if ld is not None {
            raise PlanError(
                f"'{it.name}' has a lead already: '{ld.name}'. A task has one lead at most"
            );
        }
    }
    who +>:Works(role=role):+> it;
    out.lines.append(f"'{who.name}' is on '{it.name}' as {role}");
}

impl do_unassign(called: str, who_name: str, out: Outcome) {
    it = item(called);
    who = person(who_name);
    if not isinstance(it, Task) or it not in [who ->:Works:->] {
        raise PlanError(f"'{who.name}' is not on '{it.name}'");
    }
    who del ->:Works:-> it;
    out.lines.append(f"'{who.name}' is off '{it.name}'");
}

impl do_wait(called: str, other_name: str, gap: int, reason: str, out: Outcome) {
    if gap < 0 {
        raise UsageError("a gap is 0 working days or more");
    }
    it = item(called);
    other = item(other_name);
    if other in [it ->:Waits:->] {
        raise PlanError(f"'{it.name}' waits for '{other.name}' already");
    }
    loop = loop_if_waits(it, other);
    if loop {
        raise PlanError(
            f"refused: '{it.name}' waiting for '{other.name}' would make a loop: "
            f"{' -> '.join(loop)} (-> means waits for)",
        );
    }
    it +>:Waits(gap=gap, reason=reason):+> other;
    line = f"'{it.name}' waits for '{other.name}'";
    if gap {
        line += f", with a gap of {gap} working day{'' if gap == 1 else 's'}";
    }
    if reason {
        line += f": {reason}";
    }
    out.lines.append(line);
}

impl do_unwait(called: str, other_name: str, out: Outcome) {
    it = item(called);
    other = item(other_name);
    if other not in [it ->:Waits:->] {
        raise PlanError(f"'{it.name}' does not wait for '{other.name}'");
    }
    it del ->:Waits:-> other;
    out.lines.append(f"'{it.name}' no longer waits for '{other.name}'");
}

impl do_check(path: str, out: Outcome) {
    problems = read_plan(path);
    for loop in find_loops() {
        problems.append(f"loop: {' -> '.join(loop)} (-> means waits for)");
    }
    if not problems {
        out.lines.append(f"{path}: no problems");
        return;
    }
    for p in problems {
        out.lines.append(p);
    }
    out.lines.append(f"{path}: {len(problems)} problem{'' if len(problems) == 1 else 's'}");
    out.code = 1;
}

impl step_line(s: Step) -> str {
    return f"  {s.steps}  {s.item.name}  {kind_of(s.item)}  {status_of(s.item)}";
}

impl loop_note(it: Item, out: Outcome) {
    loop = loop_through(it);
    if loop {
        out.lines.append(
            f"note: '{it.name}' is in a loop: {' -> '.join(loop)} (-> means waits for); `planboard "
            f"unwait` breaks it",
        );
    }
}

impl do_blocked_by(called: str, out: Outcome) {
    it = item(called);
    found = upstream(it);
    if not found {
        out.lines.append(f"'{it.name}' waits for nothing");
    } else {
        left = len([s for s in found if not is_done(s.item)]);
        out.lines.append(
            f"'{it.name}' waits for {len(found)} item{'' if len(found) == 1 else 's'}, {left} "
            f"still open; nearest first, with steps away:",
        );
        for s in found {
            out.lines.append(step_line(s));
        }
    }
    loop_note(it, out);
}

impl do_impact(called: str, out: Outcome) {
    it = item(called);
    found = [s for s in downstream(it) if not is_done(s.item)];
    if not found {
        out.lines.append(f"nothing moves if '{it.name}' slips");
    } else {
        out.lines.append(
            f"if '{it.name}' slips, {len(found)} item{'' if len(found) == 1 else 's'} move; "
            f"nearest first, with steps away:",
        );
        for s in found {
            out.lines.append(step_line(s));
        }
    }
    loop_note(it, out);
}

impl do_ready(out: Outcome) {
    found = ready_items();
    if not found {
        out.lines.append("nothing is ready to start");
        return;
    }
    for it in found {
        out.lines.append(item_line(it));
    }
}

impl do_unowned(called: str, out: Outcome) {
    it = item(called);
    found = nearest_unowned(it);
    if found is None {
        out.lines.append(f"every open item '{it.name}' waits on has a lead");
        return;
    }
    what = "approver" if isinstance(found.item, Approval) else "lead";
    out.lines.append(
        f"{found.item.name}  {kind_of(found.item)}  open, no {what}  {found.steps} "
        f"step{'' if found.steps == 1 else 's'} away",
    );
}

impl columns(rows: list[list[str]]) -> list[str] {
    widths: list[int] = [];
    for row in rows {
        for (i, cell) in enumerate(row) {
            if i == len(widths) {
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

impl plural(n: int, word: str) -> str {
    return f"{n} {word}{'' if n == 1 else 's'}";
}

impl timeline_lines(tl: Timeline, out: Outcome) {
    cal = tl.calendar;
    proj = project();
    if not tl.slots {
        out.lines.append(f"{proj.name}: nothing is open, so nothing is left to schedule");
        return;
    }
    fmt = "%a %Y-%m-%d";
    out.lines.append(
        f"{proj.name}: starts {cal.day(0).strftime(fmt)}, finishes "
        f"{tl.finish_date().strftime(fmt)}, {plural(tl.end, 'working day')}",
    );
    out.lines.append("* marks the longest chain: items with no room to slip");
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "days", "slack"]];
    for s in tl.slots {
        rows.append([
            "*" if s.critical() else "",
            s.item.name,
            kind_of(s.item),
            s.start_date(cal).strftime(fmt),
            s.finish_date(cal).strftime(fmt),
            str(s.length),
            str(s.slack()),
        ]);
    }
    for line in columns(rows) {
        out.lines.append(line);
    }
}

impl do_schedule(what_if: str | None, out: Outcome) {
    if what_if is None {
        timeline_lines(timeline({}), out);
        return;
    }
    (called, more) = parse_what_if(what_if);
    it = item(called);
    if is_done(it) {
        raise PlanError(f"'{it.name}' is done, so it cannot slip");
    }
    before = timeline({});
    after = timeline({it.name: more});
    out.lines.append(f"as if '{it.name}' took {plural(more, 'more working day')}:");
    timeline_lines(after, out);
    moved = after.end - before.end;
    fmt = "%a %Y-%m-%d";
    if moved == 0 {
        s = before.slot_of(it.name);
        room = s.slack() if s is not None else 0;
        out.lines.append(
            f"the finish does not move: it stays {before.finish_date().strftime(fmt)} ('{it.name}' "
            f"has {plural(room, 'working day')} of room)",
        );
    } else {
        out.lines.append(
            f"the finish moves {plural(moved, 'working day')}, from "
            f"{before.finish_date().strftime(fmt)} to {after.finish_date().strftime(fmt)}",
        );
    }
}
