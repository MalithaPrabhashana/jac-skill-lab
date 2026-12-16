impl items_of(plan: Plan) -> list[Item] {
    return [plan --> [?:Item]];
}

impl people_of(plan: Plan) -> list[Person] {
    return [plan --> [?:Person]];
}

impl teams_of(plan: Plan) -> list[Team] {
    return [plan --> [?:Team]];
}

impl find_item(plan: Plan, called: str) -> Item | None {
    found = [plan --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_person(plan: Plan, called: str) -> Person | None {
    found = [plan --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_team(plan: Plan, called: str) -> Team | None {
    found = [plan --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl item_named(plan: Plan, called: str) -> Item {
    found = find_item(plan, called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl person_named(plan: Plan, called: str) -> Person {
    found = find_person(plan, called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl team_named(plan: Plan, called: str) -> Team {
    found = find_team(plan, called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl kind_of(i: Item) -> str {
    if isinstance(i, Task) {
        return "task";
    }
    if isinstance(i, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration_of(i: Item) -> int {
    if isinstance(i, Task) {
        return i.estimate;
    }
    if isinstance(i, Approval) {
        return 1;
    }
    return 0;
}

impl waits_on(i: Item) -> list[Item] {
    return [i ->:WaitsFor:->];
}

impl waited_by(i: Item) -> list[Item] {
    return [i <-:WaitsFor:<-];
}

impl wait_link(waiter: Item, on: Item) -> WaitsFor {
    return [edge waiter ->:WaitsFor:-> on][0];
}

impl people_on(i: Item, role: str) -> list[Person] {
    return [i <-:Works:role == role:<-];
}

impl lead_of(i: Item) -> Person | None {
    leads = people_on(i, LEAD);
    if leads {
        return leads[0];
    }
    return None;
}

impl owner_of(i: Item) -> Person | None {
    if isinstance(i, Approval) {
        approvers = people_on(i, APPROVER);
        if approvers {
            return approvers[0];
        }
        return None;
    }
    return lead_of(i);
}

impl roles_of(p: Person) -> list[tuple[Item, str]] {
    out: list[tuple[Item, str]] = [];
    for i in [p ->:Works:->] {
        for e in [edge p ->:Works:-> i] {
            out.append((i, e.role));
        }
    }
    return out;
}

impl teams_with(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl is_done(i: Item) -> bool {
    if not isinstance(i, Milestone) {
        return i.done;
    }
    known: dict[str, bool] = {};
    pending: set[str] = set();
    def settle(m: Item) -> bool {
        key = jid(m);
        if key in known {
            return known[key];
        }
        if not isinstance(m, Milestone) {
            return m.done;
        }
        if key in pending {
            return False;
        }
        pending.add(key);
        answer = True;
        for before in waits_on(m) {
            if not settle(before) {
                answer = False;
                break;
            }
        }
        pending.discard(key);
        known[key] = answer;
        return answer;
    }
    return settle(i);
}

impl by_name(things: list[Item]) -> list[Item] {
    return sorted(things, key=lambda (t: Item) -> str { t.name });
}
