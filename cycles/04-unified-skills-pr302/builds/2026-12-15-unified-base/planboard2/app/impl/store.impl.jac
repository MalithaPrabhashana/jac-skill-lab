impl is_date(text: str) -> bool {
    try {
        date.fromisoformat(text);
    } except ValueError {
        return False;
    }
    return len(text) == 10;
}

impl read_plan(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; `planboard init` starts one");
    }
    try {
        with open(path, encoding="utf-8") as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    try {
        data: any = json.loads(text);
    } except json.JSONDecodeError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return plan_from_json(data);
}

impl text_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> str {
    value: any = rec.get(key);
    if isinstance(value, str) and value.strip() {
        return value;
    }
    problems.append(f"{where} has no '{key}', or it is not a name");
    return "";
}

impl name_list(value: any, where: str, problems: list[str]) -> list[str] {
    names: list[str] = [];
    if value is None {
        return names;
    }
    if not isinstance(value, list) {
        problems.append(f"{where} is not a list of names");
        return names;
    }
    for v in value {
        if isinstance(v, str) and v.strip() {
            names.append(v);
        } else {
            problems.append(f"{where} holds {json.dumps(v)}, which is not a name");
        }
    }
    return names;
}

impl records(data: dict[str, any], key: str, problems: list[str]) -> list[dict[str, any]] {
    found: list[dict[str, any]] = [];
    value: any = data.get(key);
    if value is None {
        return found;
    }
    if not isinstance(value, list) {
        problems.append(f"'{key}' is not a list");
        return found;
    }
    for (i, v) in enumerate(value) {
        if isinstance(v, dict) {
            found.append(v);
        } else {
            problems.append(f"{key}[{i}] is not an object");
        }
    }
    return found;
}

impl whole_days(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    n: int = value;
    return n;
}

impl plan_from_json(data: any) -> Loaded {
    problems: list[str] = [];
    if not isinstance(data, dict) {
        problems.append("the plan is not a JSON object");
        return Loaded(plan=new_plan("", ""), problems=problems);
    }
    doc: dict[str, any] = data;
    project = text_field(doc, "project", "the plan", problems);
    start = "";
    raw_start: any = doc.get("start");
    if isinstance(raw_start, str) and is_date(raw_start) {
        start = raw_start;
    } else {
        problems.append("the plan's 'start' is missing or not a date (YYYY-MM-DD)");
    }
    plan = new_plan(project, start);
    load_holidays(plan, doc, problems);
    load_people(plan, doc, problems);
    load_teams(plan, doc, problems);
    load_items(plan, doc, problems);
    load_waits(plan, doc, problems);
    return Loaded(plan=plan, problems=problems);
}

impl load_holidays(plan: Plan, doc: dict[str, any], problems: list[str]) {
    for rec in records(doc, "holidays", problems) {
        day: any = rec.get("date");
        label: any = rec.get("name", "");
        if not (isinstance(day, str) and is_date(day)) {
            problems.append(f"holiday {json.dumps(day)} is not a date (YYYY-MM-DD)");
            continue;
        }
        if day in plan.holidays {
            problems.append(f"holiday {day} is listed twice");
            continue;
        }
        plan.holidays[day] = label if isinstance(label, str) else "";
    }
}

impl load_people(plan: Plan, doc: dict[str, any], problems: list[str]) {
    for called in name_list(doc.get("people"), "'people'", problems) {
        if plan.has_person(called) {
            problems.append(f"person '{called}' is listed twice");
            continue;
        }
        plan.add_person(called);
    }
}

impl load_teams(plan: Plan, doc: dict[str, any], problems: list[str]) {
    for rec in records(doc, "teams", problems) {
        called = text_field(rec, "name", "a team", problems);
        if not called {
            continue;
        }
        if plan.has_team(called) {
            problems.append(f"team '{called}' is listed twice");
            continue;
        }
        team = plan.add_team(called);
        for who in name_list(rec.get("members"), f"team '{called}' members", problems) {
            if not plan.has_person(who) {
                problems.append(
                    f"team '{called}' has member '{who}', who is not a person in the plan"
                );
            } elif plan.person(who) in team.members() {
                problems.append(f"team '{called}' lists member '{who}' twice");
            } else {
                team.admit(plan.person(who));
            }
        }
    }
}

impl load_items(plan: Plan, doc: dict[str, any], problems: list[str]) {
    for rec in records(doc, "items", problems) {
        called = text_field(rec, "name", "an item", problems);
        if not called {
            continue;
        }
        if plan.has_item(called) {
            problems.append(f"item '{called}' is listed twice");
            continue;
        }
        kind: any = rec.get("kind");
        done: any = rec.get("done", False);
        if not isinstance(done, bool) {
            problems.append(f"item '{called}' has a 'done' that is not true or false");
            done = False;
        }
        is_done: bool = done;
        if kind == "task" {
            load_task(plan, rec, called, is_done, problems);
        } elif kind == "approval" {
            load_approval(plan, rec, called, is_done, problems);
        } elif kind == "milestone" {
            load_milestone(plan, rec, called, problems);
        } else {
            problems.append(
                f"item '{called}' has kind {json.dumps(kind)}; it must be task, approval or "
                f"milestone",
            );
        }
    }
}

