impl Item.kind -> str {
    return "item";
}

impl Item.length -> int {
    return 0;
}

impl Task.kind -> str {
    return "task";
}

impl Task.length -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.length -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.length -> int {
    return 0;
}

impl the_plan -> Plan {
    found = [root --> [?:Plan]];
    if not found {
        raise PlanError("the plan has not been started: run `planboard init`");
    }
    return found[0];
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

impl item_named(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl person_named(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl team_named(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_item(called: str) -> Item {
    it = item_named(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl find_person(called: str) -> Person {
    who = person_named(called);
    if who is None {
        raise PlanError(f"no person named '{called}'");
    }
    return who;
}

impl find_team(called: str) -> Team {
    t = team_named(called);
    if t is None {
        raise PlanError(f"no team named '{called}'");
    }
    return t;
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl wait_on(waiter: Item, target: Item) -> Waits | None {
    found = [edge waiter ->:Waits:-> target];
    if found {
        return found[0];
    }
    return None;
}

impl waits_for(it: Item) -> list[Item] {
    return [it ->:Waits:->];
}

impl waited_by(it: Item) -> list[Item] {
    return [it <-:Waits:<-];
}

impl is_done(it: Item) -> bool {
    return done_within(it, {});
}

impl done_within(it: Item, known: dict[str, bool]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if jid(it) in known {
        return known[jid(it)];
    }
    known[jid(it)] = False;
    for before in waits_for(it) {
        if not done_within(before, known) {
            return False;
        }
    }
    known[jid(it)] = True;
    return True;
}

impl is_open(it: Item) -> bool {
    return not is_done(it);
}
