impl Task.kind -> str {
    return "task";
}

impl Task.duration -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.duration -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.duration -> int {
    return 0;
}

impl as_date(text: str) -> date {
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", text) {
        raise ValueError(f"'{text}' is not a date like 2027-01-04");
    }
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise ValueError(f"'{text}' is not a date on the calendar");
    }
}

impl check_name(name: str, what: str) {
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]*", name) {
        raise PlanError(
            f"'{name}' cannot name a {what}: use letters, digits, '_', '-' and '.', starting with "
            f"a letter or digit",
        );
    }
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project: start one with `planboard init`");
    }
    return found[0];
}

impl start_plan(name: str, start: date) -> Project {
    if not name.strip() {
        raise PlanError("a project needs a name");
    }
    return root ++> Project(name=name.strip(), start=start.isoformat());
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

impl find_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    return found[0] if found else None;
}

impl item(called: str) -> Item {
    found = find_item(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl person(called: str) -> Person {
    found = [root --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"no person named '{called}'");
    }
    return found[0];
}

impl team(called: str) -> Team {
    found = [root --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"no team named '{called}'");
    }
    return found[0];
}

impl add_person(called: str) -> Person {
    check_name(called, "person");
    if [root --> [?:Person, name == called]] {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_name(called, "team");
    if [root --> [?:Team, name == called]] {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return root ++> Team(name=called);
}

impl join(who: Person, group: Team) {
    if who in [group ->:Member:->] {
        raise PlanError(f"{who.name} is already in {group.name}");
    }
    group +>:Member:+> who;
}

impl add_task(name: str, days: int, title: str = "") -> Task {
    check_name(name, "work item");
    if find_item(name) is not None {
        raise PlanError(f"there is already an item named '{name}'");
    }
    if days < 1 {
        raise PlanError("a task's estimate is at least 1 working day");
    }
    return root ++> Task(name=name, title=title, estimate=days);
}

impl add_approval(name: str, approver: Person, title: str = "") -> Approval {
    check_name(name, "work item");
    if find_item(name) is not None {
        raise PlanError(f"there is already an item named '{name}'");
    }
    made = root ++> Approval(name=name, title=title);
    approver +>:Approves:+> made;
    return made;
}

impl add_milestone(name: str, title: str = "") -> Milestone {
    check_name(name, "work item");
    if find_item(name) is not None {
        raise PlanError(f"there is already an item named '{name}'");
    }
    return root ++> Milestone(name=name, title=title);
}

impl add_holiday(day: date) {
    plan = project();
    text = day.isoformat();
    if text in plan.holidays {
        raise PlanError(f"{text} is already a holiday");
    }
    plan.holidays.append(text);
    plan.holidays.sort();
}

impl mark_done(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is done when everything it waits for is done"
        );
    }
    if it.done {
        raise PlanError(f"{it.name} is already done");
    }
    it.done = True;
}

impl assign(it: Item, who: Person, role: str) {
    if not isinstance(it, Task) {
        raise PlanError(
            f"{it.name} is {'an' if it.kind() == 'approval' else 'a'} {it.kind()}: only a task "
            f"takes a lead or helpers",
        );
    }
    lead = lead_of(it);
    helpers = helpers_of(it);
    if role == "lead" {
        if lead is not None and lead.name == who.name {
            raise PlanError(f"{who.name} already leads {it.name}");
        }
        if lead is not None {
            raise PlanError(f"{it.name} is already led by {lead.name}");
        }
        if who in helpers {
            raise PlanError(f"{who.name} already helps on {it.name}");
        }
        who +>:Leads:+> it;
    } elif role == "helper" {
        if lead is not None and lead.name == who.name {
            raise PlanError(f"{who.name} already leads {it.name}");
        }
        if who in helpers {
            raise PlanError(f"{who.name} already helps on {it.name}");
        }
        who +>:Helps:+> it;
    } else {
        raise PlanError(f"'{role}' is no role: a person leads a task or helps on it");
    }
}

impl link_wait(it: Item, before: Item, gap: int = 0, reason: str = "") {
    if it.name == before.name {
        raise PlanError(f"{it.name} cannot wait for itself");
    }
    if gap < 0 {
        raise PlanError("a gap is 0 or more working days");
    }
    if before in [it ->:WaitsFor:->] {
        raise PlanError(f"{it.name} already waits for {before.name}");
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> before;
}

impl waits_for(it: Item) -> list[Link] {
    found: list[Link] = [];
    for e in [edge it ->:WaitsFor:->] {
        for other in [e -->][?:Item] {
            found.append(Link(other=other, gap=e.gap, reason=e.reason));
        }
    }
    return found;
}

impl waited_by(it: Item) -> list[Link] {
    found: list[Link] = [];
    for e in [edge it <-:WaitsFor:<-] {
        for other in [e <--][?:Item] {
            found.append(Link(other=other, gap=e.gap, reason=e.reason));
        }
    }
    return found;
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    return found[0] if found else None;
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    return found[0] if found else None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl teams_of(who: Person) -> list[Team] {
    return [who <-:Member:<-];
}

impl members(group: Team) -> list[Person] {
    return [group ->:Member:->];
}

impl roles_of(who: Person) -> list[Role] {
    found: list[Role] = [];
    for it in items() {
        if isinstance(it, Task) {
            if who in [it <-:Leads:<-] {
                found.append(Role(item=it, role="lead"));
            } elif who in [it <-:Helps:<-] {
                found.append(Role(item=it, role="helper"));
            }
        } elif isinstance(it, Approval) and who in [it <-:Approves:<-] {
            found.append(Role(item=it, role="approver"));
        }
    }
    return found;
}
