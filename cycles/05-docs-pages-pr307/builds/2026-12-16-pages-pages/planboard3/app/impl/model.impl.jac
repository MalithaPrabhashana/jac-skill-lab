impl kind_of(it: Item) -> str {
    if isinstance(it, Task) {
        return "task";
    }
    if isinstance(it, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration(it: Item) -> int {
    if isinstance(it, Task) {
        return it.estimate;
    }
    if isinstance(it, Approval) {
        return 1;
    }
    return 0;
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl all_items -> list[Item] {
    return [root --> [?:Item]];
}

impl all_people -> list[Person] {
    return [root --> [?:Person]];
}

impl all_teams -> list[Team] {
    return [root --> [?:Team]];
}

impl find_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    return found[0] if found else None;
}

impl find_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    return found[0] if found else None;
}

impl find_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    return found[0] if found else None;
}

impl item(called: str) -> Item {
    found = find_item(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl person(called: str) -> Person {
    found = find_person(called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl team(called: str) -> Team {
    found = find_team(called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl name_taken(called: str) -> bool {
    return find_item(called) is not None
        or find_person(called) is not None
        or find_team(called) is not None;
}

impl lead_of(it: Item) -> Person | None {
    for p in [it <-:Works:<-] {
        for e in [edge p ->:Works:-> it] {
            if e.role == "lead" {
                return p;
            }
        }
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    found: list[Person] = [];
    for p in [it <-:Works:<-] {
        for e in [edge p ->:Works:-> it] {
            if e.role == "helper" {
                found.append(p);
            }
        }
    }
    return found;
}

impl approver_of(it: Item) -> Person | None {
    if not isinstance(it, Approval) {
        return None;
    }
    found = [it <-:Approves:<-];
    return found[0] if found else None;
}

impl has_owner(it: Item) -> bool {
    if isinstance(it, Task) {
        return lead_of(it) is not None;
    }
    if isinstance(it, Approval) {
        return approver_of(it) is not None;
    }
    return True;
}

impl is_done(it: Item) -> bool {
    return done_within(it, {}, set());
}

impl done_within(it: Item, known: dict[str, bool], pending: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    key = jid(it);
    if key in known {
        return known[key];
    }
    if key in pending {
        return False;
    }
    pending.add(key);
    result = True;
    for p in [it ->:Waits:->] {
        if not done_within(p, known, pending) {
            result = False;
            break;
        }
    }
    pending.remove(key);
    known[key] = result;
    return result;
}

impl status_of(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl waits_for(it: Item) -> list[Link] {
    links: list[Link] = [];
    for p in [it ->:Waits:->] {
        for e in [edge it ->:Waits:-> p] {
            links.append(Link(other=p, gap=e.gap, reason=e.reason));
        }
    }
    return links;
}

impl waited_by(it: Item) -> list[Link] {
    links: list[Link] = [];
    for p in [it <-:Waits:<-] {
        for e in [edge p ->:Waits:-> it] {
            links.append(Link(other=p, gap=e.gap, reason=e.reason));
        }
    }
    return links;
}
