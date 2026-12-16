impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
}

impl check_name(called: str) {
    if not called.strip() {
        raise PlanError("a name cannot be empty");
    }
    if called != called.strip() {
        raise PlanError(f"'{called}' starts or ends with a space");
    }
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project; run planboard init");
    }
    return found[0];
}

impl items -> list[Item] {
    return [root --> [?:Item]];
}

impl people -> list[Person] {
    return [root --> [?:Person]];
}

impl teams -> list[Team] {
    return [root --> [?:Team]];
}

impl item_named(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_item(called: str) -> Item {
    it = item_named(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl person_named(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_person(called: str) -> Person {
    who = person_named(called);
    if who is None {
        raise PlanError(f"no person named '{called}'");
    }
    return who;
}

impl team_named(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_team(called: str) -> Team {
    t = team_named(called);
    if t is None {
        raise PlanError(f"no team named '{called}'");
    }
    return t;
}

impl kind_of(it: Item) -> str {
    if isinstance(it, Task) {
        return "task";
    }
    if isinstance(it, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration(it: Item) -> int {
    if isinstance(it, Task) {
        return it.estimate;
    }
    if isinstance(it, Approval) {
        return 1;
    }
    return 0;
}

impl is_done(it: Item) -> bool {
    memo: dict[str, bool] = {};
    return done_in(it, memo);
}

impl done_in(it: Item, memo: dict[str, bool]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    key = jid(it);
    if key in memo {
        return memo[key];
    }
    memo[key] = False;
    for w in waits_of(it) {
        if not done_in(w.other, memo) {
            return False;
        }
    }
    memo[key] = True;
    return True;
}

impl waits_of(it: Item) -> list[Wait] {
    out: list[Wait] = [];
    for e in [edge it ->:WaitsFor:->] {
        target: Item = [e -->][0];
        out.append(Wait(other=target, gap=e.gap, reason=e.reason));
    }
    return out;
}

impl waited_on_by(it: Item) -> list[Wait] {
    out: list[Wait] = [];
    for e in [edge it <-:WaitsFor:<-] {
        source: Item = [e <--][0];
        out.append(Wait(other=source, gap=e.gap, reason=e.reason));
    }
    return out;
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl teams_of(who: Person) -> list[Team] {
    return [who ->:MemberOf:->];
}

impl members_of(t: Team) -> list[Person] {
    return [t <-:MemberOf:<-];
}

impl roles_of(who: Person) -> list[tuple[Item, str]] {
    out: list[tuple[Item, str]] = [];
    for it in items() {
        if lead_of(it) is who {
            out.append((it, "lead"));
        } elif who in helpers_of(it) {
            out.append((it, "helper"));
        } elif approver_of(it) is who {
            out.append((it, "approver"));
        }
    }
    return out;
}

impl new_project(called: str, start: str) -> Project {
    check_name(called);
    parse_day(start);
    if [root --> [?:Project]] {
        raise PlanError("the plan already has a project");
    }
    return root ++> Project(name=called, start=start);
}

impl add_holiday(day: str) {
    p = project();
    d = parse_day(day).isoformat();
    if d in p.holidays {
        raise PlanError(f"{d} is a holiday already");
    }
    p.holidays.append(d);
    p.holidays.sort();
}

impl remove_holiday(day: str) {
    p = project();
    d = parse_day(day).isoformat();
    if d not in p.holidays {
        raise PlanError(f"{d} is not a holiday");
    }
    p.holidays.remove(d);
}

impl add_person(called: str) -> Person {
    check_name(called);
    if person_named(called) is not None {
        raise PlanError(f"there is a person named '{called}' already");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_name(called);
    if team_named(called) is not None {
        raise PlanError(f"there is a team named '{called}' already");
    }
    return root ++> Team(name=called);
}

impl free_item_name(called: str) {
    check_name(called);
    if item_named(called) is not None {
        raise PlanError(f"there is an item named '{called}' already");
    }
}

impl add_task(called: str, estimate: int) -> Task {
    free_item_name(called);
    if estimate < 1 {
        raise PlanError("a task's estimate is a whole number of working days, 1 or more");
    }
    return root ++> Task(name=called, estimate=estimate);
}

impl add_approval(called: str, approver: str) -> Approval {
    free_item_name(called);
    who = find_person(approver);
    a = root ++> Approval(name=called);
    who +>:Approves:+> a;
    return a;
}

impl add_milestone(called: str) -> Milestone {
    free_item_name(called);
    return root ++> Milestone(name=called);
}

impl set_estimate(it: Item, estimate: int) {
    if not isinstance(it, Task) {
        raise PlanError(f"'{it.name}' is {article(kind_of(it))}; only a task has an estimate");
    }
    if estimate < 1 {
        raise PlanError("a task's estimate is a whole number of working days, 1 or more");
    }
    it.estimate = estimate;
}

impl join_team(who: Person, t: Team) {
    if t in teams_of(who) {
        raise PlanError(f"{who.name} is in {t.name} already");
    }
    who +>:MemberOf:+> t;
}

impl leave_team(who: Person, t: Team) {
    if t not in teams_of(who) {
        raise PlanError(f"{who.name} is not in {t.name}");
    }
    who del ->:MemberOf:-> t;
}

impl assign(who: Person, it: Item, role: str) {
    if not isinstance(it, Task) {
        if isinstance(it, Approval) {
            raise PlanError(f"'{it.name}' is an approval; its approver is set when it is added");
        }
        raise PlanError(f"'{it.name}' is a milestone; nobody is assigned to a milestone");
    }
    lead = lead_of(it);
    if role == "lead" {
        if lead is who {
            raise PlanError(f"{who.name} leads {it.name} already");
        }
        if lead is not None {
            raise PlanError(f"{it.name} is led by {lead.name}; unassign {lead.name} first");
        }
        if who in helpers_of(it) {
            who del ->:Helps:-> it;
        }
        who +>:Leads:+> it;
    } else {
        if who in helpers_of(it) {
            raise PlanError(f"{who.name} helps on {it.name} already");
        }
        if lead is who {
            who del ->:Leads:-> it;
        }
        who +>:Helps:+> it;
    }
}

impl unassign(who: Person, it: Item) {
    if isinstance(it, Task) {
        if lead_of(it) is who {
            who del ->:Leads:-> it;
            return;
        }
        if who in helpers_of(it) {
            who del ->:Helps:-> it;
            return;
        }
    }
    raise PlanError(f"{who.name} is not on {it.name}");
}

impl mark_done(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done as soon as everything it waits for is done"
        );
    }
    if it.done {
        raise PlanError(f"{it.name} is done already");
    }
    it.done = True;
}

impl reopen(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is open until everything it waits for is done"
        );
    }
    if not it.done {
        raise PlanError(f"{it.name} is open already");
    }
    it.done = False;
}

impl add_wait(it: Item, prereq: Item, gap: int, reason: str) {
    if gap < 0 {
        raise PlanError("a gap is a whole number of working days, 0 or more");
    }
    if [edge it ->:WaitsFor:-> prereq] {
        raise PlanError(f"{it.name} waits for {prereq.name} already");
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> prereq;
}

impl remove_wait(it: Item, prereq: Item) {
    if not [edge it ->:WaitsFor:-> prereq] {
        raise PlanError(f"{it.name} does not wait for {prereq.name}");
    }
    it del ->:WaitsFor:-> prereq;
}

impl article(word: str) -> str {
    if word and word[0] in "aeiou" {
        return f"an {word}";
    }
    return f"a {word}";
}

impl clear_plan {
    for n in [root -->] {
        root del --> n;
    }
}
