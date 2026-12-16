impl spec_for(called: str) -> Spec | None {
    for s in SPECS {
        if s.name == called {
            return s;
        }
    }
    return None;
}

impl tool_help -> list[str] {
    lines = TOOL_HELP.split("\n");
    lines.append("");
    lines.append("Commands:");
    width = max([len(s.name) for s in SPECS]);
    for s in SPECS {
        lines.append(f"  {s.name.ljust(width)}  {s.summary}");
    }
    return lines;
}

impl command_help(s: Spec) -> list[str] {
    lines = [
        f"Usage: planboard [--file PLAN] {s.usage}",
        "",
        s.summary[0].upper() + s.summary[1:] + ".",
    ];
    if s.details {
        lines.append("");
        lines.extend(s.details.split("\n"));
    }
    return lines;
}

impl parse_args(argv: list[str]) -> Args {
    a = Args();
    s: Spec | None = None;
    i = 0;
    while i < len(argv) {
        word = argv[i];
        i += 1;
        if word in ["-h", "--help"] {
            a.help = True;
            continue;
        }
        if word == "--file" or word.startswith("--file=") {
            if word == "--file" {
                if i >= len(argv) {
                    raise UsageError("--file needs a file name");
                }
                a.file = argv[i];
                i += 1;
            } else {
                a.file = word[len("--file="):];
            }
            if not a.file {
                raise UsageError("--file needs a file name");
            }
            continue;
        }
        if word.startswith("--") and len(word) > 2 {
            (opt, eq, value) = word.partition("=");
            if s is None {
                raise UsageError(f"unknown option {opt}");
            }
            if opt not in s.options {
                raise UsageError(f"{s.name} has no option {opt}");
            }
            if s.options[opt] {
                if not eq {
                    if i >= len(argv) {
                        raise UsageError(f"{opt} needs a value");
                    }
                    value = argv[i];
                    i += 1;
                }
            } elif eq {
                raise UsageError(f"{opt} takes no value");
            }
            a.opts[opt] = value;
            continue;
        }
        if s is None {
            s = spec_for(word);
            if s is None {
                raise UsageError(
                    f"unknown command '{word}': 'planboard --help' lists the commands"
                );
            }
            a.command = word;
            continue;
        }
        a.pos.append(word);
    }
    if a.help {
        return a;
    }
    if s is None {
        raise UsageError("no command given: 'planboard --help' lists the commands");
    }
    if len(a.pos) != len(s.args) {
        raise UsageError(
            f"{s.name} takes {len(s.args)} argument{'' if len(s.args) == 1 else 's'} "
                + f"({' '.join(s.args) or 'none'}), not {len(a.pos)}: usage: planboard {s.usage}",
        );
    }
    return a;
}

impl execute(argv: list[str]) -> Outcome {
    result = Outcome();
    try {
        a = parse_args(argv);
        if a.help {
            s = spec_for(a.command);
            result.out = tool_help() if s is None else command_help(s);
            return result;
        }
        s = spec_for(a.command);
        if s is None {
            raise UsageError("no command given");
        }
        if a.command == "check" {
            return cmd_check(a.file);
        }
        if s.loads {
            b = load_board(a.file);
            result.out = dispatch(a, b, result.err);
        } else {
            b = start_plan(a);
            result.out = [f"Started plan '{b.project}' at {a.file}, starting {b.start}."];
        }
        if s.saves {
            save_board(b, a.file);
        }
    } except UsageError as e {
        result.code = 2;
        result.err = [f"planboard: {e}"];
    } except PlanError as e {
        result.code = 1;
        result.err = [f"planboard: {e}"];
    }
    return result;
}

impl start_plan(a: Args) -> Board {
    called = a.pos[0];
    check_name(called, "a project");
    start = date.today().isoformat();
    if "--start" in a.opts {
        start = parse_date(a.opts["--start"]).isoformat();
    }
    if os.path.exists(a.file) and "--force" not in a.opts {
        raise PlanError(f"there is a plan at {a.file} already: give --force to replace it");
    }
    return new_board(called, start);
}