impl load_task(plan: Plan, rec: dict[str, any], called: str, done: bool, problems: list[str]) {
    days = whole_days(rec.get("estimate"));
    if days is None or days < 1 {
        problems.append(f"task '{called}' needs an estimate of at least 1 working day");
        days = 1;
    }
    if "approver" in rec {
        problems.append(f"task '{called}' has an approver; only approvals have one");
    }
    task = plan.add_task(called, days, done);
    lead: any = rec.get("lead");
    if lead is not None {
        if not (isinstance(lead, str) and plan.has_person(lead)) {
            problems.append(
                f"task '{called}' has lead {json.dumps(lead)}, who is not a person in the plan"
            );
        } else {
            task.set_lead(plan.person(lead));
        }
    }
    for who in name_list(rec.get("helpers"), f"task '{called}' helpers", problems) {
        if not plan.has_person(who) {
            problems.append(f"task '{called}' has helper '{who}', who is not a person in the plan");
        } elif lead == who {
            problems.append(f"task '{called}' has '{who}' as both lead and helper");
        } elif plan.person(who) in task.helpers() {
            problems.append(f"task '{called}' lists helper '{who}' twice");
        } else {
            task.add_helper(plan.person(who));
        }
    }
}

impl load_approval(plan: Plan, rec: dict[str, any], called: str, done: bool, problems: list[str]) {
    if "estimate" in rec {
        problems.append(
            f"approval '{called}' has an estimate; an approval always takes 1 working day"
        );
    }
    if rec.get("lead") is not None or rec.get("helpers") {
        problems.append(
            f"approval '{called}' has a lead or helpers; an approval has only its approver"
        );
    }
    approval = plan.add_approval(called, done);
    approver: any = rec.get("approver");
    if approver is None {
        problems.append(f"approval '{called}' has no approver");
    } elif not (isinstance(approver, str) and plan.has_person(approver)) {
        problems.append(
            f"approval '{called}' has approver {json.dumps(approver)}, who is not a person in the "
            f"plan",
        );
    } else {
        approval.set_approver(plan.person(approver));
    }
}

impl load_milestone(plan: Plan, rec: dict[str, any], called: str, problems: list[str]) {
    for key in ["lead", "helpers", "approver"] {
        value: any = rec.get(key);
        if value is not None and value != [] {
            problems.append(
                f"milestone '{called}' has people ('{key}'); a milestone has nobody on it"
            );
        }
    }
    if "estimate" in rec {
        problems.append(f"milestone '{called}' has an estimate; a milestone takes no time");
    }
    if rec.get("done", False) is not False {
        problems.append(
            f"milestone '{called}' is marked done; a milestone is done when everything it waits "
            f"for is",
        );
    }
    plan.add_milestone(called);
}

impl load_waits(plan: Plan, doc: dict[str, any], problems: list[str]) {
    named: dict[str, Item] = {i.name: i for i in plan.items()};
    linked: set[tuple[str, str]] = set();
    for rec in records(doc, "waits", problems) {
        waiter: any = rec.get("item");
        blocker: any = rec.get("on");
        if not (isinstance(waiter, str) and waiter in named) {
            problems.append(f"a wait names item {json.dumps(waiter)}, which is not in the plan");
            continue;
        }
        if not (isinstance(blocker, str) and blocker in named) {
            problems.append(
                f"'{waiter}' waits for {json.dumps(blocker)}, which is not in the plan"
            );
            continue;
        }
        gap = whole_days(rec.get("gap", 0));
        if gap is None or gap < 0 {
            problems.append(
                f"the wait of '{waiter}' for '{blocker}' has a gap that is not a whole number of "
                f"days",
            );
            gap = 0;
        }
        reason: any = rec.get("reason", "");
        if not isinstance(reason, str) {
            problems.append(
                f"the wait of '{waiter}' for '{blocker}' has a reason that is not text"
            );
            reason = "";
        }
        if (waiter, blocker) in linked {
            problems.append(f"'{waiter}' waits for '{blocker}' twice");
            continue;
        }
        linked.add((waiter, blocker));
        named[waiter].wait_for(named[blocker], gap, reason);
    }
}

impl plan_to_json(plan: Plan) -> dict[str, any] {
    items: list[dict[str, any]] = [];
    waits: list[dict[str, any]] = [];
    for item in plan.items() {
        rec: dict[str, any] = {"name": item.name, "kind": item.kind()};
        if isinstance(item, Task) {
            rec["estimate"] = item.estimate;
            lead = item.lead();
            if lead is not None {
                rec["lead"] = lead.name;
            }
            rec["helpers"] = [p.name for p in item.helpers()];
        } elif isinstance(item, Approval) {
            approver = item.lead();
            if approver is not None {
                rec["approver"] = approver.name;
            }
        }
        if not isinstance(item, Milestone) {
            rec["done"] = item.done;
        }
        items.append(rec);
        for before in item.waits_on() {
            e = item.wait_on(before);
            if e is not None {
                waits.append({
                    "item": item.name,
                    "on": before.name,
                    "gap": e.gap,
                    "reason": e.reason,
                });
            }
        }
    }
    return {
        "project": plan.project,
        "start": plan.start,
        "holidays": [{"date": d, "name": n} for (d, n) in sorted(plan.holidays.items())],
        "people": [p.name for p in plan.people()],
        "teams": [{"name": t.name, "members": [p.name for p in t.members()]} for t in plan.teams()],
        "items": items,
        "waits": waits,
    };
}

impl write_plan(plan: Plan, path: str) {
    text = json.dumps(plan_to_json(plan), indent=2) + "\n";
    spare = path + ".tmp";
    with open(spare, "w", encoding="utf-8") as f {
        f.write(text);
    }
    os.replace(spare, path);
}
