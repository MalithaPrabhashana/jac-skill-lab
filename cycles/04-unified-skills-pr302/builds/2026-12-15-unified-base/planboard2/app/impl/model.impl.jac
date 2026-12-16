impl Plan.items -> list[Item] {
    return [self --> [?:Item]];
}

impl Plan.people -> list[Person] {
    return [self --> [?:Person]];
}

impl Plan.teams -> list[Team] {
    return [self --> [?:Team]];
}

impl Plan.item(called: str) -> Item {
    found = [self --> [?:Item, name == called]];
    if not found {
        raise PlanError(f"there is no item named '{called}'");
    }
    return found[0];
}

impl Plan.person(called: str) -> Person {
    found = [self --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"there is no person named '{called}'");
    }
    return found[0];
}

impl Plan.team(called: str) -> Team {
    found = [self --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"there is no team named '{called}'");
    }
    return found[0];
}

impl Plan.has_item(called: str) -> bool {
    return len([self --> [?:Item, name == called]]) > 0;
}

impl Plan.has_person(called: str) -> bool {
    return len([self --> [?:Person, name == called]]) > 0;
}

impl Plan.has_team(called: str) -> bool {
    return len([self --> [?:Team, name == called]]) > 0;
}

impl Person.teams -> list[Team] {
    return [self <-:Member:<-];
}

impl Team.members -> list[Person] {
    return [self ->:Member:->];
}

impl Item.kind -> str {
    return "item";
}

impl Item.days -> int {
    return 0;
}

impl Item.lead -> Person | None {
    return None;
}

impl Item.helpers -> list[Person] {
    return [];
}

impl Item.finished -> bool {
    return self.done;
}

impl Item.waits_on -> list[Item] {
    return [self ->:WaitsFor:->];
}

impl Item.waited_by -> list[Item] {
    return [self <-:WaitsFor:<-];
}

impl Item.describe -> str {
    state = "done" if self.finished() else "open";
    return f"{self.kind()}, {state}";
}

impl Task.kind -> str {
    return "task";
}

impl Task.days -> int {
    return self.estimate;
}

impl Task.lead -> Person | None {
    found = [self <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl Task.helpers -> list[Person] {
    return [self <-:Helps:<-];
}

impl Task.describe -> str {
    state = "done" if self.finished() else "open";
    unit = "day" if self.estimate == 1 else "days";
    return f"task, {self.estimate} working {unit}, {state}";
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.days -> int {
    return 1;
}

impl Approval.lead -> Person | None {
    found = [self <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl Approval.describe -> str {
    state = "done" if self.finished() else "open";
    return f"approval, 1 working day, {state}";
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.finished -> bool {
    return self.reached(set(), {});
}

impl Milestone.reached(path: set[str], known: dict[str, bool]) -> bool {
    me = jid(self);
    if me in known {
        return known[me];
    }
    if me in path {
        return False;
    }
    path.add(me);
    result = True;
    for before in [self ->:WaitsFor:->] {
        if isinstance(before, Milestone) {
            if not before.reached(path, known) {
                result = False;
                break;
            }
        } elif not before.done {
            result = False;
            break;
        }
    }
    path.discard(me);
    known[me] = result;
    return result;
}

impl Milestone.describe -> str {
    state = "reached" if self.finished() else "open";
    return f"milestone, {state}";
}

impl new_plan(project: str, start: str) -> Plan {
    return root ++> Plan(project=project, start=start);
}

impl by_name(items: list[Item]) -> list[Item] {
    return sorted(items, key=lambda (i: Item) -> str { i.name });
}

impl Plan.add_person(called: str) -> Person {
    return self ++> Person(name=called);
}

impl Plan.add_team(called: str) -> Team {
    return self ++> Team(name=called);
}

impl Plan.add_task(called: str, estimate: int, done: bool = False) -> Task {
    return self ++> Task(name=called, estimate=estimate, done=done);
}

impl Plan.add_approval(called: str, done: bool = False) -> Approval {
    return self ++> Approval(name=called, done=done);
}

impl Plan.add_milestone(called: str) -> Milestone {
    return self ++> Milestone(name=called);
}

impl Team.admit(person: Person) {
    self +>:Member:+> person;
}

impl Item.wait_on(before: Item) -> WaitsFor | None {
    found = [edge self ->:WaitsFor:-> before];
    if found {
        return found[0];
    }
    return None;
}

impl Item.wait_for(before: Item, gap: int = 0, reason: str = "") {
    self +>:WaitsFor(gap=gap, reason=reason):+> before;
}

impl Task.set_lead(person: Person) {
    person del ->:Helps:-> self;
    person +>:Leads:+> self;
}

impl Task.add_helper(person: Person) {
    person del ->:Leads:-> self;
    person +>:Helps:+> self;
}

impl Task.release(person: Person) {
    person del ->:Leads:-> self;
    person del ->:Helps:-> self;
}

impl Approval.set_approver(person: Person) {
    for old in [self <-:Approves:<-] {
        old del ->:Approves:-> self;
    }
    person +>:Approves:+> self;
}
