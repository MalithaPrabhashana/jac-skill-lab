impl is_good_name(text: str) -> bool {
    return re.match(NAME_PATTERN, text) is not None;
}

impl parse_day(text: str) -> date | None {
    if re.match(r"^\d{4}-\d{2}-\d{2}$", text) is None {
        return None;
    }
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl fresh_plan(project: str, start: str) -> Plan {
    for old in [root --> [?:Plan]] {
        root del --> old;
    }
    return root ++> Plan(project=project, start=start);
}

impl text_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> str | None {
    if key not in rec or rec[key] is None {
        return None;
    }
    v: any = rec[key];
    if isinstance(v, str) {
        s: str = v;
        return s;
    }
    problems.append(f"{where}: '{key}' should be text");
    return None;
}

impl records(doc: dict[str, any], key: str, problems: list[str]) -> list[dict[str, any]] {
    out: list[dict[str, any]] = [];
    if key not in doc or doc[key] is None {
        return out;
    }
    v: any = doc[key];
    if not isinstance(v, list) {
        problems.append(f"'{key}' should be a list");
        return out;
    }
    raw: list[any] = v;
    for (n, r) in enumerate(raw) {
        if isinstance(r, dict) {
            d: dict[str, any] = r;
            out.append(d);
        } else {
            problems.append(f"{key} entry {n + 1} should be an object");
        }
    }
    return out;
}

impl name_list(rec: dict[str, any], key: str, where: str, problems: list[str]) -> list[str] {
    out: list[str] = [];
    if key not in rec or rec[key] is None {
        return out;
    }
    v: any = rec[key];
    if not isinstance(v, list) {
        problems.append(f"{where}: '{key}' should be a list of names");
        return out;
    }
    raw: list[any] = v;
    for x in raw {
        if isinstance(x, str) {
            s: str = x;
            out.append(s);
        } else {
            problems.append(f"{where}: '{key}' holds something that is not a name");
        }
    }
    return out;
}

impl int_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> int | None {
    if key not in rec or rec[key] is None {
        return None;
    }
    v: any = rec[key];
    if isinstance(v, int) and not isinstance(v, bool) {
        n: int = v;
        return n;
    }
    problems.append(f"{where}: '{key}' should be a whole number");
    return None;
}

impl bool_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> bool {
    if key not in rec or rec[key] is None {
        return False;
    }
    v: any = rec[key];
    if isinstance(v, bool) {
        b: bool = v;
        return b;
    }
    problems.append(f"{where}: '{key}' should be true or false");
    return False;
}

impl build_plan(doc: dict[str, any]) -> Loaded {
    problems: list[str] = [];
    project = text_field(doc, "project", "plan", problems);
    if project is None or project == "" {
        problems.append("plan: no project name");
        project = "";
    }
    start = text_field(doc, "start", "plan", problems);
    if start is None {
        problems.append("plan: no start date");
        start = "";
    } elif parse_day(start) is None {
        problems.append(f"plan: start date '{start}' is not a date (YYYY-MM-DD)");
    }
    plan = fresh_plan(project, start);
    loaded = Loaded(plan=plan, problems=problems);
    for h in name_list(doc, "holidays", "plan", problems) {
        if parse_day(h) is None {
            problems.append(f"holiday '{h}' is not a date (YYYY-MM-DD)");
        } elif h in plan.holidays {
            problems.append(f"holiday {h} is listed twice");
        } else {
            plan.holidays.append(h);
        }
    }
    plan.holidays.sort();
    load_people(loaded, doc);
    load_teams(loaded, doc);
    load_items(loaded, doc);
    load_waits(loaded, doc);
    return loaded;
}

impl load_people(loaded: Loaded, doc: dict[str, any]) {
    problems = loaded.problems;
    for (n, rec) in enumerate(records(doc, "people", problems)) {
        called = text_field(rec, "name", f"person {n + 1}", problems);
        if called is None or not is_good_name(called) {
            problems.append(f"person {n + 1}: no good name");
        } elif person_named(loaded.plan, called) is not None {
            problems.append(f"person '{called}' is listed twice");
        } else {
            loaded.plan +>:HasPerson:+> Person(name=called);
        }
    }
}

impl load_teams(loaded: Loaded, doc: dict[str, any]) {
    problems = loaded.problems;
    for (n, rec) in enumerate(records(doc, "teams", problems)) {
        called = text_field(rec, "name", f"team {n + 1}", problems);
        if called is None or not is_good_name(called) {
            problems.append(f"team {n + 1}: no good name");
            continue;
        }
        if team_named(loaded.plan, called) is not None {
            problems.append(f"team '{called}' is listed twice");
            continue;
        }
        t = loaded.plan +>:HasTeam:+> Team(name=called);
        for who in name_list(rec, "members", f"team '{called}'", problems) {
            p = person_named(loaded.plan, who);
            if p is None {
                problems.append(f"team '{called}': member '{who}' does not exist");
            } elif p in [t ->:Member:->] {
                problems.append(f"team '{called}': member '{who}' is listed twice");
            } else {
                t +>:Member:+> p;
            }
        }
    }
}

impl load_items(loaded: Loaded, doc: dict[str, any]) {
    problems = loaded.problems;
    plan = loaded.plan;
    for (n, rec) in enumerate(records(doc, "items", problems)) {
        called = text_field(rec, "name", f"item {n + 1}", problems);
        if called is None or not is_good_name(called) {
            problems.append(f"item {n + 1}: no good name");
            continue;
        }
        where = f"item '{called}'";
        if item_named(plan, called) is not None {
            problems.append(f"{where} is listed twice");
            continue;
        }
        kind = text_field(rec, "kind", where, problems);
        title = text_field(rec, "title", where, problems) or "";
        estimate = int_field(rec, "estimate", where, problems);
        marked = bool_field(rec, "done", where, problems);
        lead = text_field(rec, "lead", where, problems);
        helpers = name_list(rec, "helpers", where, problems);
        approver = text_field(rec, "approver", where, problems);
        if kind == "task" {
            if estimate is None {
                problems.append(f"{where}: task has no estimate");
            } elif estimate < 1 {
                problems.append(f"{where}: estimate {estimate} should be at least 1 working day");
            }
            if approver is not None {
                problems.append(f"{where}: a task has no approver (lead and helpers only)");
            }
            t = plan +>:HasItem:+> Task(
                name=called,
                title=title,
                marked=marked,
                estimate=estimate if estimate is not None and estimate >= 1 else 1,
            );
            if lead is not None {
                p = person_named(plan, lead);
                if p is None {
                    problems.append(f"{where}: lead '{lead}' does not exist");
                } else {
                    p +>:Leads:+> t;
                }
            }
            for h in helpers {
                p = person_named(plan, h);
                if p is None {
                    problems.append(f"{where}: helper '{h}' does not exist");
                } elif h == lead {
                    problems.append(f"{where}: '{h}' is both lead and helper");
                } elif t in [p ->:Helps:->] {
                    problems.append(f"{where}: helper '{h}' is listed twice");
                } else {
                    p +>:Helps:+> t;
                }
            }
        } elif kind == "approval" {
            if estimate is not None {
                problems.append(
                    f"{where}: an approval has no estimate (it always takes 1 working day)"
                );
            }
            if lead is not None or helpers {
                problems.append(f"{where}: an approval has an approver, not a lead or helpers");
            }
            a = plan +>:HasItem:+> Approval(name=called, title=title, marked=marked);
            if approver is None or approver == "" {
                problems.append(f"{where}: approval has no approver");
            } else {
                p = person_named(plan, approver);
                if p is None {
                    problems.append(f"{where}: approver '{approver}' does not exist");
                } else {
                    p +>:Approves:+> a;
                }
            }
        } elif kind == "milestone" {
            if lead is not None or helpers or approver is not None {
                problems.append(f"{where}: a milestone has nobody assigned");
            }
            if estimate is not None {
                problems.append(f"{where}: a milestone takes no time and has no estimate");
            }
            if marked {
                problems.append(f"{where}: a milestone cannot be marked done by hand");
            }
            plan +>:HasItem:+> Milestone(name=called, title=title);
        } else {
            problems.append(f"{where}: kind should be task, approval or milestone");
        }
    }
}

impl load_waits(loaded: Loaded, doc: dict[str, any]) {
    problems = loaded.problems;
    plan = loaded.plan;
    for (n, rec) in enumerate(records(doc, "waits", problems)) {
        where = f"wait {n + 1}";
        waiter = text_field(rec, "item", where, problems);
        on = text_field(rec, "on", where, problems);
        gap = int_field(rec, "gap", where, problems);
        reason = text_field(rec, "reason", where, problems) or "";
        if waiter is None or on is None {
            problems.append(f"{where}: needs both 'item' and 'on'");
            continue;
        }
        where = f"wait '{waiter}' on '{on}'";
        a = item_named(plan, waiter);
        b = item_named(plan, on);
        if a is None {
            problems.append(f"{where}: item '{waiter}' does not exist");
        }
        if b is None {
            problems.append(f"{where}: item '{on}' does not exist");
        }
        if gap is not None and gap < 0 {
            problems.append(f"{where}: gap {gap} should not be negative");
            gap = 0;
        }
        if a is None or b is None {
            continue;
        }
        if b in [a ->:WaitsFor:->] {
            problems.append(f"{where} is listed twice");
            continue;
        }
        a +>:WaitsFor(gap=gap or 0, reason=reason):+> b;
    }
}

impl read_plan(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}; start one with: planboard init NAME --start DATE");
    }
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    try {
        raw: any = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan (expected a JSON object)");
    }
    doc: dict[str, any] = raw;
    return build_plan(doc);
}

