impl Session.say(line: str) {
    self.out.append(line);
}

impl Session.warn(line: str) {
    self.err.append(line);
}

impl Session.load(changing: bool) -> Plan {
    loaded = read_plan(self.path);
    problems = all_problems(loaded);
    if problems {
        count = len(problems);
        word = "problem" if count == 1 else "problems";
        if changing {
            raise PlanError(
                f"{self.path} has {count} {word}; run `planboard check` and fix the file first"
            );
        }
        self.warn(f"warning: {self.path} has {count} {word}; run `planboard check` to see them");
    }
    return loaded.plan;
}

impl Session.save(plan: Plan) {
    write_plan(plan, self.path);
}

impl table(rows: list[list[str]]) -> list[str] {
    widths: list[int] = [];
    for row in rows {
        for (n, cell) in enumerate(row) {
            if n >= len(widths) {
                widths.append(0);
            }
            widths[n] = max(widths[n], len(cell));
        }
    }
    lines: list[str] = [];
    for row in rows {
        cells = [cell.ljust(widths[n]) for (n, cell) in enumerate(row)];
        lines.append("  ".join(cells).rstrip());
    }
    return lines;
}

impl plain_name(text: str, what: str) -> str {
    called = text.strip();
    if not called {
        raise PlanError(f"a {what} needs a name");
    }
    return called;
}

impl status_of(i: Item) -> str {
    return "done" if is_done(i) else "open";
}

impl init_plan(s: Session, project: str, start: str, force: bool) {
    if os.path.exists(s.path) and not force {
        raise PlanError(f"{s.path} exists already; use --force to start over");
    }
    name = plain_name(project, "project");
    day = parse_day(start);
    plan = new_plan(name, day.isoformat());
    s.save(plan);
    s.say(f"Started plan '{name}' in {s.path}, starting {day.strftime('%a %Y-%m-%d')}");
}

impl add_person(s: Session, called: str) {
    plan = s.load(True);
    name = plain_name(called, "person");
    if find_person(plan, name) is not None {
        raise PlanError(f"there is a person named '{name}' already");
    }
    plan ++> Person(name=name);
    s.save(plan);
    s.say(f"Added person {name}");
}

impl add_team(s: Session, called: str) {
    plan = s.load(True);
    name = plain_name(called, "team");
    if find_team(plan, name) is not None {
        raise PlanError(f"there is a team named '{name}' already");
    }
    plan ++> Team(name=name);
    s.save(plan);
    s.say(f"Added team {name}");
}

impl join_team(s: Session, who: str, team: str) {
    plan = s.load(True);
    p = person_named(plan, who);
    t = team_named(plan, team);
    if p in members_of(t) {
        raise PlanError(f"{p.name} is in {t.name} already");
    }
    t +>:Member:+> p;
    s.save(plan);
    s.say(f"{p.name} is now in {t.name}");
}

impl add_item(s: Session, called: str, kind: str, estimate: int, approver: str) {
    plan = s.load(True);
    name = plain_name(called, kind);
    if find_item(plan, name) is not None {
        raise PlanError(f"there is an item named '{name}' already");
    }
    if kind == "task" {
        if estimate < 1 {
            raise PlanError("a task's estimate is at least 1 working day");
        }
        plan ++> Task(name=name, estimate=estimate);
        s.save(plan);
        s.say(f"Added task {name}, {estimate} working day{'' if estimate == 1 else 's'}");
    } elif kind == "approval" {
        p = person_named(plan, approver);
        a = plan ++> Approval(name=name);
        p +>:Works(role=APPROVER):+> a;
        s.save(plan);
        s.say(f"Added approval {name}, approved by {p.name}");
    } else {
        plan ++> Milestone(name=name);
        s.save(plan);
        s.say(f"Added milestone {name}");
    }
}

impl mark_done(s: Session, called: str, undo: bool) {
    plan = s.load(True);
    i = item_named(plan, called);
    if isinstance(i, Milestone) {
        raise PlanError(
            f"{i.name} is a milestone: it is done when everything it waits for is done"
        );
    }
    if undo {
        if not i.done {
            raise PlanError(f"{i.name} is open already");
        }
        i.done = False;
        s.save(plan);
        s.say(f"{i.name} is open again");
        return;
    }
    if i.done {
        raise PlanError(f"{i.name} is done already");
    }
    i.done = True;
    s.save(plan);
    s.say(f"{i.name} is done");
}

