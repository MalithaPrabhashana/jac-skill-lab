impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project; start one with `planboard init`");
    }
    return found[0];
}

impl has_project -> bool {
    return len([root --> [?:Project]]) > 0;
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

impl find_item(called: str) -> Item {
    found = [root --> [?:Item, name == called]];
    if not found {
        raise PlanError(f"there is no item called '{called}'");
    }
    return found[0];
}

impl find_person(called: str) -> Person {
    found = [root --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"there is no person called '{called}'");
    }
    return found[0];
}

impl find_team(called: str) -> Team {
    found = [root --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"there is no team called '{called}'");
    }
    return found[0];
}

impl kind_of(item: Item) -> str {
    if isinstance(item, Task) {
        return "task";
    }
    if isinstance(item, Approval) {
        return "approval";
    }
    return "milestone";
}

impl days_of(item: Item) -> int {
    if isinstance(item, Task) {
        return item.estimate;
    }
    if isinstance(item, Approval) {
        return 1;
    }
    return 0;
}

impl is_done(item: Item) -> bool {
    return done_within(item, set());
}

impl done_within(item: Item, seen: set[str]) -> bool {
    if not isinstance(item, Milestone) {
        return item.done;
    }
    key = jid(item);
    if key in seen {
        return False;
    }
    seen.add(key);
    for before in [item ->:WaitsFor:->] {
        if not done_within(before, seen) {
            seen.discard(key);
            return False;
        }
    }
    seen.discard(key);
    return True;
}

impl status_of(item: Item) -> str {
    return "done" if is_done(item) else "open";
}

impl waits_of(item: Item) -> list[WaitsFor] {
    return [edge item ->:WaitsFor:->];
}

impl waiters_of(item: Item) -> list[WaitsFor] {
    return [edge item <-:WaitsFor:<-];
}

impl wait_target(link: WaitsFor) -> Item {
    return [link -->][0];
}

impl wait_source(link: WaitsFor) -> Item {
    return [link <--][0];
}

impl staff_of(item: Item, role: Role) -> list[Person] {
    found: list[Person] = [];
    for work in [edge item <-:Works:<-] {
        if work.role == role {
            found.append([work <--][0]);
        }
    }
    return found;
}

impl lead_of(item: Item) -> Person | None {
    leads = staff_of(item, Role.LEAD);
    if leads {
        return leads[0];
    }
    return None;
}

impl work_of(person: Person) -> list[Works] {
    return [edge person ->:Works:->];
}

impl work_item(work: Works) -> Item {
    return [work -->][0];
}

impl teams_of(person: Person) -> list[Team] {
    return [person <-:Member:<-];
}

impl members_of(team: Team) -> list[Person] {
    return [team ->:Member:->];
}

impl start_plan(called: str, start: date) -> Project {
    if not called.strip() {
        raise PlanError("a project needs a name");
    }
    return root ++> Project(name=called, start=start);
}

impl check_new_name(called: str, what: str) {
    if not called.strip() {
        raise PlanError(f"a {what} needs a name");
    }
    if called != called.strip() {
        raise PlanError(f"a {what}'s name may not start or end with spaces");
    }
    if what == "person" and [root --> [?:Person, name == called]] {
        raise PlanError(f"there is already a person called '{called}'");
    }
    if what == "team" and [root --> [?:Team, name == called]] {
        raise PlanError(f"there is already a team called '{called}'");
    }
    if what in ("task", "approval", "milestone") and [root --> [?:Item, name == called]] {
        raise PlanError(f"there is already an item called '{called}'");
    }
}

impl add_person(called: str) -> Person {
    check_new_name(called, "person");
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_new_name(called, "team");
    return root ++> Team(name=called);
}

impl add_task(called: str, estimate: int) -> Task {
    check_new_name(called, "task");
    if estimate < 1 {
        raise PlanError("a task's estimate is a whole number of working days, 1 or more");
    }
    return root ++> Task(name=called, estimate=estimate);
}

