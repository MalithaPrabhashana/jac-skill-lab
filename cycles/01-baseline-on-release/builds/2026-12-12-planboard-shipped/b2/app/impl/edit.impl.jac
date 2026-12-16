impl clean_name(text: str) -> str {
    name = text.strip();
    if not name or not name.isprintable() {
        raise PlanError("a name needs at least one character, and only ones that print");
    }
    return name;
}

impl new_plan(name: str, start: date) -> Plan {
    return Plan(name=clean_name(name), start=start);
}

impl add_person(plan: Plan, name: str) -> Person {
    fresh = clean_name(name);
    if fresh in [p.name for p in plan.people()] {
        raise PlanError(f'there is already a person "{fresh}"');
    }
    return plan +>:HasPerson:+> Person(name=fresh);
}

impl add_team(plan: Plan, name: str) -> Team {
    fresh = clean_name(name);
    if fresh in [t.name for t in plan.teams()] {
        raise PlanError(f'there is already a team "{fresh}"');
    }
    return plan +>:HasTeam:+> Team(name=fresh);
}

impl join_team(person: Person, team: Team) {
    if [team ->:Member:-> person] {
        raise PlanError(f'"{person.name}" is already in team "{team.name}"');
    }
    team +>:Member:+> person;
}

impl free_item_name(plan: Plan, name: str) -> str {
    fresh = clean_name(name);
    if fresh in [i.name for i in plan.items()] {
        raise PlanError(f'there is already an item "{fresh}"');
    }
    return fresh;
}

impl add_task(plan: Plan, name: str, estimate: int) -> Task {
    return plan +>:HasItem:+> Task(name=free_item_name(plan, name), estimate=estimate);
}

impl add_approval(plan: Plan, name: str, approver: Person) -> Approval {
    approval = Approval(name=free_item_name(plan, name));
    approver +>:Approves:+> approval;
    plan +>:HasItem:+> approval;
    return approval;
}

impl add_milestone(plan: Plan, name: str) -> Milestone {
    return plan +>:HasItem:+> Milestone(name=free_item_name(plan, name));
}

impl add_holiday(plan: Plan, day: date) {
    if day in plan.holidays {
        raise PlanError(f"{day} is already a holiday");
    }
    plan.holidays.append(day);
    plan.holidays.sort();
}

impl mark_done(item: Item) {
    if isinstance(item, Milestone) {
        raise PlanError(
            f'"{item.name}" is a milestone: it is done when everything it waits for is done, and '
            f'never marked by hand',
        );
    }
    if item.done {
        raise PlanError(f'"{item.name}" is already done');
    }
    item.done = True;
}

impl assign(task: Item, person: Person, role: str) {
    if not isinstance(task, Task) {
        raise PlanError(f'"{task.name}" is {task.a_kind()}: people are assigned to tasks only');
    }
    leads = bool([person ->:Leads:-> task]);
    helps = bool([person ->:Helps:-> task]);
    if (role == "lead" and leads) or (role == "helper" and helps) {
        raise PlanError(f'"{person.name}" is already {role} of "{task.name}"');
    }
    if role == "lead" {
        for lead in [task <-:Leads:<-] {
            raise PlanError(f'"{task.name}" already has a lead, "{lead.name}"');
        }
        person del ->:Helps:-> task;
        person +>:Leads:+> task;
    } else {
        person del ->:Leads:-> task;
        person +>:Helps:+> task;
    }
}

impl add_wait(item: Item, needed: Item, gap: int = 0, reason: str = "") {
    if [item ->:Waits:-> needed] {
        raise PlanError(f'"{item.name}" already waits for "{needed.name}"');
    }
    loop = loop_through(item, needed);
    if loop {
        raise PlanError(f"that would make a loop: {loop_text(loop)}");
    }
    item +>:Waits(gap=gap, reason=reason):+> needed;
}
