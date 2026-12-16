impl Task.kind -> str {
    return "task";
}

impl Task.days -> int {
    return self.estimate;
}

impl Task.unowned -> bool {
    return not [self <-:Leads:<-];
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.days -> int {
    return 1;
}

impl Approval.unowned -> bool {
    return not [self <-:Approves:<-];
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.days -> int {
    return 0;
}

impl Milestone.unowned -> bool {
    return False;
}

impl Plan.people -> list[Person] {
    return [self ->:Holds:-> [?:Person]];
}

impl Plan.teams -> list[Team] {
    return [self ->:Holds:-> [?:Team]];
}

impl Plan.items -> list[Item] {
    return [self ->:Holds:-> [?:Item]];
}

impl Plan.person(called: str) -> Person {
    found = self.people()[?name == called];
    if not found {
        raise PlanError(f"there is no person named '{called}'");
    }
    return found[0];
}

impl Plan.team(called: str) -> Team {
    found = self.teams()[?name == called];
    if not found {
        raise PlanError(f"there is no team named '{called}'");
    }
    return found[0];
}

impl Plan.item(called: str) -> Item {
    found = self.items()[?name == called];
    if not found {
        raise PlanError(f"there is no item named '{called}'");
    }
    return found[0];
}

impl Leads.role -> str {
    return "lead";
}

impl Helps.role -> str {
    return "helper";
}

impl Approves.role -> str {
    return "approver";
}

impl parse_day(text: str) -> date {
    try {
        if len(text) == 10 {
            return date.fromisoformat(text);
        }
    } except ValueError {}
    raise ValueError(f"'{text}' is not a date written YYYY-MM-DD");
}

impl Item.kind_text -> str {
    return f"{'an' if self.kind() == 'approval' else 'a'} {self.kind()}";
}
