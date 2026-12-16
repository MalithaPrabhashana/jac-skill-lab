impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl is_day(text: any) -> bool {
    if not isinstance(text, str) {
        return False;
    }
    try {
        date.fromisoformat(text);
        return True;
    } except ValueError {
        return False;
    }
}

impl whole(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    n: int = value;
    return n;
}

impl new_plan(project: str, start: str) -> Plan {
    return root ++> Plan(project=project, start=start, holidays=[]);
}

impl read_plan(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init`");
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
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return plan_from(data);
}

impl plan_from(data: any) -> Loaded {
    if not isinstance(data, dict) {
        raise PlanError("the plan file does not hold a JSON object");
    }
    top: dict[str, any] = data;
    problems: list[str] = [];
    project = "";
    if isinstance(top.get("project"), str) and top["project"] {
        project = top["project"];
    } else {
        problems.append("the plan has no project name");
    }
    start = "";
    if is_day(top.get("start")) {
        start = top["start"];
    } else {
        problems.append(
            f"the plan's start date {json.dumps(top.get('start'))} is not a date (YYYY-MM-DD)"
        );
    }
    plan = new_plan(project, start);
    held: any = top.get("holidays", []);
    if isinstance(held, list) {
        for h in held as list[any] {
            if is_day(h) {
                day: str = h;
                if day not in plan.holidays {
                    plan.holidays.append(day);
                }
            } else {
                problems.append(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
            }
        }
    } else {
        problems.append("'holidays' is not a list");
    }
    read_people(plan, top, problems);
    read_teams(plan, top, problems);
    read_items(plan, top, problems);
    return Loaded(plan=plan, problems=problems);
}

impl read_people(plan: Plan, data: dict[str, any], problems: list[str]) {
    held: any = data.get("people", []);
    if not isinstance(held, list) {
        problems.append("'people' is not a list");
        return;
    }
    for p in held as list[any] {
        if not isinstance(p, str) or not p {
            problems.append(f"person {json.dumps(p)} is not a name");
            continue;
        }
        called: str = p;
        if find_person(plan, called) is not None {
            problems.append(f"person '{called}' is listed twice");
            continue;
        }
        plan ++> Person(name=called);
    }
}

impl read_teams(plan: Plan, data: dict[str, any], problems: list[str]) {
    held: any = data.get("teams", []);
    if not isinstance(held, list) {
        problems.append("'teams' is not a list");
        return;
    }
    for t in held as list[any] {
        if not isinstance(t, dict) or not isinstance(t.get("name"), str) or not t["name"] {
            problems.append(f"team {json.dumps(t)} has no name");
            continue;
        }
        spec: dict[str, any] = t;
        called: str = spec["name"];
        if find_team(plan, called) is not None {
            problems.append(f"team '{called}' is listed twice");
            continue;
        }
        team = plan ++> Team(name=called);
        members: any = spec.get("members", []);
        if not isinstance(members, list) {
            problems.append(f"team '{called}': 'members' is not a list");
            continue;
        }
        for m in members as list[any] {
            if not isinstance(m, str) {
                problems.append(f"team '{called}' lists {json.dumps(m)}, which is not a name");
                continue;
            }
            who = find_person(plan, m);
            if who is None {
                problems.append(f"team '{called}' lists '{m}', who is not in the plan");
            } elif who in members_of(team) {
                problems.append(f"team '{called}' lists '{m}' twice");
            } else {
                team +>:Member:+> who;
            }
        }
    }
}

impl read_items(plan: Plan, data: dict[str, any], problems: list[str]) {
    held: any = data.get("items", []);
    if not isinstance(held, list) {
        problems.append("'items' is not a list");
        return;
    }
    made: list[tuple[Item, dict[str, any]]] = [];
    for raw in held as list[any] {
        if not isinstance(raw, dict) {
            problems.append(f"item {json.dumps(raw)} is not an object");
            continue;
        }
        spec: dict[str, any] = raw;
        i = read_item(plan, spec, problems);
        if i is not None {
            made.append((i, spec));
        }
    }
    for (i, spec) in made {
        read_people_on(plan, i, spec, problems);
    }
    for (i, spec) in made {
        read_waits(plan, i, spec, problems);
    }
}

impl read_item(plan: Plan, spec: dict[str, any], problems: list[str]) -> Item | None {
    if not isinstance(spec.get("name"), str) or not spec["name"] {
        problems.append(f"item {json.dumps(spec)} has no name");
        return None;
    }
    called: str = spec["name"];
    if find_item(plan, called) is not None {
        problems.append(f"item '{called}' is listed twice");
        return None;
    }
    kind: any = spec.get("kind");
    done = spec.get("done", False) is True;
    estimate: any = spec.get("estimate");
    made: Item | None = None;
    if kind == "task" {
        days = whole(estimate);
        if days is None or days < 1 {
            problems.append(
                f"task '{called}' needs an estimate of at least 1 working day, not "
                f"{json.dumps(estimate)}",
            );
            days = 1;
        }
        made = Task(name=called, done=done, estimate=days);
    } elif kind == "approval" {
        if estimate is not None {
            problems.append(
                f"approval '{called}' has an estimate; an approval always takes 1 working day"
            );
        }
        made = Approval(name=called, done=done);
    } elif kind == "milestone" {
        if estimate is not None {
            problems.append(f"milestone '{called}' has an estimate; a milestone takes no time");
        }
        if done {
            problems.append(
                f"milestone '{called}' is marked done by hand; a milestone is done when what it "
                f"waits for is done",
            );
        }
        made = Milestone(name=called);
    } else {
        problems.append(
            f"item '{called}' has kind {json.dumps(kind)}; it must be task, approval or milestone"
        );
        return None;
    }
    plan ++> made;
    return made;
}

impl read_people_on(plan: Plan, i: Item, spec: dict[str, any], problems: list[str]) {
    lead: any = spec.get("lead");
    helpers: any = spec.get("helpers", []);
    approver: any = spec.get("approver");
    if not isinstance(helpers, list) {
        problems.append(f"item '{i.name}': 'helpers' is not a list");
        helpers = [];
    }
    named: list[tuple[str, any]] = [];
    if lead is not None {
        named.append((LEAD, lead));
    }
    for h in helpers as list[any] {
        named.append((HELPER, h));
    }
    if approver is not None {
        named.append((APPROVER, approver));
    }
    if isinstance(i, Milestone) {
        if named {
            who = ", ".join([str(n[1]) for n in named]);
            problems.append(
                f"milestone '{i.name}' has people on it ({who}); a milestone has nobody assigned"
            );
        }
        return;
    }
    if isinstance(i, Approval) {
        if lead is not None or (helpers as list[any]) {
            problems.append(
                f"approval '{i.name}' has a lead or helpers; an approval has exactly one approver"
            );
        }
        if approver is None {
            problems.append(f"approval '{i.name}' has no approver");
        }
    } elif approver is not None {
        problems.append(f"task '{i.name}' has an approver; only approvals have one");
    }
    for (role, who) in named {
        if isinstance(i, Approval) and role != APPROVER {
            continue;
        }
        if isinstance(i, Task) and role == APPROVER {
            continue;
        }
        if not isinstance(who, str) {
            problems.append(
                f"item '{i.name}' names {json.dumps(who)} as {role}, which is not a name"
            );
            continue;
        }
        p = find_person(plan, who);
        if p is None {
            problems.append(f"item '{i.name}' names '{who}' as {role}, who is not in the plan");
        } elif [edge p ->:Works:-> i] {
            problems.append(f"item '{i.name}' names '{who}' more than once");
        } else {
            p +>:Works(role=role):+> i;
        }
    }
}

impl read_waits(plan: Plan, i: Item, spec: dict[str, any], problems: list[str]) {
    held: any = spec.get("waits_for", []);
    if not isinstance(held, list) {
        problems.append(f"item '{i.name}': 'waits_for' is not a list");
        return;
    }
    for w in held as list[any] {
        if not isinstance(w, dict) or not isinstance(w.get("item"), str) {
            problems.append(f"item '{i.name}' waits for {json.dumps(w)}, which names no item");
            continue;
        }
        link: dict[str, any] = w;
        called: str = link["item"];
        other = find_item(plan, called);
        if other is None {
            problems.append(f"item '{i.name}' waits for '{called}', which is not in the plan");
            continue;
        }
        if other in waits_on(i) {
            problems.append(f"item '{i.name}' waits for '{called}' twice");
            continue;
        }
        gap = whole(link.get("gap", 0));
        if gap is None or gap < 0 {
            problems.append(
                f"the wait of '{i.name}' for '{called}' has gap {json.dumps(link.get('gap'))}; a "
                f"gap is 0 or more working days",
            );
            gap = 0;
        }
        why: any = link.get("reason", "");
        reason = why if isinstance(why, str) else str(why);
        i +>:WaitsFor(gap=gap, reason=reason):+> other;
    }
}

impl plan_data(plan: Plan) -> dict[str, any] {
    items: list[any] = [];
    for i in items_of(plan) {
        spec: dict[str, any] = {"name": i.name, "kind": kind_of(i)};
        if isinstance(i, Task) {
            spec["estimate"] = i.estimate;
        }
        if not isinstance(i, Milestone) {
            spec["done"] = i.done;
        }
        lead = lead_of(i);
        if isinstance(i, Task) {
            if lead is not None {
                spec["lead"] = lead.name;
            }
            spec["helpers"] = [p.name for p in people_on(i, HELPER)];
        }
        if isinstance(i, Approval) {
            owner = owner_of(i);
            if owner is not None {
                spec["approver"] = owner.name;
            }
        }
        waits: list[any] = [];
        for other in waits_on(i) {
            link = wait_link(i, other);
            w: dict[str, any] = {"item": other.name, "gap": link.gap};
            if link.reason {
                w["reason"] = link.reason;
            }
            waits.append(w);
        }
        spec["waits_for"] = waits;
        items.append(spec);
    }
    teams: list[any] = [];
    for t in teams_of(plan) {
        teams.append({"name": t.name, "members": [p.name for p in members_of(t)]});
    }
    out: dict[str, any] = {
        "project": plan.project,
        "start": plan.start,
        "holidays": sorted(plan.holidays),
        "people": [p.name for p in people_of(plan)],
        "teams": teams,
        "items": items,
    };
    return out;
}

impl write_plan(plan: Plan, path: str) {
    text = json.dumps(plan_data(plan), indent=2) + "\n";
    try {
        with open(path, "w") as f {
            f.write(text);
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