impl dispatch(a: Args, b: Board, notes: list[str]) -> list[str] {
    p = a.pos;
    match a.command {
        case "add-person":
            check_name(p[0], "a person");
            b.add_person(p[0]);
            return [f"Added person {p[0]}."];
        case "add-team":
            check_name(p[0], "a team");
            b.add_team(p[0]);
            return [f"Added team {p[0]}."];
        case "join":
            who = b.person(p[0]);
            team = b.team(p[1]);
            if team in [who ->:MemberOf:->] {
                return [f"{who.name} is in team {team.name} already."];
            }
            who +>:MemberOf:+> team;
            return [f"{who.name} is now in team {team.name}."];
        case "leave":
            who = b.person(p[0]);
            team = b.team(p[1]);
            if team not in [who ->:MemberOf:->] {
                raise PlanError(f"{who.name} is not in team {team.name}");
            }
            who del ->:MemberOf:-> team;
            return [f"{who.name} has left team {team.name}."];
        case "add-task":
            check_name(p[0], "an item");
            days = parse_days(p[1], "an estimate");
            if days < 1 {
                raise UsageError("a task's estimate is 1 working day or more");
            }
            b.add_item(Task(name=p[0], estimate=days));
            return [f"Added task {p[0]}, {days} working day{'' if days == 1 else 's'}."];
        case "add-approval":
            check_name(p[0], "an item");
            approver = b.person(p[1]);
            it = b.add_item(Approval(name=p[0]));
            approver +>:Approves:+> it;
            return [f"Added approval {p[0]}, approved by {approver.name}."];
        case "add-milestone":
            check_name(p[0], "an item");
            b.add_item(Milestone(name=p[0]));
            return [f"Added milestone {p[0]}."];
        case "done":
            return mark_done(b, p[0], True);
        case "reopen":
            return mark_done(b, p[0], False);
        case "holiday":
            day = parse_date(p[0]).isoformat();
            if day in b.holidays {
                return [f"{day} is a holiday already."];
            }
            b.holidays.append(day);
            return [f"Added holiday {day}."];
        case "holidays":
            lines = [f"Project {b.project} starts {b.start}."];
            if not b.holidays {
                lines.append("No holidays.");
            }
            for h in sorted(b.holidays) {
                lines.append(f"holiday {h}");
            }
            return lines;
        case "assign":
            role = a.opts.get("--as", "lead");
            if role not in ["lead", "helper", "approver"] {
                raise UsageError(f"--as is lead, helper or approver, not '{role}'");
            }
            return [b.assign(b.item(p[0]), b.person(p[1]), role)];
        case "unassign":
            return [b.unassign(b.item(p[0]), b.person(p[1]))];
        case "wait":
            gap = parse_days(a.opts.get("--gap", "0"), "a gap");
            reason = a.opts.get("--reason", "").strip();
            it = b.item(p[0]);
            before = b.item(p[1]);
            refuse_loop(it, before);
            made = b.set_wait(it, before, gap, reason);
            text = f"{it.name} waits for {before.name}";
            if gap {
                text += f", then {gap} working day{'' if gap == 1 else 's'}";
            }
            if reason {
                text += f" ({reason})";
            }
            return [text + "." if made else f"Updated: {text}."];
        case "unwait":
            it = b.item(p[0]);
            before = b.item(p[1]);
            if not b.drop_wait(it, before) {
                raise PlanError(f"{it.name} does not wait for {before.name}");
            }
            return [f"{it.name} no longer waits for {before.name}."];
        case "show":
            return cmd_show(b, b.item(p[0]));
        case "person":
            return cmd_person(b, b.person(p[0]));
        case "team":
            return cmd_team(b, b.team(p[0]));
        case "blocked-by":
            it = b.item(p[0]);
            notes.extend(loop_note(it));
            return reached_lines(b, blocked_by(it), f"Nothing: {it.name} waits for nothing.");
        case "impact":
            it = b.item(p[0]);
            notes.extend(loop_note(it));
            return reached_lines(b, impact(it), f"Nothing: nothing waits for {it.name}.");
        case "ready":
            found = ready(b);
            if not found {
                return ["Nothing is ready to start."];
            }
            return [item_line(b, it) for it in found];
        case "unowned":
            it = b.item(p[0]);
            notes.extend(loop_note(it));
            hit = unowned(b, it);
            if hit is None {
                return [f"None: every open task {it.name} waits on has a lead."];
            }
            return reached_lines(b, [hit], "");
        case "schedule":
            return cmd_schedule(b, a.opts.get("--if", ""));
        case "items":
            return cmd_items(b);
        case "people":
            return cmd_people(b);
        case "teams":
            return cmd_teams(b);
    }
    raise UsageError(f"unknown command '{a.command}'");
}

