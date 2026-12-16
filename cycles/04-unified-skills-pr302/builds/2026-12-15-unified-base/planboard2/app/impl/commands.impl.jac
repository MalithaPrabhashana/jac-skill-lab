impl plural(n: int, word: str) -> str {
    return f"{n} {word}" if n == 1 else f"{n} {word}s";
}

impl add_person(plan: Plan, called: str) -> str {
    if plan.has_person(called) {
        raise PlanError(f"there is already a person named '{called}'");
    }
    plan.add_person(called);
    return f"added person {called}";
}

impl add_team(plan: Plan, called: str) -> str {
    if plan.has_team(called) {
        raise PlanError(f"there is already a team named '{called}'");
    }
    plan.add_team(called);
    return f"added team {called}";
}

impl join_team(plan: Plan, who: str, called: str) -> str {
    person = plan.person(who);
    team = plan.team(called);
    if person in team.members() {
        return f"{who} is already in team {called}";
    }
    team.admit(person);
    return f"{who} joined team {called}";
}

impl fresh_item_name(plan: Plan, called: str) {
    if plan.has_item(called) {
        raise PlanError(f"there is already an item named '{called}'");
    }
}

impl add_task(plan: Plan, called: str, estimate: int) -> str {
    fresh_item_name(plan, called);
    plan.add_task(called, estimate);
    return f"added task {called} ({plural(estimate, 'working day')})";
}

impl add_approval(plan: Plan, called: str, approver: str) -> str {
    fresh_item_name(plan, called);
    person = plan.person(approver);
    plan.add_approval(called).set_approver(person);
    return f"added approval {called} (approver {approver})";
}

impl add_milestone(plan: Plan, called: str) -> str {
    fresh_item_name(plan, called);
    plan.add_milestone(called);
    return f"added milestone {called}";
}

impl mark_done(plan: Plan, called: str) -> str {
    item = plan.item(called);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"'{called}' is a milestone; it is done when everything it waits for is done"
        );
    }
    if item.done {
        return f"{called} is already done";
    }
    item.done = True;
    return f"marked {called} done";
}

impl list_items(plan: Plan) -> str {
    items = plan.items();
    if not items {
        return "no items yet";
    }
    width = max([len(i.name) for i in items]);
    lines: list[str] = [];
    for item in items {
        who = "";
        lead = item.lead();
        if lead is not None {
            role = "approver" if isinstance(item, Approval) else "lead";
            who = f"  {role} {lead.name}";
        }
        lines.append(f"{item.name.ljust(width)}  {item.describe()}{who}");
    }
    return "\n".join(lines);
}

impl list_people(plan: Plan) -> str {
    people = plan.people();
    if not people {
        return "no people yet";
    }
    width = max([len(p.name) for p in people]);
    lines: list[str] = [];
    for p in people {
        teams = ", ".join([t.name for t in p.teams()]) or "no team";
        lines.append(f"{p.name.ljust(width)}  {teams}");
    }
    return "\n".join(lines);
}

impl list_teams(plan: Plan) -> str {
    teams = plan.teams();
    if not teams {
        return "no teams yet";
    }
    width = max([len(t.name) for t in teams]);
    lines: list[str] = [];
    for t in teams {
        lines.append(f"{t.name.ljust(width)}  {plural(len(t.members()), 'member')}");
    }
    return "\n".join(lines);
}

impl show_item(plan: Plan, called: str) -> str {
    item = plan.item(called);
    lines = [f"{item.name}  ({item.describe()})"];
    if isinstance(item, Milestone) {
        lines.append("people: nobody (a milestone has nobody on it)");
    } elif isinstance(item, Approval) {
        approver = item.lead();
        lines.append(f"approver: {approver.name if approver is not None else 'none'}");
    } else {
        lead = item.lead();
        lines.append(f"lead: {lead.name if lead is not None else 'none'}");
        lines.append(f"helpers: {', '.join([p.name for p in item.helpers()]) or 'none'}");
    }
    before = item.waits_on();
    lines.append("waits for:" if before else "waits for: nothing");
    for other in before {
        lines.append(f"  {other.name}  ({state_of(other)}, {link_text(item, other)})");
    }
    after = item.waited_by();
    lines.append("waited on by:" if after else "waited on by: nothing");
    for other in after {
        lines.append(f"  {other.name}  ({state_of(other)}, {link_text(other, item)})");
    }
    return "\n".join(lines);
}

