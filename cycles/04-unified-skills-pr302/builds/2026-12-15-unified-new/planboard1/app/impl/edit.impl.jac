impl fresh_name(name: str) {
    if not valid_name(name) {
        raise UsageError(
            f"'{name}' is not a valid name: use letters, digits, '_', '-' and '.', starting with a "
            f"letter or digit",
        );
    }
    taken = kind_of_name(name);
    if taken is not None {
        raise PlanError(f"the name '{name}' is taken already, by a {taken}");
    }
}

impl add_person(name: str) -> str {
    fresh_name(name);
    root ++> Person(name=name);
    return f"added person {name}";
}

impl add_team(name: str) -> str {
    fresh_name(name);
    root ++> Team(name=name);
    return f"added team {name}";
}

impl join_team(person_name: str, team_name: str) -> str {
    person = person_named(person_name);
    team = team_named(team_name);
    if person in [team ->:Member:->] {
        return f"{person.name} is in team {team.name} already";
    }
    team +>:Member:+> person;
    return f"{person.name} is now in team {team.name}";
}

impl leave_team(person_name: str, team_name: str) -> str {
    person = person_named(person_name);
    team = team_named(team_name);
    if person not in [team ->:Member:->] {
        raise PlanError(f"{person.name} is not in team {team.name}");
    }
    team del ->:Member:-> person;
    return f"{person.name} has left team {team.name}";
}

impl add_task(name: str, estimate: int, title: str) -> str {
    fresh_name(name);
    if estimate < 1 {
        raise UsageError("a task's estimate is a whole number of working days, 1 or more");
    }
    root ++> Task(name=name, title=title, estimate=estimate);
    return f"added task {name} ({days(estimate)})";
}

impl add_approval(name: str, approver_name: str, title: str) -> str {
    fresh_name(name);
    approver = person_named(approver_name);
    item = root ++> Approval(name=name, title=title);
    approver +>:Approves:+> item;
    return f"added approval {name}, approved by {approver.name}";
}

impl add_milestone(name: str, title: str) -> str {
    fresh_name(name);
    root ++> Milestone(name=name, title=title);
    return f"added milestone {name}";
}

impl add_holiday(day: str) -> str {
    proj = project();
    if day in proj.holidays {
        return f"{day} is a holiday already";
    }
    proj.holidays = sorted(proj.holidays + [day]);
    return f"added holiday {day}";
}

impl mark_done(name: str) -> str {
    item = item_named(name);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"{item.name} is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if item.done {
        return f"{item.name} is done already";
    }
    item.done = True;
    return f"marked {item.name} done";
}

impl reopen(name: str) -> str {
    item = item_named(name);
    if isinstance(item, Milestone) {
        raise PlanError(
            f"{item.name} is a milestone: it is open while anything it waits for is open"
        );
    }
    if not item.done {
        return f"{item.name} is open already";
    }
    item.done = False;
    return f"reopened {item.name}";
}

impl assign(item_name: str, person_name: str, role: str) -> str {
    item = item_named(item_name);
    person = person_named(person_name);
    if isinstance(item, Milestone) {
        raise PlanError(f"{item.name} is a milestone, and a milestone has nobody assigned");
    }
    if role == "approver" {
        if not isinstance(item, Approval) {
            raise PlanError(f"{item.name} is a {item.kind()}; only an approval has an approver");
        }
        before = approver_of(item);
        if before is person {
            return f"{person.name} is the approver of {item.name} already";
        }
        for p in [item <-:Approves:<-] {
            p del ->:Approves:-> item;
        }
        person +>:Approves:+> item;
        if before is not None {
            return f"{person.name} is now the approver of {item.name}, in place of {before.name}";
        }
        return f"{person.name} is now the approver of {item.name}";
    }
    if not isinstance(item, Task) {
        raise PlanError(
            f"{item.name} is an approval: it has one approver and no lead or helpers; use --as "
            f"approver to change who approves it",
        );
    }
    if role == "lead" {
        lead = lead_of(item);
        if lead is person {
            return f"{person.name} is the lead of {item.name} already";
        }
        if lead is not None {
            raise PlanError(
                f"{item.name} has a lead already, {lead.name}; `planboard unassign {item.name} "
                f"{lead.name}` first",
            );
        }
        note = "";
        if person in [item <-:Helps:<-] {
            person del ->:Helps:-> item;
            note = ", no longer a helper";
        }
        person +>:Leads:+> item;
        return f"{person.name} is now the lead of {item.name}{note}";
    }
    if person in [item <-:Helps:<-] {
        return f"{person.name} is a helper on {item.name} already";
    }
    note = "";
    if person in [item <-:Leads:<-] {
        person del ->:Leads:-> item;
        note = ", no longer its lead";
    }
    person +>:Helps:+> item;
    return f"{person.name} is now a helper on {item.name}{note}";
}

impl unassign(item_name: str, person_name: str) -> str {
    item = item_named(item_name);
    person = person_named(person_name);
    if person in [item <-:Approves:<-] {
        raise PlanError(
            f"{person.name} approves {item.name}, and an approval always has one approver; assign "
            f"another with --as approver",
        );
    }
    if person in [item <-:Leads:<-] {
        person del ->:Leads:-> item;
        return f"{person.name} is no longer the lead of {item.name}";
    }
    if person in [item <-:Helps:<-] {
        person del ->:Helps:-> item;
        return f"{person.name} is no longer a helper on {item.name}";
    }
    raise PlanError(f"{person.name} is not on {item.name}");
}

impl add_wait(item_name: str, on_name: str, gap: int | None, reason: str | None) -> str {
    item = item_named(item_name);
    other = item_named(on_name);
    if gap is not None and gap < 0 {
        raise UsageError("a gap is a whole number of working days, 0 or more");
    }
    if item is other {
        raise PlanError(
            f"{item.name} cannot wait for itself: that is a loop: {item.name} -> {item.name}"
        );
    }
    loop = loop_through(item, other);
    if loop {
        raise PlanError(
            f"{item.name} cannot wait for {other.name}: that would make a loop: "
                + " -> ".join([i.name for i in loop]),
        );
    }
    existing = [edge item ->:WaitsFor:-> other];
    if existing {
        e = existing[0];
        if gap is not None {
            e.gap = gap;
        }
        if reason is not None {
            e.reason = reason;
        }
        return f"{item.name} already waits for {other.name}; now {wait_detail(e.gap, e.reason)}";
    }
    item +>:WaitsFor(gap=gap or 0, reason=reason or ""):+> other;
    return f"{item.name} now waits for {other.name}, {wait_detail(gap or 0, reason or '')}";
}

impl wait_detail(gap: int, reason: str) -> str {
    text = f"with a gap of {days(gap)}" if gap else "with no gap";
    if reason {
        text += f" (\"{reason}\")";
    }
    return text;
}

impl remove_wait(item_name: str, on_name: str) -> str {
    item = item_named(item_name);
    other = item_named(on_name);
    if other not in [item ->:WaitsFor:->] {
        raise PlanError(f"{item.name} does not wait for {other.name}");
    }
    item del ->:WaitsFor:-> other;
    return f"{item.name} no longer waits for {other.name}";
}
