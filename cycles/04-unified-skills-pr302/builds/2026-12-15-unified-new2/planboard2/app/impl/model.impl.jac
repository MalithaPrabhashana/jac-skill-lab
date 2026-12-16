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

impl all_items -> list[Item] {
    return sorted([root --> [?:Item]], key=name_of_item);
}

impl all_people -> list[Person] {
    return sorted([root --> [?:Person]], key=lambda (p: Person) -> str { p.name });
}

impl all_teams -> list[Team] {
    return sorted([root --> [?:Team]], key=lambda (t: Team) -> str { t.name });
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
    found = item_named(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl find_person(called: str) -> Person {
    found = person_named(called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl find_team(called: str) -> Team {
    found = team_named(called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl kind_of(item: Item) -> str {
    if isinstance(item, Task) {
        return "task";
    }
    if isinstance(item, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration_of(item: Item) -> int {
    if isinstance(item, Task) {
        return item.estimate;
    }
    if isinstance(item, Approval) {
        return 1;
    }
    return 0;
}

impl lead_of(item: Item) -> Person | None {
    if isinstance(item, Task) {
        found = [item <-:Leads:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl approver_of(item: Item) -> Person | None {
    if isinstance(item, Approval) {
        found = [item <-:Approves:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl owner_of(item: Item) -> Person | None {
    if isinstance(item, Approval) {
        return approver_of(item);
    }
    return lead_of(item);
}

impl helpers_of(item: Item) -> list[Person] {
    if isinstance(item, Task) {
        return sorted([item <-:Helps:<-], key=lambda (p: Person) -> str { p.name });
    }
    return [];
}

impl teams_of(person: Person) -> list[Team] {
    return sorted([person ->:MemberOf:->], key=lambda (t: Team) -> str { t.name });
}

impl members_of(team: Team) -> list[Person] {
    return sorted([team <-:MemberOf:<-], key=lambda (p: Person) -> str { p.name });
}

impl waits_out(item: Item) -> list[WaitsFor] {
    return sorted(
        [edge item ->:WaitsFor:->], key=lambda (w: WaitsFor) -> str { wait_target(w).name }
    );
}

impl waits_in(item: Item) -> list[WaitsFor] {
    return sorted(
        [edge item <-:WaitsFor:<-], key=lambda (w: WaitsFor) -> str { wait_source(w).name }
    );
}

impl wait_source(link: WaitsFor) -> Item {
    return [link <--][0];
}

impl wait_target(link: WaitsFor) -> Item {
    return [link -->][0];
}

impl is_done(item: Item) -> bool {
    return settled(item, {}, set());
}

impl settled(item: Item, known: dict[str, bool], on_path: set[str]) -> bool {
    if not isinstance(item, Milestone) {
        return item.done;
    }
    key = jid(item);
    if key in known {
        return known[key];
    }
    if key in on_path {
        return False;
    }
    on_path.add(key);
    result = True;
    for before in [item ->:WaitsFor:->] {
        if not settled(before, known, on_path) {
            result = False;
            break;
        }
    }
    on_path.remove(key);
    known[key] = result;
    return result;
}

impl is_open(item: Item) -> bool {
    return not is_done(item);
}

impl name_of_item(item: Item) -> str {
    return item.name;
}