impl assign(plan: Plan, called: str, who: str, role: str) -> str {
    item = plan.item(called);
    person = plan.person(who);
    if isinstance(item, Milestone) {
        raise PlanError(f"'{called}' is a milestone; a milestone has nobody on it");
    }
    if isinstance(item, Approval) {
        if role != "approver" {
            raise PlanError(
                f"'{called}' is an approval; it has one approver and no lead or helpers (use --as "
                f"approver)",
            );
        }
        old = item.lead();
        if old is person {
            return f"{who} is already the approver of {called}";
        }
        item.set_approver(person);
        if old is not None {
            return f"{who} now approves {called}, in place of {old.name}";
        }
        return f"{who} now approves {called}";
    }
    if not isinstance(item, Task) {
        raise PlanError(f"'{called}' cannot have people on it");
    }
    if role == "approver" {
        raise PlanError(f"'{called}' is a task; only an approval has an approver");
    }
    lead = item.lead();
    if role == "lead" {
        if lead is person {
            return f"{who} already leads {called}";
        }
        if lead is not None {
            raise PlanError(
                f"'{called}' already has a lead, {lead.name}; a task has one lead at most"
            );
        }
        item.set_lead(person);
        return f"{who} now leads {called}";
    }
    if person in item.helpers() {
        return f"{who} already helps on {called}";
    }
    if lead is person {
        item.add_helper(person);
        return f"{who} now helps on {called}, and no longer leads it";
    }
    item.add_helper(person);
    return f"{who} now helps on {called}";
}

impl link_text(after: Item, before: Item) -> str {
    e = after.wait_on(before);
    if e is None {
        return "no gap";
    }
    return wait_text(e.gap, e.reason);
}

impl wait_text(gap: int, reason: str) -> str {
    text = "no gap" if gap == 0 else f"gap {plural(gap, 'working day')}";
    if reason {
        text += f": {reason}";
    }
    return text;
}

impl wait_for(plan: Plan, waiter: str, blocker: str, gap: int, reason: str) -> str {
    after = plan.item(waiter);
    before = plan.item(blocker);
    cycle = loop_through(after, before);
    if cycle {
        raise PlanError(
            f"'{waiter}' cannot wait for '{blocker}': that would make a loop: {loop_text(cycle)}"
        );
    }
    found = after.wait_on(before);
    if found is not None {
        found.gap = gap;
        found.reason = reason;
        return f"{waiter} already waited for {blocker}; now {wait_text(gap, reason)}";
    }
    after.wait_for(before, gap, reason);
    return f"{waiter} waits for {blocker} ({wait_text(gap, reason)})";
}

impl show_person(plan: Plan, who: str) -> str {
    person = plan.person(who);
    lines = [person.name];
    lines.append(f"teams: {', '.join([t.name for t in person.teams()]) or 'none'}");
    mine: list[str] = [];
    for item in plan.items() {
        if item.finished() {
            continue;
        }
        if item.lead() is person {
            mine.append(f"  {item.name}  {'approver' if isinstance(item, Approval) else 'lead'}");
        } elif person in item.helpers() {
            mine.append(f"  {item.name}  helper");
        }
    }
    lines.append("open items:" if mine else "open items: none");
    return "\n".join(lines + mine);
}

impl show_team(plan: Plan, called: str) -> str {
    team = plan.team(called);
    members = team.members();
    lines = [f"{team.name}  ({plural(len(members), 'member')})"];
    if not members {
        return "\n".join(lines);
    }
    width = max([len(p.name) for p in members]);
    for person in members {
        leads = len([i for i in plan.items() if not i.finished() and i.lead() is person]);
        lines.append(f"  {person.name.ljust(width)}  leads {plural(leads, 'open item')}");
    }
    return "\n".join(lines);
}

impl state_of(item: Item) -> str {
    if isinstance(item, Milestone) {
        return "milestone, reached" if item.finished() else "milestone, open";
    }
    return f"{item.kind()}, {'done' if item.finished() else 'open'}";
}

impl step_lines(found: list[Step]) -> list[str] {
    width = max([len(s.item.name) for s in found]);
    return [
        f"  {s.item.name.ljust(width)}  {plural(s.away, 'step').ljust(8)}  {state_of(s.item)}"
        for s in found
    ];
}

impl blocked_by(plan: Plan, called: str) -> str {
    item = plan.item(called);
    found = blockers(item);
    if not found {
        return f"{called} waits for nothing; it can start as soon as the project does";
    }
    head = f"before {called} can start, {plural(len(found), 'item')} must finish (nearest first):";
    return "\n".join([head] + step_lines(found));
}

impl impact(plan: Plan, called: str) -> str {
    item = plan.item(called);
    found = dependents(item);
    if not found {
        return f"nothing waits for {called}; if it slips, nothing else moves";
    }
    head = f"if {called} slips, {plural(len(found), 'item')} move with it (nearest first):";
    return "\n".join([head] + step_lines(found));
}

