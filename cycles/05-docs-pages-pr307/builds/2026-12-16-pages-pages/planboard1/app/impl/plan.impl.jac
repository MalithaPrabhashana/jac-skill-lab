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
    days = self.estimate;
    if days is None {
        return 0;
    }
    return days;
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

impl new_plan(name: str, start: str) -> Project {
    return root ++> Project(name=name, start=start);
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl load_plan(path: str) -> list[str] {
    if not os.path.exists(path) {
        raise PlanError(
            f"no plan at {path}: start one with `planboard init NAME --start YYYY-MM-DD`"
        );
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except Exception as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return read_plan(data);
}

impl json_text(v: any) -> str | None {
    if isinstance(v, str) and str(v).strip() {
        return str(v).strip();
    }
    return None;
}

impl json_count(v: any) -> int | None {
    if isinstance(v, bool) or not isinstance(v, int) {
        return None;
    }
    n = int(v);
    if n < 0 {
        return None;
    }
    return n;
}

impl json_names(v: any) -> list[str] | None {
    if not isinstance(v, list) {
        return None;
    }
    names: list[str] = [];
    for x in v {
        name = json_text(x);
        if name is None {
            return None;
        }
        names.append(name);
    }
    return names;
}

impl read_plan(data: any) -> list[str] {
    if not isinstance(data, dict) {
        raise PlanError("a plan file holds one JSON object");
    }
    clear_plan();
    problems: list[str] = [];
    name = json_text(data.get("project"));
    if name is None {
        problems.append("the plan has no project name");
        name = "";
    }
    start = json_text(data.get("start"));
    if start is None {
        problems.append("the plan has no start date");
        start = "";
    } else {
        try {
            parse_day(start);
        } except PlanError as e {
            problems.append(f"the start date {e}");
        }
    }
    proj = new_plan(name, start);
    holidays = json_names(data.get("holidays", []));
    if holidays is None {
        problems.append("holidays must be a list of dates");
    } else {
        for h in holidays {
            try {
                parse_day(h);
                if h not in proj.holidays {
                    proj.holidays.append(h);
                }
            } except PlanError as e {
                problems.append(f"the holiday {e}");
            }
        }
    }
    people = json_names(data.get("people", []));
    if people is None {
        problems.append("people must be a list of names");
    } else {
        for p in people {
            if find_person(p) is not None {
                problems.append(f"person '{p}' is listed twice");
            } else {
                root ++> Person(name=p);
            }
        }
    }
    teams: any = data.get("teams", []);
    if not isinstance(teams, list) {
        problems.append("teams must be a list");
        teams = [];
    }
    for rec in teams {
        tname = json_text(rec.get("name")) if isinstance(rec, dict) else None;
        if tname is None {
            problems.append("a team has no name");
            continue;
        }
        if find_team(tname) is not None {
            problems.append(f"team '{tname}' is listed twice");
            continue;
        }
        t = root ++> Team(name=tname);
        members = json_names(rec.get("members", []));
        if members is None {
            problems.append(f"team '{tname}': members must be a list of names");
            continue;
        }
        for m in members {
            who = find_person(m);
            if who is None {
                problems.append(f"team '{tname}': member '{m}' is not a person in the plan");
            } elif who not in members_of(t) {
                t +>:Member:+> who;
            }
        }
    }
    items: any = data.get("items", []);
    if not isinstance(items, list) {
        problems.append("items must be a list");
        items = [];
    }
    for rec in items {
        iname = json_text(rec.get("name")) if isinstance(rec, dict) else None;
        if iname is None {
            problems.append("an item has no name");
            continue;
        }
        if find_item(iname) is not None {
            problems.append(f"item '{iname}' is listed twice");
            continue;
        }
        kind = json_text(rec.get("kind"));
        if kind is None or kind not in KINDS {
            problems.append(f"item '{iname}' has no kind it can be: task, approval or milestone");
            continue;
        }
        estimate: int | None = None;
        raw_estimate: any = rec.get("estimate");
        if raw_estimate is not None {
            estimate = json_count(raw_estimate);
            if estimate is None {
                problems.append(
                    f"item '{iname}': the estimate must be a whole number of days, 0 or more"
                );
            }
        }
        it = make_item(kind, iname, estimate);
        done: any = rec.get("done", False);
        if isinstance(it, Milestone) and done == True {
            problems.append(
                f"milestone '{iname}' is marked done; a milestone is done when everything it waits "
                f"for is done",
            );
        } elif isinstance(done, bool) {
            it.done = bool(done);
        } else {
            problems.append(f"item '{iname}': done must be true or false");
        }
        lead = rec.get("lead");
        helpers = json_names(rec.get("helpers", []));
        approver = rec.get("approver");
        if helpers is None {
            problems.append(f"item '{iname}': helpers must be a list of names");
            helpers = [];
        }
        named: list[tuple[str, any]] = [(LEAD, lead), (APPROVER, approver)];
        for h in helpers {
            named.append((HELPER, h));
        }
        for (role, raw) in named {
            if raw is None {
                continue;
            }
            who_name = json_text(raw);
            if who_name is None {
                problems.append(f"item '{iname}': the {role} must be a name");
                continue;
            }
            who = find_person(who_name);
            if who is None {
                problems.append(f"item '{iname}': {role} '{who_name}' is not a person in the plan");
                continue;
            }
            who +>:Works(role=role):+> it;
        }
    }
    waits: any = data.get("waits", []);
    if not isinstance(waits, list) {
        problems.append("waits must be a list");
        waits = [];
    }
    for rec in waits {
        if not isinstance(rec, dict) {
            problems.append("a wait must be an object with item and on");
            continue;
        }
        waiter = json_text(rec.get("item"));
        on = json_text(rec.get("on"));
        if waiter is None or on is None {
            problems.append("a wait has no item or nothing it waits on");
            continue;
        }
        a = find_item(waiter);
        b = find_item(on);
        if a is None {
            problems.append(f"a wait names item '{waiter}', which is not in the plan");
        }
        if b is None {
            problems.append(f"item '{waiter}' waits on '{on}', which is not in the plan");
        }
        if a is None or b is None {
            continue;
        }
        gap = 0;
        raw_gap: any = rec.get("gap", 0);
        counted = json_count(raw_gap);
        if counted is None {
            problems.append(
                f"the wait of '{waiter}' on '{on}': the gap must be a whole number of days, 0 or "
                f"more",
            );
        } else {
            gap = counted;
        }
        reason = json_text(rec.get("reason", "")) or "";
        if b in [a ->:Waits:->] {
            problems.append(f"item '{waiter}' waits on '{on}' twice");
            continue;
        }
        a +>:Waits(gap=gap, reason=reason):+> b;
    }
    return problems;
}

impl plan_data -> dict[str, any] {
    proj = project();
    data: dict[str, any] = {};
    data["project"] = proj.name;
    data["start"] = proj.start;
    data["holidays"] = sorted(proj.holidays);
    data["people"] = [p.name for p in all_people()];
    teams: list[dict[str, any]] = [];
    for t in all_teams() {
        rec: dict[str, any] = {};
        rec["name"] = t.name;
        rec["members"] = [p.name for p in members_of(t)];
        teams.append(rec);
    }
    data["teams"] = teams;
    items: list[dict[str, any]] = [];
    waits: list[dict[str, any]] = [];
    for it in all_items() {
        rec: dict[str, any] = {};
        rec["name"] = it.name;
        rec["kind"] = it.kind();
        if it.estimate is not None {
            rec["estimate"] = it.estimate;
        }
        if not isinstance(it, Milestone) {
            rec["done"] = it.done;
        }
        lead = people_in(LEAD, it);
        if lead {
            rec["lead"] = lead[0].name;
        }
        helpers = people_in(HELPER, it);
        if helpers {
            rec["helpers"] = [p.name for p in helpers];
        }
        approver = people_in(APPROVER, it);
        if approver {
            rec["approver"] = approver[0].name;
        }
        items.append(rec);
        for w in waits_on(it) {
            wrec: dict[str, any] = {};
            wrec["item"] = it.name;
            wrec["on"] = target_of(w).name;
            if w.gap {
                wrec["gap"] = w.gap;
            }
            if w.reason {
                wrec["reason"] = w.reason;
            }
            waits.append(wrec);
        }
    }
    data["items"] = items;
    data["waits"] = waits;
    return data;
}

impl save_plan(path: str) {
    text = json.dumps(plan_data(), indent=2) + "\n";
    fresh = path + ".tmp";
    try {
        with open(fresh, "w") as f {
            f.write(text);
        }
        os.replace(fresh, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl check_name(text: str, what: str) -> str {
    name = text.strip();
    if not name {
        raise PlanError(f"a {what} needs a name");
    }
    return name;
}

impl make_item(kind: str, name: str, estimate: int | None) -> Item {
    if kind == "task" {
        return root ++> Task(name=name, estimate=estimate);
    }
    if kind == "approval" {
        return root ++> Approval(name=name, estimate=estimate);
    }
    return root ++> Milestone(name=name, estimate=estimate);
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

impl all_items -> list[Item] {
    return [root --> [?:Item]];
}

impl all_people -> list[Person] {
    return [root --> [?:Person]];
}

impl all_teams -> list[Team] {
    return [root --> [?:Team]];
}

impl people_in(role: str, it: Item) -> list[Person] {
    found: list[Person] = [];
    for w in [edge it <-:Works:<-] {
        if w.role == role {
            found.extend([w <-- [?:Person]]);
        }
    }
    return found;
}

impl lead_of(it: Item) -> Person | None {
    leads = people_in(LEAD, it);
    return leads[0] if leads else None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        approvers = people_in(APPROVER, it);
        return approvers[0] if approvers else None;
    }
    return lead_of(it);
}

impl is_done(it: Item) -> bool {
    return done_within(it, {});
}

impl done_within(it: Item, memo: dict[str, bool]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    key = jid(it);
    if key in memo {
        return memo[key];
    }
    memo[key] = False;
    for w in waits_on(it) {
        if not done_within(target_of(w), memo) {
            return False;
        }
    }
    memo[key] = True;
    return True;
}

impl roles_of(p: Person) -> list[tuple[Item, str]] {
    found: list[tuple[Item, str]] = [];
    for w in [edge p ->:Works:->] {
        for it in [w --> [?:Item]] {
            found.append((it, w.role));
        }
    }
    return found;
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl waits_on(it: Item) -> list[Waits] {
    return [edge it ->:Waits:->];
}

impl waited_by(it: Item) -> list[Waits] {
    return [edge it <-:Waits:<-];
}

impl source_of(w: Waits) -> Item {
    return [w <-- [?:Item]][0];
}

impl target_of(w: Waits) -> Item {
    return [w --> [?:Item]][0];
}

impl assign(it: Item, who: Person, role: str | None) -> str {
    if isinstance(it, Milestone) {
        raise PlanError(f"'{it.name}' is a milestone: nobody works on a milestone");
    }
    if isinstance(it, Approval) {
        if role is not None and role != APPROVER {
            raise PlanError(f"'{it.name}' is an approval: it has an approver, not a {role}");
        }
        was = owner_of(it);
        if was is who {
            return f"{who.name} approves {it.name} already";
        }
        if was is not None {
            was del ->:Works:-> it;
        }
        who +>:Works(role=APPROVER):+> it;
        if was is not None {
            return f"{who.name} approves {it.name} now, in place of {was.name}";
        }
        return f"{who.name} approves {it.name}";
    }
    wanted = role if role is not None else LEAD;
    if wanted == APPROVER {
        raise PlanError(f"'{it.name}' is a task: it has a lead and helpers, not an approver");
    }
    current = [w.role for w in [edge who ->:Works:-> it]];
    if wanted in current {
        return f"{who.name} is {wanted} on {it.name} already";
    }
    note = "";
    if wanted == LEAD {
        was = lead_of(it);
        if was is not None {
            was del ->:Works:-> it;
            note = f", in place of {was.name}";
        }
    }
    who del ->:Works:-> it;
    who +>:Works(role=wanted):+> it;
    return f"{who.name} is {wanted} on {it.name}{note}";
}

impl unassign(it: Item, who: Person) -> str {
    if not [edge who ->:Works:-> it] {
        raise PlanError(f"{who.name} is not on {it.name}");
    }
    if isinstance(it, Approval) {
        raise PlanError(
            f"an approval has exactly one approver: name another with `planboard assign {it.name} "
            f"PERSON`",
        );
    }
    who del ->:Works:-> it;
    return f"{who.name} is off {it.name}";
}

impl add_wait(waiter: Item, on: Item, gap: int, reason: str) -> str {
    if waiter is on {
        raise PlanError(
            f"{waiter.name} cannot wait for itself: that is a loop: {waiter.name} -> {waiter.name}"
        );
    }
    found = [edge waiter ->:Waits:-> on];
    if found {
        found[0].gap = gap;
        found[0].reason = reason;
        return f"{waiter.name} waits for {on.name}, now with a gap of {days_text(gap)}";
    }
    waiter +>:Waits(gap=gap, reason=reason):+> on;
    return f"{waiter.name} waits for {on.name}" + (f", then {days_text(gap)}" if gap else "");
}

impl days_text(n: int) -> str {
    return f"{n} working day" if n == 1 else f"{n} working days";
}

impl clear_plan {
    for n in [root -->] {
        del n;
    }
}