impl add_approval(called: str, approver: str) -> Approval {
    check_new_name(called, "approval");
    person = find_person(approver);
    made = root ++> Approval(name=called);
    person +>:Works(role=Role.APPROVER):+> made;
    return made;
}

impl add_milestone(called: str) -> Milestone {
    check_new_name(called, "milestone");
    return root ++> Milestone(name=called);
}

impl add_holiday(day: date) {
    plan = project();
    if day in plan.holidays {
        raise PlanError(f"{day.isoformat()} is a holiday already");
    }
    plan.holidays.append(day);
    plan.holidays.sort();
}

impl join_team(person_name: str, team_name: str) {
    person = find_person(person_name);
    team = find_team(team_name);
    if person in members_of(team) {
        raise PlanError(f"{person_name} is in {team_name} already");
    }
    team +>:Member:+> person;
}

impl mark_done(item_name: str) -> Item {
    item = find_item(item_name);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"'{item_name}' is a milestone: it is done when everything it waits for is done, never "
            f"by hand",
        );
    }
    if item.done {
        raise PlanError(f"'{item_name}' is done already");
    }
    item.done = True;
    return item;
}

impl assign(item_name: str, person_name: str, role: Role) {
    item = find_item(item_name);
    person = find_person(person_name);
    if isinstance(item, Milestone) {
        raise PlanError(f"'{item_name}' is a milestone, and nobody is assigned to a milestone");
    }
    if isinstance(item, Approval) and role != Role.APPROVER {
        raise PlanError(
            f"'{item_name}' is an approval: it has an approver, not a lead or helpers (use --as "
            f"approver)",
        );
    }
    if isinstance(item, Task) and role == Role.APPROVER {
        raise PlanError(f"'{item_name}' is a task: it has a lead and helpers, not an approver");
    }
    for work in [edge item <-:Works:<-] {
        if [work <--][0] == person {
            raise PlanError(f"{person_name} is on '{item_name}' already, as {work.role.value}");
        }
    }
    if role == Role.LEAD {
        current = lead_of(item);
        if current is not None {
            raise PlanError(
                f"'{item_name}' has a lead already, {current.name}; `planboard unassign` them first"
            );
        }
    }
    if role == Role.APPROVER {
        for work in [edge item <-:Works:<-] {
            del work;
        }
    }
    person +>:Works(role=role):+> item;
}

impl unassign(item_name: str, person_name: str) -> Role {
    item = find_item(item_name);
    person = find_person(person_name);
    if isinstance(item, Approval) {
        raise PlanError(
            f"'{item_name}' is an approval and always has exactly one approver; give it another "
            f"with `planboard assign {item_name} PERSON --as approver`",
        );
    }
    for work in [edge item <-:Works:<-] {
        if [work <--][0] == person {
            role = work.role;
            del work;
            return role;
        }
    }
    raise PlanError(f"{person_name} is not on '{item_name}'");
}

impl connect_wait(waiter: Item, target: Item, gap: int, reason: str) {
    for link in waits_of(waiter) {
        if wait_target(link) == target {
            link.gap = gap;
            link.reason = reason;
            return;
        }
    }
    waiter +>:WaitsFor(gap=gap, reason=reason):+> target;
}

impl add_wait(waiter_name: str, target_name: str, gap: int, reason: str) -> bool {
    waiter = find_item(waiter_name);
    target = find_item(target_name);
    if gap < 0 {
        raise PlanError("a gap is a whole number of working days, 0 or more");
    }
    if waiter == target {
        raise PlanError(
            f"'{waiter_name}' cannot wait for itself: that is a loop {waiter_name} -> {waiter_name}"
        );
    }
    existed = target in [waiter ->:WaitsFor:->];
    connect_wait(waiter, target, gap, reason);
    return existed;
}

impl clear_plan {
    for held in [root -->] {
        del held;
    }
}