impl ready(plan: Plan) -> str {
    found = ready_items(plan);
    if not found {
        return "nothing is ready to start";
    }
    width = max([len(i.name) for i in found]);
    lines: list[str] = [];
    for item in found {
        lead = item.lead();
        who = f"  lead {lead.name}" if lead is not None else "  no lead";
        if isinstance(item, Approval) {
            who = f"  approver {lead.name}" if lead is not None else "  no approver";
        }
        lines.append(f"{item.name.ljust(width)}  {state_of(item)}{who}");
    }
    return "\n".join(lines);
}

impl unowned(plan: Plan, called: str) -> str {
    item = plan.item(called);
    found = nearest_unowned(item);
    if found is None {
        return f"every open item that {called} waits for has someone leading it";
    }
    role = "approver" if isinstance(found.item, Approval) else "lead";
    return f"{found.item.name}  ({state_of(found.item)}, {plural(found.away, 'step')} before "
        f"{called}) has no {role}";
}

impl add_holiday(plan: Plan, day: str, label: str) -> str {
    if day in plan.holidays {
        raise PlanError(f"{day} is already a holiday");
    }
    plan.holidays[day] = label;
    shown_day = shown(date.fromisoformat(day));
    if date.fromisoformat(day).weekday() >= 5 {
        return f"added holiday {shown_day}; it is a weekend day, so no work moves";
    }
    return f"added holiday {shown_day}";
}

impl list_holidays(plan: Plan) -> str {
    if not plan.holidays {
        return "no holidays";
    }
    return "\n".join([
        f"{shown(date.fromisoformat(d))}  {n}".rstrip()
        for (d, n) in sorted(plan.holidays.items())
    ]);
}

impl calendar_for(plan: Plan) -> Calendar {
    if not plan.start {
        raise PlanError("the plan has no start date, so it cannot be scheduled");
    }
    return calendar_of(plan.start, list(plan.holidays.keys()));
}

impl slot_dates(cal: Calendar, slot: Slot) -> tuple[str, str] {
    if slot.finish > slot.start {
        return (shown(cal.day(slot.start)), shown(cal.day(slot.finish - 1)));
    }
    at = shown(cal.day(max(slot.start - 1, 0)));
    return (at, at);
}

impl finish_day(cal: Calendar, end: int) -> str {
    return shown(cal.day(max(end - 1, 0)));
}

impl schedule(plan: Plan, slipped: str = "", extra: int = 0) -> str {
    cal = calendar_for(plan);
    lines: list[str] = [];
    if slipped {
        item = plan.item(slipped);
        if item.finished() {
            raise PlanError(f"'{slipped}' is already done, so it cannot slip");
        }
        lines.append(f"as if {slipped} took {plural(extra, 'more working day')}:");
    }
    table = timetable(plan, slipped, extra);
    lines.append(f"{plan.project}: work starts {shown(cal.day(0))}");
    if not table.slots {
        lines.append("every item is done; nothing is left to schedule");
        return "\n".join(lines);
    }
    width = max([len(s.item.name) for s in table.slots] + [4]);
    lines.append(
        f"   {'item'.ljust(width)}  {'kind'.ljust(9)}  {'start'.ljust(14)}  {'finish'.ljust(14)}  "
        f"slack",
    );
    for slot in table.slots {
        (first, last) = slot_dates(cal, slot);
        mark = "*" if slot.critical() else " ";
        lines.append(
            f"{mark}  {slot.item.name.ljust(width)}  {slot.item.kind().ljust(9)}  {first}  {last}  "
            f"{slot.slack}",
        );
    }
    lines.append(f"the project finishes {finish_day(cal, table.end)}");
    lines.append("* marks the longest chain: those items have no room to slip");
    if slipped {
        before = timetable(plan);
        moved = table.end - before.end;
        if moved == 0 {
            lines.append(f"the finish does not move: {slipped} had room to slip");
        } else {
            lines.append(
                f"the finish moves {plural(moved, 'working day')} later, from "
                f"{finish_day(cal, before.end)} to {finish_day(cal, table.end)}",
            );
        }
    }
    return "\n".join(lines);
}

impl problems_of(loaded: Loaded) -> list[str] {
    found = list(loaded.problems);
    for cycle in loops(loaded.plan) {
        found.append(f"loop: {loop_text(cycle)}");
    }
    return found;
}

impl check(path: str, problems: list[str]) -> str {
    if not problems {
        return f"{path} has no problems";
    }
    lines = [f"{path} has {plural(len(problems), 'problem')}:"];
    for p in problems {
        lines.append(f"  {p}");
    }
    return "\n".join(lines);
}
