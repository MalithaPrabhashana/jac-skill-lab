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

impl done_in(i: Item, memo: dict[str, bool], busy: set[str]) -> bool {
    key = jid(i);
    if key in memo {
        return memo[key];
    }
    if not isinstance(i, Milestone) {
        return i.marked;
    }
    if key in busy {
        return False;
    }
    busy.add(key);
    result = True;
    for w in [i ->:WaitsFor:->] {
        if not done_in(w, memo, busy) {
            result = False;
        }
    }
    busy.discard(key);
    memo[key] = result;
    return result;
}

impl is_done(i: Item) -> bool {
    return done_in(i, {}, set());
}

impl status_of(i: Item) -> str {
    return "done" if is_done(i) else "open";
}

impl lead_of(i: Item) -> Person | None {
    if isinstance(i, Task) {
        found = [i <-:Leads:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl helpers_of(i: Item) -> list[Person] {
    if isinstance(i, Task) {
        return sorted([i <-:Helps:<-], key=lambda (p: Person) -> str { p.name });
    }
    return [];
}

impl approver_of(i: Item) -> Person | None {
    if isinstance(i, Approval) {
        found = [i <-:Approves:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl owner_of(i: Item) -> Person | None {
    if isinstance(i, Approval) {
        return approver_of(i);
    }
    return lead_of(i);
}

impl by_name(i: Item) -> str {
    return i.name;
}

impl items_of(plan: Plan) -> list[Item] {
    return sorted([plan ->:HasItem:->], key=by_name);
}

impl people_of(plan: Plan) -> list[Person] {
    return sorted([plan ->:HasPerson:->], key=lambda (p: Person) -> str { p.name });
}

impl teams_of(plan: Plan) -> list[Team] {
    return sorted([plan ->:HasTeam:->], key=lambda (t: Team) -> str { t.name });
}

impl item_named(plan: Plan, called: str) -> Item | None {
    found = [plan ->:HasItem:->][?name == called];
    return found[0] if found else None;
}

impl person_named(plan: Plan, called: str) -> Person | None {
    found = [plan ->:HasPerson:->][?name == called];
    return found[0] if found else None;
}

impl team_named(plan: Plan, called: str) -> Team | None {
    found = [plan ->:HasTeam:->][?name == called];
    return found[0] if found else None;
}

impl find_item(plan: Plan, called: str) -> Item {
    found = item_named(plan, called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl find_person(plan: Plan, called: str) -> Person {
    found = person_named(plan, called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl find_team(plan: Plan, called: str) -> Team {
    found = team_named(plan, called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl waits_of(i: Item) -> list[WaitsFor] {
    return sorted([edge i ->:WaitsFor:->], key=lambda (e: WaitsFor) -> str { [e -->][0].name });
}

impl waiters_of(i: Item) -> list[WaitsFor] {
    return sorted([edge i <-:WaitsFor:<-], key=lambda (e: WaitsFor) -> str { [e <--][0].name });
}

impl wait_target(e: WaitsFor) -> Item {
    return [e -->][0];
}

impl wait_source(e: WaitsFor) -> Item {
    return [e <--][0];
}

impl prerequisites(i: Item) -> list[Item] {
    return sorted([i ->:WaitsFor:->], key=by_name);
}

impl dependents(i: Item) -> list[Item] {
    return sorted([i <-:WaitsFor:<-], key=by_name);
}
