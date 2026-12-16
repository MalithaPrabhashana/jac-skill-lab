impl Item.kind -> str {
    return "item";
}

impl Item.days -> int {
    return 0;
}

impl Task.kind -> str {
    return "task";
}

impl Task.days -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.days -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Plan.items -> list[Item] {
    return [self ->:HasItem:->];
}

impl Plan.people -> list[Person] {
    return [self ->:HasPerson:->];
}

impl Plan.teams -> list[Team] {
    return [self ->:HasTeam:->];
}

impl Plan.item(called: str) -> Item {
    found = [self ->:HasItem:->][?:Item, name == called];
    if not found {
        raise PlanError(f'there is no item "{called}"');
    }
    return found[0];
}

impl Plan.person(called: str) -> Person {
    found = [self ->:HasPerson:->][?:Person, name == called];
    if not found {
        raise PlanError(f'there is no person "{called}"');
    }
    return found[0];
}

impl Plan.team(called: str) -> Team {
    found = [self ->:HasTeam:->][?:Team, name == called];
    if not found {
        raise PlanError(f'there is no team "{called}"');
    }
    return found[0];
}

impl Item.a_kind -> str {
    kind = self.kind();
    return ("an " if kind[0] in "aeiou" else "a ") + kind;
}

impl Waits.waiter -> Item {
    return [self <--][0];
}

impl Waits.needed -> Item {
    return [self -->][0];
}
