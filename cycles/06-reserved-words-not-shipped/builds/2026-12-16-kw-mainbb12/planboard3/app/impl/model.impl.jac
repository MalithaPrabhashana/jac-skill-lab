impl Item.kind -> str {
    return "item";
}

impl Item.duration -> int {
    return 0;
}

impl Task.kind -> str {
    return "task";
}

impl Task.duration -> int {
    return self.estimate;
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

impl the_plan -> Plan {
    found = [root --> [?:Plan]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl all_items -> list[Item] {
    return sorted([root --> [?:Item]], key=lambda (i: Item) -> int { i.seq });
}

impl all_people -> list[Person] {
    return [root --> [?:Person]];
}

impl all_teams -> list[Team] {
    return [root --> [?:Team]];
}

impl find_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl need_item(called: str) -> Item {
    it = find_item(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl need_person(called: str) -> Person {
    p = find_person(called);
    if p is None {
        raise PlanError(f"no person named '{called}'");
    }
    return p;
}

impl need_team(called: str) -> Team {
    t = find_team(called);
    if t is None {
        raise PlanError(f"no team named '{called}'");
    }
    return t;
}

impl next_seq -> int {
    top = 0;
    for it in [root --> [?:Item]] {
        top = max(top, it.seq);
    }
    return top + 1;
}

impl waits_for(it: Item) -> list[Link] {
    links: list[Link] = [];
    for e in [edge it ->:Waits:->] {
        other: Item = [e -->][0];
        links.append(Link(other=other, gap=e.gap, reason=e.reason));
    }
    return sorted(links, key=lambda (l: Link) -> int { l.other.seq });
}

impl waited_on_by(it: Item) -> list[Link] {
    links: list[Link] = [];
    for e in [edge it <-:Waits:<-] {
        other: Item = [e <--][0];
        links.append(Link(other=other, gap=e.gap, reason=e.reason));
    }
    return sorted(links, key=lambda (l: Link) -> int { l.other.seq });
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return sorted([it <-:Helps:<-], key=lambda (p: Person) -> str { p.name });
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl has_owner(it: Item) -> bool {
    return lead_of(it) is not None or approver_of(it) is not None;
}

impl teams_of(p: Person) -> list[Team] {
    return sorted([p <-:Member:<-], key=lambda (t: Team) -> str { t.name });
}

impl members_of(t: Team) -> list[Person] {
    return sorted([t ->:Member:->], key=lambda (p: Person) -> str { p.name });
}

impl is_done(it: Item) -> bool {
    return done_within(it, {}, set());
}

impl done_within(it: Item, known: dict[str, bool], active: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if it.name in known {
        return known[it.name];
    }
    if it.name in active {
        return False;
    }
    active.add(it.name);
    result = True;
    for l in waits_for(it) {
        if not done_within(l.other, known, active) {
            result = False;
            break;
        }
    }
    active.discard(it.name);
    known[it.name] = result;
    return result;
}

impl clear_plan {
    for n in [root -->] {
        del n;
    }
}