impl mark_done(b: Board, called: str, done: bool) -> list[str] {
    it = b.item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is done as soon as everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done == done {
        return [f"{it.name} is {'done' if done else 'open'} already."];
    }
    it.done = done;
    return [f"Marked {it.kind()} {it.name} as {'done' if done else 'open'}."];
}

impl status_of(b: Board, it: Item) -> str {
    return "done" if b.is_done(it) else "open";
}

impl item_line(b: Board, it: Item) -> str {
    size = "";
    if not isinstance(it, Milestone) {
        size = f"{it.days()}d";
    }
    who = "";
    owner = b.owner_of(it);
    if owner is not None {
        who = f"{'approver' if isinstance(it, Approval) else 'lead'} {owner.name}";
    }
    return f"{it.name.ljust(20)} {it.kind().ljust(9)} {status_of(b, it).ljust(4)} {size.rjust(4)}  "
        f"{who}".rstrip();
}

impl cmd_items(b: Board) -> list[str] {
    items = b.items();
    if not items {
        return ["No items."];
    }
    return [item_line(b, it) for it in items];
}

impl cmd_people(b: Board) -> list[str] {
    people = b.people();
    if not people {
        return ["No people."];
    }
    lines: list[str] = [];
    for p in people {
        teams = sorted([t.name for t in [p ->:MemberOf:->]]);
        lines.append(f"{p.name.ljust(20)} teams: {', '.join(teams) or '-'}");
    }
    return lines;
}

impl cmd_teams(b: Board) -> list[str] {
    teams = b.teams();
    if not teams {
        return ["No teams."];
    }
    lines: list[str] = [];
    for t in teams {
        members = sorted([p.name for p in [t <-:MemberOf:<-]]);
        lines.append(f"{t.name.ljust(20)} members: {', '.join(members) or '-'}");
    }
    return lines;
}

impl wait_line(e: WaitsFor, other: Item) -> str {
    text = f"  {other.name}";
    if e.gap {
        text += f"  gap {e.gap}d";
    }
    if e.reason {
        text += f"  ({e.reason})";
    }
    return text;
}

impl cmd_show(b: Board, it: Item) -> list[str] {
    lines = [f"{it.name}: {it.kind()}, {status_of(b, it)}"];
    if isinstance(it, Task) {
        lines.append(f"estimate: {it.estimate} working day{'' if it.estimate == 1 else 's'}");
    } elif isinstance(it, Approval) {
        lines.append("takes: 1 working day");
    } else {
        lines.append("takes: no time; done when everything it waits for is done");
    }
    if isinstance(it, Approval) {
        approver = b.approver_of(it);
        lines.append(f"approver: {approver.name if approver is not None else '(none)'}");
    } elif isinstance(it, Task) {
        lead = b.lead_of(it);
        lines.append(f"lead: {lead.name if lead is not None else '(none)'}");
        helpers = [p.name for p in b.helpers_of(it)];
        lines.append(f"helpers: {', '.join(helpers) if helpers else '(none)'}");
    }
    waits = b.waits_of(it);
    lines.append(f"waits for ({len(waits)}):");
    for e in waits {
        lines.append(wait_line(e, target_of(e)) + f"  [{status_of(b, target_of(e))}]");
    }
    after = b.waited_by(it);
    lines.append(f"waited for by ({len(after)}):");
    for e in after {
        lines.append(wait_line(e, source_of(e)) + f"  [{status_of(b, source_of(e))}]");
    }
    return lines;
}

impl cmd_person(b: Board, who: Person) -> list[str] {
    teams = sorted([t.name for t in [who ->:MemberOf:->]]);
    lines = [f"{who.name}", f"teams: {', '.join(teams) if teams else '(none)'}"];
    mine: list[Item] = [];
    for it in b.items() {
        if b.role_of(who, it) and not b.is_done(it) {
            mine.append(it);
        }
    }
    lines.append(f"open items ({len(mine)}):");
    for it in mine {
        lines.append(f"  {it.name.ljust(20)} {it.kind().ljust(9)} {b.role_of(who, it)}");
    }
    return lines;
}