impl plan_doc(plan: Plan) -> dict[str, any] {
    items: list[any] = [];
    for i in items_of(plan) {
        rec: dict[str, any] = {"name": i.name, "kind": kind_of(i)};
        if i.title {
            rec["title"] = i.title;
        }
        if isinstance(i, Task) {
            rec["estimate"] = i.estimate;
            lead = lead_of(i);
            rec["lead"] = lead.name if lead is not None else None;
            rec["helpers"] = [p.name for p in helpers_of(i)];
        }
        if isinstance(i, Approval) {
            who = approver_of(i);
            rec["approver"] = who.name if who is not None else None;
        }
        if not isinstance(i, Milestone) {
            rec["done"] = i.marked;
        }
        items.append(rec);
    }
    waits: list[any] = [];
    for i in items_of(plan) {
        for e in waits_of(i) {
            waits.append({
                "item": i.name,
                "on": wait_target(e).name,
                "gap": e.gap,
                "reason": e.reason,
            });
        }
    }
    return {
        "planboard": 1,
        "project": plan.project,
        "start": plan.start,
        "holidays": sorted(plan.holidays),
        "people": [{"name": p.name} for p in people_of(plan)],
        "teams": [
            {"name": t.name, "members": sorted([p.name for p in [t ->:Member:->]])}
            for t in teams_of(plan)
        ],
        "items": items,
        "waits": waits,
    };
}

impl write_plan(plan: Plan, path: str) {
    text = json.dumps(plan_doc(plan), indent=2) + "\n";
    tmp = path + ".tmp";
    try {
        with open(tmp, "w") as f {
            f.write(text);
        }
        os.replace(tmp, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