impl add_holiday(s: Session, day: str) {
    plan = s.load(True);
    d = parse_day(day).isoformat();
    if d in plan.holidays {
        raise PlanError(f"{d} is a holiday already");
    }
    plan.holidays.append(d);
    s.save(plan);
    s.say(f"Added holiday {d}");
}

impl list_items(s: Session) {
    plan = s.load(False);
    items = items_of(plan);
    if not items {
        s.say("No items yet");
        return;
    }
    rows: list[list[str]] = [];
    for i in items {
        days = f"{i.estimate}d"
            if isinstance(i, Task)
            else ("1d" if isinstance(i, Approval) else "-");
        rows.append([i.name, kind_of(i), days, status_of(i), owner_text(i)]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl list_people(s: Session) {
    plan = s.load(False);
    people = people_of(plan);
    if not people {
        s.say("No people yet");
        return;
    }
    rows: list[list[str]] = [];
    for p in people {
        teams = sorted([t.name for t in teams_with(p)]);
        rows.append([p.name, ("teams: " + ", ".join(teams)) if teams else "no team"]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl list_teams(s: Session) {
    plan = s.load(False);
    teams = teams_of(plan);
    if not teams {
        s.say("No teams yet");
        return;
    }
    rows: list[list[str]] = [];
    for t in teams {
        members = sorted([p.name for p in members_of(t)]);
        n = len(members);
        rows.append([t.name, f"{n} member{'' if n == 1 else 's'}", ", ".join(members)]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl list_holidays(s: Session) {
    plan = s.load(False);
    s.say(f"Project {plan.project}, starting {plan.start}");
    if not plan.holidays {
        s.say("No holidays");
        return;
    }
    for d in sorted(plan.holidays) {
        s.say(f"holiday {parse_day(d).strftime('%a %Y-%m-%d')}");
    }
}

impl show_item(s: Session, called: str) {
    plan = s.load(False);
    i = item_named(plan, called);
    s.say(f"{i.name} ({kind_of(i)})");
    s.say(f"  status:    {status_of(i)}");
    if isinstance(i, Task) {
        s.say(f"  estimate:  {i.estimate} working day{'' if i.estimate == 1 else 's'}");
    } elif isinstance(i, Approval) {
        s.say("  takes:     1 working day");
    } else {
        s.say("  takes:     no time");
    }
    if isinstance(i, Task) {
        lead = lead_of(i);
        helpers = sorted([p.name for p in people_on(i, HELPER)]);
        s.say(f"  lead:      {lead.name if lead is not None else 'nobody'}");
        s.say(f"  helpers:   {', '.join(helpers) if helpers else 'none'}");
    } elif isinstance(i, Approval) {
        owner = owner_of(i);
        s.say(f"  approver:  {owner.name if owner is not None else 'nobody'}");
    } else {
        s.say("  people:    nobody (a milestone has nobody assigned)");
    }
    befores = by_name(waits_on(i));
    if befores {
        s.say("  waits for:");
        for b in befores {
            s.say("    " + wait_line(i, b, b));
        }
    } else {
        s.say("  waits for: nothing");
    }
    afters = by_name(waited_by(i));
    if afters {
        s.say("  waited on by:");
        for a in afters {
            s.say("    " + wait_line(a, i, a));
        }
    } else {
        s.say("  waited on by: nothing");
    }
}

impl wait_line(waiter: Item, on: Item, other: Item) -> str {
    link = wait_link(waiter, on);
    line = f"{other.name} ({kind_of(other)}, {status_of(other)})";
    if link.gap {
        line += f", gap {link.gap} working day{'' if link.gap == 1 else 's'}";
    }
    if link.reason {
        line += f": {link.reason}";
    }
    return line;
}

impl assign(s: Session, called: str, who: str, role: str) {
    plan = s.load(True);
    i = item_named(plan, called);
    p = person_named(plan, who);
    if not isinstance(i, Task) {
        raise PlanError(
            f"{i.name} is "
            f"{'an approval: its approver is set when it is added' if isinstance(i, Approval) else 'a milestone: nobody is assigned to a milestone'}",
        );
    }
    for (other, held) in roles_of(p) {
        if other is i {
            raise PlanError(f"{p.name} is on {i.name} already, as {held}");
        }
    }
    if role == LEAD {
        lead = lead_of(i);
        if lead is not None {
            raise PlanError(f"{i.name} has a lead already: {lead.name}; unassign them first");
        }
    }
    p +>:Works(role=role):+> i;
    s.save(plan);
    s.say(f"{p.name} is now {role} on {i.name}");
}

impl unassign(s: Session, called: str, who: str) {
    plan = s.load(True);
    i = item_named(plan, called);
    p = person_named(plan, who);
    if isinstance(i, Approval) {
        raise PlanError(f"{i.name} is an approval and keeps exactly one approver");
    }
    if not [edge p ->:Works:-> i] {
        raise PlanError(f"{p.name} is not on {i.name}");
    }
    p del ->:Works:-> i;
    s.save(plan);
    s.say(f"{p.name} is off {i.name}");
}

impl add_wait(s: Session, called: str, on: str, gap: int, reason: str) {
    plan = s.load(True);
    i = item_named(plan, called);
    other = item_named(plan, on);
    if gap < 0 {
        raise PlanError("a gap is 0 or more working days");
    }
    if other is i {
        raise PlanError(f"{i.name} cannot wait for itself: that is a loop ({i.name} -> {i.name})");
    }
    if other in waits_on(i) {
        raise PlanError(f"{i.name} waits for {other.name} already");
    }
    back = path_between(other, i);
    if back {
        raise PlanError(
            f"refused: {i.name} waiting for {other.name} would make a loop: "
            f"{loop_text([i] + back)} (each waits for the next)",
        );
    }
    i +>:WaitsFor(gap=gap, reason=reason.strip()):+> other;
    s.save(plan);
    s.say("Now " + i.name + " waits for " + wait_line(i, other, other));
}

impl remove_wait(s: Session, called: str, on: str) {
    plan = s.load(True);
    i = item_named(plan, called);
    other = item_named(plan, on);
    if other not in waits_on(i) {
        raise PlanError(f"{i.name} does not wait for {other.name}");
    }
    i del ->:WaitsFor:-> other;
    s.save(plan);
    s.say(f"{i.name} no longer waits for {other.name}");
}

impl show_person(s: Session, who: str) {
    plan = s.load(False);
    p = person_named(plan, who);
    teams = sorted([t.name for t in teams_with(p)]);
    s.say(p.name);
    s.say(f"  teams: {', '.join(teams) if teams else 'none'}");
    held = [(i, role) for (i, role) in roles_of(p) if not is_done(i)];
    if not held {
        s.say("  open items: none");
        return;
    }
    s.say("  open items:");
    rows: list[list[str]] = [];
    for (i, role) in sorted(held, key=lambda (h: tuple[Item, str]) -> str { h[0].name }) {
        rows.append(["  ", i.name, kind_of(i), role]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl show_team(s: Session, called: str) {
    plan = s.load(False);
    t = team_named(plan, called);
    members = sorted(members_of(t), key=lambda (p: Person) -> str { p.name });
    s.say(t.name);
    if not members {
        s.say("  members: none");
        return;
    }
    s.say("  members, with the open items each one leads:");
    rows: list[list[str]] = [];
    for p in members {
        leads = len([i for (i, role) in roles_of(p) if role != HELPER and not is_done(i)]);
        rows.append(["  ", p.name, f"leads {leads} open item{'' if leads == 1 else 's'}"]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl step_rows(found: list[Step]) -> list[str] {
    rows: list[list[str]] = [];
    for st in found {
        word = "step" if st.steps == 1 else "steps";
        who = owner_text(st.item);
        rows.append([
            "  ",
            f"{st.steps} {word}",
            st.item.name,
            kind_of(st.item),
            status_of(st.item),
            who,
        ]);
    }
    return table(rows);
}

impl show_blocked_by(s: Session, called: str) {
    plan = s.load(False);
    i = item_named(plan, called);
    found = blockers(i);
    if not found {
        s.say(f"{i.name} waits for nothing");
        return;
    }
    open_count = len([st for st in found if not is_done(st.item)]);
    s.say(
        f"Before {i.name} can start, {len(found)} item{'' if len(found) == 1 else 's'} must finish "
        f"({open_count} still open), nearest first:",
    );
    for line in step_rows(found) {
        s.say(line);
    }
}

impl show_impact(s: Session, called: str) {
    plan = s.load(False);
    i = item_named(plan, called);
    found = impacted(i);
    if not found {
        s.say(f"Nothing moves if {i.name} slips");
        return;
    }
    moving = "1 open item moves" if len(found) == 1 else f"{len(found)} open items move";
    s.say(f"If {i.name} slips, {moving} with it, nearest first:");
    for line in step_rows(found) {
        s.say(line);
    }
}

impl show_ready(s: Session) {
    plan = s.load(False);
    found = ready_items(plan);
    if not found {
        s.say("Nothing can start today");
        return;
    }
    rows: list[list[str]] = [];
    for i in found {
        rows.append([i.name, kind_of(i), owner_text(i)]);
    }
    for line in table(rows) {
        s.say(line);
    }
}

impl show_unowned(s: Session, called: str) {
    plan = s.load(False);
    i = item_named(plan, called);
    found = unowned_before(i);
    if found is None {
        s.say(f"Every open item {i.name} waits on has a lead");
        return;
    }
    word = "step" if found.steps == 1 else "steps";
    s.say(
        f"{found.item.name} ({kind_of(found.item)}, {found.steps} {word} back) is open and has no "
        f"lead",
    );
}

impl owner_text(i: Item) -> str {
    if isinstance(i, Milestone) {
        return "";
    }
    owner = owner_of(i);
    role = "approver" if isinstance(i, Approval) else "lead";
    if owner is None {
        return f"no {role}";
    }
    return f"{role} {owner.name}";
}

impl slip_of(text: str) -> tuple[str, int] {
    (called, plus, amount) = text.rpartition("+");
    if not plus or not called.strip() or not amount.strip().isdigit() {
        raise UsageError(f"--if takes ITEM+N, as in dig+3, not '{text}'");
    }
    return (called.strip(), int(amount));
}

impl day_text(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

impl show_schedule(s: Session, slip: str | None) {
    plan = s.load(False);
    extra: dict[str, int] = {};
    slipped = "";
    more = 0;
    if slip is not None {
        (slipped, more) = slip_of(slip);
        i = item_named(plan, slipped);
        if is_done(i) {
            raise PlanError(f"{i.name} is done: it cannot slip");
        }
        slipped = i.name;
        extra[slipped] = more;
    }
    base = plan_schedule(plan, {});
    sched = plan_schedule(plan, extra) if extra else base;
    holidays = len(plan.holidays);
    s.say(
        f"Schedule for {plan.project}, from {day_text(base.calendar.day(0))}: working days are "
        f"Monday to Friday, less {holidays} holiday{'' if holidays == 1 else 's'}",
    );
    if extra {
        s.say(f"As if {slipped} took {more} more working day{'' if more == 1 else 's'}");
    }
    if not sched.slots {
        s.say("Nothing is open: the project is finished");
        return;
    }
    rows: list[list[str]] = [["", "item", "kind", "start", "finish", "slack"]];
    for sl in sched.slots {
        mark = "*" if sl.critical() else "";
        rows.append([
            mark,
            sl.item.name,
            kind_of(sl.item),
            day_text(sched.start_of(sl)),
            day_text(sched.finish_of(sl)),
            f"{sl.slack}d",
        ]);
    }
    for line in table(rows) {
        s.say(line);
    }
    s.say(
        "* on the longest chain: no room to slip. A milestone's dates are the day it is reached."
    );
    if not extra {
        s.say(f"The project finishes {day_text(sched.finish_day())}");
        return;
    }
    moved = sched.finish - base.finish;
    if moved == 0 {
        s.say(
            f"The project still finishes {day_text(sched.finish_day())}: the finish does not move"
        );
    } else {
        s.say(
            f"The project finishes {day_text(sched.finish_day())} instead of "
            f"{day_text(base.finish_day())}: {moved} working day{'' if moved == 1 else 's'} later",
        );
    }
}

impl all_problems(loaded: Loaded) -> list[str] {
    found = list(loaded.problems);
    for loop in loops(loaded.plan) {
        if len(loop) == 2 {
            found.append(f"loop: {loop[0].name} waits for itself ({loop_text(loop)})");
        } else {
            found.append(f"loop: {loop_text(loop)} (each waits for the next)");
        }
    }
    return found;
}

impl check_plan(s: Session) {
    loaded = read_plan(s.path);
    problems = all_problems(loaded);
    if not problems {
        plan = loaded.plan;
        items = len(items_of(plan));
        people = len(people_of(plan));
        teams = len(teams_of(plan));
        s.say(
            f"{s.path}: no problems ({items} item{'' if items == 1 else 's'}, {people} "
            f"{'person' if people == 1 else 'people'}, {teams} team{'' if teams == 1 else 's'})",
        );
        return;
    }
    for p in problems {
        s.say(p);
    }
    count = len(problems);
    s.say(f"{s.path}: {count} problem{'' if count == 1 else 's'}");
    s.status = 1;
}
