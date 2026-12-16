impl Person.teams -> list[Team] {
    return [self <-:Member:<-];
}

impl Team.members -> list[Person] {
    return [self ->:Member:->];
}

impl Task.kind -> str {
    return "task";
}

impl Task.days -> int {
    return self.estimate;
}

impl Item.mark_done {
    self.done = True;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.days -> int {
    return 1;
}

impl Approval.approver -> Person {
    return [self <-:Approves:<-][0];
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.days -> int {
    return 0;
}

impl Milestone.mark_done {
    raise PlanError(
        f"'{self.name}' is a milestone: it is done when everything it waits for is done, and is "
        f"never marked by hand",
    );
}

impl Plan.items -> list[Item] {
    return [self ->:Holds:->][?:Item];
}

impl Plan.people -> list[Person] {
    return [self ->:Holds:->][?:Person];
}

impl Plan.teams -> list[Team] {
    return [self ->:Holds:->][?:Team];
}

impl Plan.item(called: str) -> Item {
    found = [self ->:Holds:-> [?:Item, name == called]];
    if not found {
        raise PlanError(f"no item is named '{called}'");
    }
    return found[0];
}

impl Plan.person(called: str) -> Person {
    found = [self ->:Holds:-> [?:Person, name == called]];
    if not found {
        raise PlanError(f"no person is named '{called}'");
    }
    return found[0];
}

impl Plan.team(called: str) -> Team {
    found = [self ->:Holds:-> [?:Team, name == called]];
    if not found {
        raise PlanError(f"no team is named '{called}'");
    }
    return found[0];
}

impl Plan.add_person(called: str) -> Person {
    if [self ->:Holds:-> [?:Person, name == called]] {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return self +>:Holds:+> Person(name=called);
}

impl Plan.add_team(called: str) -> Team {
    if [self ->:Holds:-> [?:Team, name == called]] {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return self +>:Holds:+> Team(name=called);
}

impl Plan.add_item(item: Item) {
    if [self ->:Holds:-> [?:Item, name == item.name]] {
        raise PlanError(f"there is already an item named '{item.name}'");
    }
    self +>:Holds:+> item;
}

impl Plan.add_approval(called: str, approver: Person) -> Approval {
    approval = Approval(name=called);
    self.add_item(approval);
    approver +>:Approves:+> approval;
    return approval;
}

impl join_team(person: Person, team: Team) {
    if [team ->:Member:-> person] {
        raise PlanError(f"'{person.name}' is already in team '{team.name}'");
    }
    team +>:Member:+> person;
}

impl Person.jobs -> list[Job] {
    leads = [Job(person=self, item=t, role=Role.LEAD) for t in [self ->:Leads:->]];
    helps = [Job(person=self, item=t, role=Role.HELPER) for t in [self ->:Helps:->]];
    approves = [Job(person=self, item=a, role=Role.APPROVER) for a in [self ->:Approves:->]];
    return leads + helps + approves;
}

impl Item.jobs -> list[Job] {
    return [];
}

impl Item.holdups -> list[Item] {
    return [self ->:Waits:->][?:Item, done == False];
}

impl Task.jobs -> list[Job] {
    leads = [Job(person=p, item=self, role=Role.LEAD) for p in [self <-:Leads:<-]];
    return leads + [Job(person=p, item=self, role=Role.HELPER) for p in self.helpers()];
}

impl Task.lead -> Person | None {
    leads = [self <-:Leads:<-];
    return leads[0] if leads else None;
}

impl Task.helpers -> list[Person] {
    return [self <-:Helps:<-];
}

impl Task.assign(person: Person, role: Role) {
    for job in self.jobs() {
        if job.person is person {
            raise PlanError(f"'{person.name}' is already on '{self.name}', as {job.role.value}");
        }
    }
    if role == Role.HELPER {
        person +>:Helps:+> self;
        return;
    }
    lead = self.lead();
    if lead is not None {
        raise PlanError(f"'{self.name}' already has a lead, '{lead.name}'");
    }
    person +>:Leads:+> self;
}

impl Approval.jobs -> list[Job] {
    return [Job(person=p, item=self, role=Role.APPROVER) for p in [self <-:Approves:<-]];
}

impl Plan.settle {
    for milestone in self.items()[?:Milestone] {
        milestone.done = False;
    }
    self spawn Settle();
}

impl Settle.begin with Plan entry {
    visit here.items()[?:Milestone];
}

impl Settle.reach with Milestone entry {
    if not here.done and not here.holdups() {
        here.done = True;
        visit [<-:Waits:<-][?:Milestone];
    }
}

impl Plan.add_task(called: str, estimate: int, lead: Person | None = None) -> Task {
    task = Task(name=called, estimate=estimate);
    self.add_item(task);
    if lead is not None {
        task.assign(lead, Role.LEAD);
    }
    return task;
}

impl Plan.add_milestone(called: str) -> Milestone {
    milestone = Milestone(name=called);
    self.add_item(milestone);
    return milestone;
}
