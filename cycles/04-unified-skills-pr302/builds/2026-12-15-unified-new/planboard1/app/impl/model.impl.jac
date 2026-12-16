impl Task.kind -> str {
    return "task";
}

impl Task.duration -> int {
    return self.estimate or 0;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.duration -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.duration -> int {
    return 0;
}

impl Item.kind -> str {
    return "item";
}

impl Item.duration -> int {
    return 0;
}

impl clear_plan {
    for n in [root -->] {
        del n;
    }
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl valid_name(name: str) -> bool {
    return re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.\-]*", name) is not None and "+" not in name;
}

impl kind_of_name(name: str) -> str | None {
    item = find_item(name);
    if item is not None {
        return item.kind();
    }
    if find_person(name) is not None {
        return "person";
    }
    if find_team(name) is not None {
        return "team";
    }
    return None;
}

impl find_item(name: str) -> Item | None {
    called = name;
    found = [root --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_person(name: str) -> Person | None {
    called = name;
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_team(name: str) -> Team | None {
    called = name;
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl item_named(name: str) -> Item {
    item = find_item(name);
    if item is None {
        raise PlanError(f"there is no item named '{name}'");
    }
    return item;
}

impl person_named(name: str) -> Person {
    person = find_person(name);
    if person is None {
        raise PlanError(f"there is no person named '{name}'");
    }
    return person;
}

impl team_named(name: str) -> Team {
    team = find_team(name);
    if team is None {
        raise PlanError(f"there is no team named '{name}'");
    }
    return team;
}

impl all_items -> list[Item] {
    return sorted([root --> [?:Item]], key=lambda (i: Item) -> str { i.name });
}

impl all_people -> list[Person] {
    return sorted([root --> [?:Person]], key=lambda (p: Person) -> str { p.name });
}

impl all_teams -> list[Team] {
    return sorted([root --> [?:Team]], key=lambda (t: Team) -> str { t.name });
}

impl by_name(names: list[str]) -> list[str] {
    return sorted(set(names));
}

impl is_done(item: Item) -> bool {
    if not isinstance(item, Milestone) {
        return item.done;
    }
    known: dict[str, bool] = {};
    visiting: set[str] = set();
    def settle(m: Item) -> bool {
        key = jid(m);
        if key in known {
            return known[key];
        }
        if not isinstance(m, Milestone) {
            return m.done;
        }
        if key in visiting {
            return False;
        }
        visiting.add(key);
        result = True;
        for p in [m ->:WaitsFor:->] {
            if not settle(p) {
                result = False;
                break;
            }
        }
        visiting.discard(key);
        known[key] = result;
        return result;
    }
    return settle(item);
}

impl is_open(item: Item) -> bool {
    return not is_done(item);
}

impl lead_of(item: Item) -> Person | None {
    found = sorted([item <-:Leads:<-], key=lambda (p: Person) -> str { p.name });
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(item: Item) -> list[Person] {
    return sorted([item <-:Helps:<-], key=lambda (p: Person) -> str { p.name });
}

impl approver_of(item: Item) -> Person | None {
    found = sorted([item <-:Approves:<-], key=lambda (p: Person) -> str { p.name });
    if found {
        return found[0];
    }
    return None;
}

impl people_on(item: Item) -> list[Person] {
    return [item <-:Leads:<-] + [item <-:Helps:<-] + [item <-:Approves:<-];
}

impl prereqs(item: Item) -> list[Item] {
    return sorted([item ->:WaitsFor:->], key=lambda (i: Item) -> str { i.name });
}

impl dependents(item: Item) -> list[Item] {
    return sorted([item <-:WaitsFor:<-], key=lambda (i: Item) -> str { i.name });
}

impl waits_of(item: Item) -> list[Wait] {
    result: list[Wait] = [];
    for other in prereqs(item) {
        for e in [edge item ->:WaitsFor:-> other] {
            result.append(Wait(other=other, gap=e.gap, reason=e.reason));
        }
    }
    return result;
}

impl waited_by(item: Item) -> list[Wait] {
    result: list[Wait] = [];
    for other in dependents(item) {
        for e in [edge other ->:WaitsFor:-> item] {
            result.append(Wait(other=other, gap=e.gap, reason=e.reason));
        }
    }
    return result;
}

impl teams_of(person: Person) -> list[Team] {
    return sorted([person <-:Member:<-], key=lambda (t: Team) -> str { t.name });
}

impl members_of(team: Team) -> list[Person] {
    return sorted([team ->:Member:->], key=lambda (p: Person) -> str { p.name });
}

impl days(n: int) -> str {
    if n == 1 {
        return "1 working day";
    }
    return f"{n} working days";
}
