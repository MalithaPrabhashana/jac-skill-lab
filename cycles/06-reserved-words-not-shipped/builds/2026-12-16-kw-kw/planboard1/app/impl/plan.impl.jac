impl Item.kind -> str {
    if isinstance(self, Task) {
        return "task";
    }
    if isinstance(self, Approval) {
        return "approval";
    }
    return "milestone";
}

impl Item.lead -> Person | None {
    found = [self <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl Item.helpers -> list[Person] {
    return [self <-:Helps:<-];
}

impl Item.approver -> Person | None {
    found = [self <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl Item.prerequisites -> list[Item] {
    return [self ->:WaitsFor:->];
}

impl Item.dependents -> list[Item] {
    return [self <-:WaitsFor:<-];
}

impl Plan.people -> list[Person] {
    return [self --> [?:Person]];
}

impl Plan.teams -> list[Team] {
    return [self --> [?:Team]];
}

impl Plan.items -> list[Item] {
    return [self --> [?:Item]];
}

impl Plan.find_person(called: str) -> Person | None {
    found = [self --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.find_team(called: str) -> Team | None {
    found = [self --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.find_item(called: str) -> Item | None {
    found = [self --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.person(called: str) -> Person {
    found = self.find_person(called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl Plan.team(called: str) -> Team {
    found = self.find_team(called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl Plan.item(called: str) -> Item {
    found = self.find_item(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl Plan.add_person(called: str) -> Person {
    check_name("person", called);
    if self.find_person(called) is not None {
        raise PlanError(f"there is a person named '{called}' already");
    }
    return self ++> Person(name=called);
}

impl Plan.add_team(called: str) -> Team {
    check_name("team", called);
    if self.find_team(called) is not None {
        raise PlanError(f"there is a team named '{called}' already");
    }
    return self ++> Team(name=called);
}

impl Plan.join(who: str, team_name: str) {
    p = self.person(who);
    t = self.team(team_name);
    if p in [t ->:Member:->] {
        raise PlanError(f"'{who}' is in team '{team_name}' already");
    }
    t +>:Member:+> p;
}

impl Plan.leave(who: str, team_name: str) {
    p = self.person(who);
    t = self.team(team_name);
    if p not in [t ->:Member:->] {
        raise PlanError(f"'{who}' is not in team '{team_name}'");
    }
    t del ->:Member:-> p;
}

impl Plan.add_task(called: str, estimate: int) -> Task {
    check_name("item", called);
    if self.find_item(called) is not None {
        raise PlanError(f"there is an item named '{called}' already");
    }
    if estimate < 1 {
        raise PlanError(
            f"a task's estimate is a whole number of working days, 1 or more, not {estimate}"
        );
    }
    return self ++> Task(name=called, estimate=estimate);
}

impl Plan.add_approval(called: str, approver_name: str) -> Approval {
    check_name("item", called);
    if self.find_item(called) is not None {
        raise PlanError(f"there is an item named '{called}' already");
    }
    p = self.person(approver_name);
    a = self ++> Approval(name=called);
    p +>:Approves:+> a;
    return a;
}

impl Plan.add_milestone(called: str) -> Milestone {
    check_name("item", called);
    if self.find_item(called) is not None {
        raise PlanError(f"there is an item named '{called}' already");
    }
    return self ++> Milestone(name=called);
}

impl Plan.mark_done(called: str) -> bool {
    it = self.item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{called}' is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done {
        return False;
    }
    it.done = True;
    done_cache.clear();
    return True;
}

impl Plan.reopen(called: str) -> bool {
    it = self.item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{called}' is a milestone: it is open while anything it waits for is open, and "
            f"cannot be reopened by hand",
        );
    }
    if not it.done {
        return False;
    }
    it.done = False;
    done_cache.clear();
    return True;
}

impl Plan.assign(who: str, item_name: str, role: str) {
    p = self.person(who);
    it = self.item(item_name);
    if isinstance(it, Milestone) {
        raise PlanError(f"'{item_name}' is a milestone: nobody is assigned to a milestone");
    }
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(
                f"'{item_name}' is an approval: it has one approver and no lead or helpers (use "
                f"--approver)",
            );
        }
        for old in [it <-:Approves:<-] {
            old del ->:Approves:-> it;
        }
        p +>:Approves:+> it;
        return;
    }
    if role == "approver" {
        raise PlanError(f"'{item_name}' is a task: only an approval has an approver");
    }
    if role == "lead" {
        current = it.lead();
        if current is not None {
            if current == p {
                raise PlanError(f"'{who}' leads '{item_name}' already");
            }
            raise PlanError(
                f"'{item_name}' has a lead already, '{current.name}': unassign them first"
            );
        }
        p del ->:Helps:-> it;
        p +>:Leads:+> it;
        return;
    }
    if p in it.helpers() {
        raise PlanError(f"'{who}' helps on '{item_name}' already");
    }
    p del ->:Leads:-> it;
    p +>:Helps:+> it;
}

impl Plan.unassign(who: str, item_name: str) {
    p = self.person(who);
    it = self.item(item_name);
    if isinstance(it, Approval) and it.approver() == p {
        raise PlanError(
            f"'{who}' approves '{item_name}', and an approval always has one approver: assign "
            f"another with --approver",
        );
    }
    if it.lead() != p and p not in it.helpers() {
        raise PlanError(f"'{who}' is not on '{item_name}'");
    }
    p del ->:Leads:-> it;
    p del ->:Helps:-> it;
}

impl Plan.add_holiday(day: str) -> bool {
    if day in self.holidays {
        return False;
    }
    self.holidays.append(day);
    self.holidays.sort();
    return True;
}

impl Plan.remove_holiday(day: str) -> bool {
    if day not in self.holidays {
        return False;
    }
    self.holidays.remove(day);
    return True;
}

impl check_name(what: str, called: str) {
    if called.strip() == "" {
        raise PlanError(f"a {what}'s name cannot be empty");
    }
    if called != called.strip() {
        raise PlanError(f"a {what}'s name cannot start or end with a space: '{called}'");
    }
    if called.startswith("-") {
        raise PlanError(f"a {what}'s name cannot start with '-': '{called}'");
    }
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl items_led(p: Person) -> list[Item] {
    return [p ->:Leads:->];
}

impl items_helped(p: Person) -> list[Item] {
    return [p ->:Helps:->];
}

impl items_approved(p: Person) -> list[Item] {
    return [p ->:Approves:->];
}

impl wait_edge(waiter: Item, on: Item) -> WaitsFor | None {
    found = [edge waiter ->:WaitsFor:-> on];
    if found {
        return found[0];
    }
    return None;
}

impl waits_of(waiter: Item) -> list[Wait] {
    out: list[Wait] = [];
    for on in [waiter ->:WaitsFor:->] {
        e = wait_edge(waiter, on);
        if e is not None {
            out.append(Wait(waiter=waiter, on=on, gap=e.gap, reason=e.reason));
        }
    }
    return out;
}

impl waits_on(on: Item) -> list[Wait] {
    out: list[Wait] = [];
    for waiter in [on <-:WaitsFor:<-] {
        e = wait_edge(waiter, on);
        if e is not None {
            out.append(Wait(waiter=waiter, on=on, gap=e.gap, reason=e.reason));
        }
    }
    return out;
}

impl link_wait(waiter: Item, on: Item, gap: int, reason: str) {
    waiter +>:WaitsFor(gap=gap, reason=reason):+> on;
    done_cache.clear();
}

impl unlink_wait(waiter: Item, on: Item) -> bool {
    if wait_edge(waiter, on) is None {
        return False;
    }
    waiter del ->:WaitsFor:-> on;
    done_cache.clear();
    return True;
}

impl is_done(it: Item) -> bool {
    return done_in(it, done_cache);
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
    result = True;
    for pre in it.prerequisites() {
        if not done_in(pre, memo) {
            result = False;
            break;
        }
    }
    memo[key] = result;
    return result;
}

impl owner(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return it.approver();
    }
    return it.lead();
}
