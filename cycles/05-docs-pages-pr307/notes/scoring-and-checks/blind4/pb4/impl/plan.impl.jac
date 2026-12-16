impl parse_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl check_name(name: str, what: str) {
    if name.strip() == "" or name != name.strip() or " " in name or "+" in name {
        raise PlanError(
            f"'{name}' cannot name a {what}: use letters, digits, '-' or '_', with no spaces or '+'"
        );
    }
}

impl new_plan(project: str, start: str) -> Plan {
    parse_date(start);
    return root ++> Plan(project=project, start=start);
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

impl duration(i: Item) -> int {
    if isinstance(i, Task) {
        return i.estimate;
    }
    if isinstance(i, Approval) {
        return 1;
    }
    return 0;
}

impl items_of(plan: Plan) -> list[Item] {
    return [plan ->:HasItem:->];
}

impl people_of(plan: Plan) -> list[Person] {
    return [plan ->:HasPerson:->];
}

impl teams_of(plan: Plan) -> list[Team] {
    return [plan ->:HasTeam:->];
}

impl find_item(plan: Plan, called: str) -> Item {
    found = [plan ->:HasItem:-> [?:Item, name == called]];
    if not found {
        raise PlanError(f"no item named '{called}'");
    }
    return found[0];
}

impl find_person(plan: Plan, called: str) -> Person {
    found = [plan ->:HasPerson:-> [?:Person, name == called]];
    if not found {
        raise PlanError(f"no person named '{called}'");
    }
    return found[0];
}

impl find_team(plan: Plan, called: str) -> Team {
    found = [plan ->:HasTeam:-> [?:Team, name == called]];
    if not found {
        raise PlanError(f"no team named '{called}'");
    }
    return found[0];
}

impl has_item(plan: Plan, called: str) -> bool {
    return len([plan ->:HasItem:-> [?:Item, name == called]]) > 0;
}

impl add_person(plan: Plan, called: str) -> Person {
    check_name(called, "person");
    if [plan ->:HasPerson:-> [?:Person, name == called]] {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return plan +>:HasPerson:+> Person(name=called);
}

impl add_team(plan: Plan, called: str) -> Team {
    check_name(called, "team");
    if [plan ->:HasTeam:-> [?:Team, name == called]] {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return plan +>:HasTeam:+> Team(name=called);
}

impl join_team(plan: Plan, who: str, team_name: str) {
    p = find_person(plan, who);
    t = find_team(plan, team_name);
    if p in [t ->:Member:->] {
        raise PlanError(f"{who} is already in {team_name}");
    }
    t +>:Member:+> p;
}

impl add_holiday(plan: Plan, day: str) {
    d = parse_date(day);
    if d.isoformat() in plan.holidays {
        raise PlanError(f"{day} is already a holiday");
    }
    plan.holidays.append(d.isoformat());
    plan.holidays.sort();
}

impl add_item(plan: Plan, item: Item) -> Item {
    check_name(item.name, "work item");
    if has_item(plan, item.name) {
        raise PlanError(f"there is already an item named '{item.name}'");
    }
    return plan +>:HasItem:+> item;
}

impl add_task(plan: Plan, name: str, estimate: int) -> Task {
    if estimate < 1 or estimate > MOST_DAYS {
        raise PlanError(f"a task's estimate is a whole number of working days, 1 to {MOST_DAYS}");
    }
    t = Task(name=name, estimate=estimate);
    add_item(plan, t);
    return t;
}

impl add_approval(plan: Plan, name: str, approver: str) -> Approval {
    p = find_person(plan, approver);
    a = Approval(name=name);
    add_item(plan, a);
    p +>:Approves:+> a;
    return a;
}

impl add_milestone(plan: Plan, name: str) -> Milestone {
    m = Milestone(name=name);
    add_item(plan, m);
    return m;
}

impl mark_done(plan: Plan, name: str) -> Item {
    i = find_item(plan, name);
    if isinstance(i, Milestone) {
        raise PlanError(f"{name} is a milestone: it is done when everything it waits for is done");
    }
    if i.done {
        raise PlanError(f"{name} is done already");
    }
    i.done = True;
    return i;
}

impl prereqs(i: Item) -> list[Item] {
    return [i ->:Waits:->];
}

impl dependents(i: Item) -> list[Item] {
    return [i <-:Waits:<-];
}

impl done_within(i: Item, seen: set[str]) -> bool {
    if not isinstance(i, Milestone) {
        return i.done;
    }
    if jid(i) in seen {
        return False;
    }
    seen.add(jid(i));
    for p in prereqs(i) {
        if not done_within(p, seen) {
            return False;
        }
    }
    return True;
}

impl is_done(i: Item) -> bool {
    return done_within(i, set());
}

impl lead_of(i: Item) -> Person | None {
    if isinstance(i, Task) {
        leads = [i <-:Leads:<-];
        if leads {
            return leads[0];
        }
    }
    if isinstance(i, Approval) {
        approvers = [i <-:Approves:<-];
        if approvers {
            return approvers[0];
        }
    }
    return None;
}

impl helpers_of(i: Item) -> list[Person] {
    if isinstance(i, Task) {
        return [i <-:Helps:<-];
    }
    return [];
}

impl raw_str(d: dict[str, any], key: str, fallback: str) -> str {
    v = d.get(key, fallback);
    if isinstance(v, str) {
        return v;
    }
    return fallback;
}

impl raw_int(d: dict[str, any], key: str, fallback: int) -> int {
    v = d.get(key, fallback);
    if isinstance(v, int) and not isinstance(v, bool) {
        return v;
    }
    return fallback;
}

impl raw_list(d: dict[str, any], key: str) -> list[any] {
    v = d.get(key, []);
    if isinstance(v, list) {
        return v;
    }
    return [];
}

impl raw_names(d: dict[str, any], key: str) -> list[str] {
    return [v for v in raw_list(d, key) if isinstance(v, str)];
}

impl read_raw(path: str) -> dict[str, any] {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with 'planboard init'");
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    raw: any = None;
    try {
        raw = json.loads(text);
    } except Exception as e {
        raise PlanError(f"{path} is not JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: it should be a JSON object");
    }
    return raw;
}

impl build_plan(raw: dict[str, any]) -> Plan {
    plan = root ++> Plan(project=raw_str(raw, "project", ""), start=raw_str(raw, "start", ""));
    plan.holidays = raw_names(raw, "holidays");
    people: dict[str, Person] = {};
    for name in raw_names(raw, "people") {
        if name not in people {
            people[name] = plan +>:HasPerson:+> Person(name=name);
        }
    }
    seen_teams: set[str] = set();
    for t in raw_list(raw, "teams") {
        if not isinstance(t, dict) {
            continue;
        }
        tname = raw_str(t, "name", "");
        if tname == "" or tname in seen_teams {
            continue;
        }
        seen_teams.add(tname);
        team = plan +>:HasTeam:+> Team(name=tname);
        for m in raw_names(t, "members") {
            if m in people and people[m] not in [team ->:Member:->] {
                team +>:Member:+> people[m];
            }
        }
    }
    items: dict[str, Item] = {};
    kept: list[dict[str, any]] = [];
    for r in raw_list(raw, "items") {
        if not isinstance(r, dict) {
            continue;
        }
        name = raw_str(r, "name", "");
        if name == "" or name in items {
            continue;
        }
        kind = raw_str(r, "kind", "");
        it: Item | None = None;
        if kind == "task" {
            it = Task(name=name, estimate=min(max(raw_int(r, "estimate", 1), 0), MOST_DAYS));
        } elif kind == "approval" {
            it = Approval(name=name);
        } elif kind == "milestone" {
            it = Milestone(name=name);
        }
        if it is None {
            continue;
        }
        done = r.get("done", False);
        it.done = isinstance(done, bool) and done and not isinstance(it, Milestone);
        items[name] = it;
        plan +>:HasItem:+> it;
        kept.append(r);
    }
    for r in kept {
        it = items[raw_str(r, "name", "")];
        if isinstance(it, Task) {
            lead = raw_str(r, "lead", "");
            if lead in people {
                people[lead] +>:Leads:+> it;
            }
            for h in raw_names(r, "helpers") {
                if h in people and people[h] not in [it <-:Helps:<-] and h != lead {
                    people[h] +>:Helps:+> it;
                }
            }
        } elif isinstance(it, Approval) {
            who = raw_str(r, "approver", "");
            if who in people {
                people[who] +>:Approves:+> it;
            }
        }
        for w in raw_list(r, "waits_for") {
            if not isinstance(w, dict) {
                continue;
            }
            on = raw_str(w, "item", "");
            if on not in items or items[on] in prereqs(it) {
                continue;
            }
            it +>:Waits(
                gap=min(max(raw_int(w, "gap", 0), 0), MOST_DAYS), reason=raw_str(w, "reason", "")
            ):+> items[on];
        }
    }
    return plan;
}

impl plan_to_raw(plan: Plan) -> dict[str, any] {
    teams: list[any] = [];
    for t in teams_of(plan) {
        teams.append({"name": t.name, "members": [p.name for p in [t ->:Member:->]]});
    }
    items: list[any] = [];
    for i in items_of(plan) {
        r: dict[str, any] = {"name": i.name, "kind": kind_of(i)};
        if isinstance(i, Task) {
            r["estimate"] = i.estimate;
            lead = lead_of(i);
            if lead is not None {
                r["lead"] = lead.name;
            }
            helpers = helpers_of(i);
            if helpers {
                r["helpers"] = [h.name for h in helpers];
            }
        }
        if isinstance(i, Approval) {
            approver = lead_of(i);
            if approver is not None {
                r["approver"] = approver.name;
            }
        }
        if not isinstance(i, Milestone) {
            r["done"] = i.done;
        }
        waits: list[any] = [];
        for e in [edge i ->:Waits:->] {
            target: Item = [e -->][0];
            w: dict[str, any] = {"item": target.name};
            if e.gap {
                w["gap"] = e.gap;
            }
            if e.reason {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
        if waits {
            r["waits_for"] = waits;
        }
        items.append(r);
    }
    return {
        "project": plan.project,
        "start": plan.start,
        "holidays": plan.holidays,
        "people": [p.name for p in people_of(plan)],
        "teams": teams,
        "items": items,
    };
}

impl save_plan(plan: Plan, path: str) {
    try {
        with open(path, "w") as f {
            f.write(json.dumps(plan_to_raw(plan), indent=2) + "\n");
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl assign(plan: Plan, item_name: str, who: str, role: str) -> Item {
    i = find_item(plan, item_name);
    p = find_person(plan, who);
    if isinstance(i, Milestone) {
        raise PlanError(f"{item_name} is a milestone: nobody is assigned to a milestone");
    }
    if isinstance(i, Approval) {
        raise PlanError(
            f"{item_name} is an approval: its one approver is set with 'add approval --approver', "
            f"and nobody else is on it",
        );
    }
    if not isinstance(i, Task) {
        raise PlanError(f"{item_name} is not a task");
    }
    if p in [i <-:Leads:<-] or p in [i <-:Helps:<-] {
        raise PlanError(f"{who} is on {item_name} already");
    }
    if role == "lead" {
        current = lead_of(i);
        if current is not None {
            raise PlanError(
                f"{item_name} is led by {current.name} already: a task has one lead at most"
            );
        }
        p +>:Leads:+> i;
    } else {
        p +>:Helps:+> i;
    }
    return i;
}

impl unassign(plan: Plan, item_name: str, who: str) {
    i = find_item(plan, item_name);
    p = find_person(plan, who);
    if not isinstance(i, Task) or (p not in [i <-:Leads:<-] and p not in [i <-:Helps:<-]) {
        raise PlanError(f"{who} is not on {item_name}");
    }
    p del ->:Leads:-> i;
    p del ->:Helps:-> i;
}

impl add_wait(plan: Plan, waiter: str, on: str, gap: int, reason: str) -> Item {
    a = find_item(plan, waiter);
    b = find_item(plan, on);
    if gap < 0 or gap > MOST_DAYS {
        raise PlanError(f"a gap is a whole number of working days, 0 to {MOST_DAYS}");
    }
    if b in prereqs(a) {
        raise PlanError(f"{waiter} waits for {on} already");
    }
    a +>:Waits(gap=gap, reason=reason):+> b;
    return a;
}