impl cmd_team(b: Board, team: Team) -> list[str] {
    members = sorted([p for p in [team <-:MemberOf:<-]], key=lambda (p: Person) -> str { p.name });
    lines = [f"{team.name}", f"members ({len(members)}):"];
    for who in members {
        leads = len([it for it in [who ->:Leads:->] if not b.is_done(it)]);
        lines.append(f"  {who.name.ljust(20)} leads {leads} open item{'' if leads == 1 else 's'}");
    }
    return lines;
}

impl reached_lines(b: Board, found: list[Reached], none_text: str) -> list[str] {
    if not found {
        return [none_text];
    }
    lines: list[str] = [];
    for r in found {
        away = f"{r.steps} step{'' if r.steps == 1 else 's'}";
        lines.append(f"{away.ljust(9)} {item_line(b, r.item)}");
    }
    return lines;
}

impl schedule_lines(sched: Schedule) -> list[str] {
    lines: list[str] = [];
    for s in sched.slots {
        mark = "*" if s.critical() else " ";
        first = sched.first_date(s);
        last = sched.last_date(s);
        when = f"{first.isoformat()} {first.strftime('%a')} .. {last.isoformat()} "
            f"{last.strftime('%a')}";
        if s.days == 0 {
            when = f"{first.isoformat()} {first.strftime('%a')}  reached".ljust(len(when));
        }
        lines.append(
            f"{mark} {s.item.name.ljust(20)} {s.item.kind().ljust(9)} {when}  "
            f"{str(s.days).rjust(3)}d  slack {s.slack}d",
        );
    }
    return lines;
}

impl cmd_schedule(b: Board, what_if: str) -> list[str] {
    base = plan_schedule(b);
    cal = base.calendar;
    head = f"Project {b.project}, starting {cal.day(0).isoformat()} {cal.day(0).strftime('%a')}";
    if not base.slots {
        return [head, "Nothing is open: the project is finished."];
    }
    if not what_if {
        lines = [head] + schedule_lines(base);
        lines.append(
            f"Finish: {base.finish_date().isoformat()} {base.finish_date().strftime('%a')}, after "
            f"{base.finish} working days.",
        );
        lines.append("* = on the longest chain: no room to slip.");
        return lines;
    }
    (called, plus, more) = what_if.rpartition("+");
    if not plus or not called {
        raise UsageError(f"--if takes ITEM+DAYS, as in --if build+3, not '{what_if}'");
    }
    days = parse_days(more, "--if's days");
    it = b.item(called);
    if b.is_done(it) {
        raise PlanError(f"{it.name} is done already, so it cannot slip");
    }
    moved = plan_schedule(b, {it.name: days});
    lines = [head + f", if {it.name} takes {days} more working day{'' if days == 1 else 's'}"];
    lines.extend(schedule_lines(moved));
    before = base.finish_date();
    after = moved.finish_date();
    shift = moved.finish - base.finish;
    lines.append(
        f"Finish: {after.isoformat()} {after.strftime('%a')}, after {moved.finish} working days."
    );
    if shift == 0 {
        lines.append(f"The finish does not move: it stays {before.isoformat()}.");
    } else {
        lines.append(
            f"The finish moves {shift} working day{'' if shift == 1 else 's'} later, from "
            f"{before.isoformat()} to {after.isoformat()}.",
        );
    }
    lines.append("* = on the longest chain: no room to slip.");
    return lines;
}

impl refuse_loop(it: Item, before: Item) {
    looped = loop_if_waits(it, before);
    if looped {
        raise PlanError(
            f"refused: if {it.name} waited for {before.name} there would be a loop: "
                + loop_text([x.name for x in looped]),
        );
    }
}

impl loop_note(it: Item) -> list[str] {
    if in_loop(it) {
        return [
            f"planboard: note: {it.name} is in a loop of waits, so it waits for itself: 'planboard "
            f"check' names the loop.",
        ];
    }
    return [];
}

impl cmd_check(path: str) -> Outcome {
    found = check_file(path);
    result = Outcome();
    if found.problems {
        result.code = 1;
        result.out = list(found.problems);
        result.err = [
            f"planboard: {path} has {len(found.problems)} "
            f"problem{'' if len(found.problems) == 1 else 's'}",
        ];
        return result;
    }
    result.out = [
        f"{path} is a sound plan: {found.items} items, {found.people} people, {found.teams} teams, "
        f"no problems.",
    ];
    return result;
}
