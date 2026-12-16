impl check_name(name: str) -> str {
    if not name or name != name.strip() or not name.isprintable() {
        raise PlanError(
            f"{name!r} is not a name: a name is one line of text, with no space at either end"
        );
    }
    return name;
}

impl check_estimate(days: int) -> int {
    if days < 1 {
        raise PlanError(f"an estimate is at least 1 working day, not {days}");
    }
    return days;
}

impl new_plan(project: str, start: date) -> Plan {
    return Plan(project=check_name(project), start=start);
}

impl refuse_taken(what: str, name: str, taken: list[str]) {
    check_name(name);
    if name in taken {
        raise PlanError(f"there is already {what} named '{name}'");
    }
}

impl add_person(plan: Plan, name: str) -> Person {
    refuse_taken("a person", name, [p.name for p in plan.people()]);
    return plan +>:Holds:+> Person(name=name);
}

impl add_team(plan: Plan, name: str) -> Team {
    refuse_taken("a team", name, [t.name for t in plan.teams()]);
    return plan +>:Holds:+> Team(name=name);
}

impl add_task(plan: Plan, name: str, estimate: int) -> Task {
    refuse_taken("an item", name, [i.name for i in plan.items()]);
    return plan +>:Holds:+> Task(name=name, estimate=check_estimate(estimate));
}

impl add_approval(plan: Plan, name: str, approver: Person) -> Approval {
    refuse_taken("an item", name, [i.name for i in plan.items()]);
    approval = plan +>:Holds:+> Approval(name=name);
    approve(approver, approval);
    return approval;
}

impl add_milestone(plan: Plan, name: str) -> Milestone {
    refuse_taken("an item", name, [i.name for i in plan.items()]);
    return plan +>:Holds:+> Milestone(name=name);
}

impl approve(person: Person, approval: Approval) {
    person +>:Approves:+> approval;
}

impl join(person: Person, team: Team) {
    if [team ->:Member:-> person] {
        raise PlanError(f"'{person.name}' is already in team '{team.name}'");
    }
    team +>:Member:+> person;
}

impl add_holiday(plan: Plan, day: date) {
    if day in plan.holidays {
        raise PlanError(f"{day} is already a holiday");
    }
    plan.holidays.append(day);
    plan.holidays.sort();
}

impl finish(item: Item) {
    if not isinstance(item, Work) {
        raise PlanError(
            f"'{item.name}' is a milestone: it is done when everything it waits for is done, and "
            f"is never marked by hand",
        );
    }
    if item.done {
        raise PlanError(f"'{item.name}' is already done");
    }
    item.done = True;
}

impl assign(person: Person, item: Item, lead: bool) {
    if not isinstance(item, Task) {
        raise PlanError(
            f"'{item.name}' is {item.kind_text()}, and only a task has a lead and helpers"
        );
    }
    if lead {
        leads = [item <-:Leads:<-];
        if leads and leads[0] is not person {
            raise PlanError(
                f"'{item.name}' is led by '{leads[0].name}', and a task has one lead at most: make "
                f"them a helper first",
            );
        }
    }
    person del ->:OnItem:-> item;
    if lead {
        person +>:Leads:+> item;
    } else {
        person +>:Helps:+> item;
    }
}

impl check_wait(gap: int, reason: str) {
    if gap < 0 {
        raise PlanError(f"a gap is 0 working days or more, not {gap}");
    }
    if reason and not reason.isprintable() {
        raise PlanError("a reason is one line of text");
    }
}

impl link(item: Item, other: Item, gap: int, reason: str) {
    item del ->:Waits:-> other;
    item +>:Waits(gap=gap, reason=reason):+> other;
}

impl wait_for(item: Item, other: Item, gap: int, reason: str) {
    check_wait(gap, reason);
    around = closed_by(item, other);
    if around {
        raise PlanError(f"that would make a loop: {loop_text(around)}");
    }
    link(item, other, gap, reason);
}
