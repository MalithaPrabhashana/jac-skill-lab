impl new_plan(project: str, start: str) -> Plan {
    if project.strip() == "" {
        raise PlanError("a project's name cannot be empty");
    }
    if parse_day(start) is None {
        raise PlanError(f"'{start}' is not a date: write it as YYYY-MM-DD");
    }
    return root ++> Plan(project=project, start=start, holidays=[]);
}

impl parse_day(text: str) -> date | None {
    if len(text) != 10 {
        return None;
    }
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl read_doc(path: str) -> dict[str, any] {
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
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: its top level is not a JSON object");
    }
    doc: dict[str, any] = raw;
    return doc;
}

impl text_of(value: any) -> str {
    if isinstance(value, str) {
        return value;
    }
    return "";
}

impl list_of(value: any) -> list[any] {
    if isinstance(value, list) {
        return value;
    }
    return [];
}

impl count_of(value: any) -> int | None {
    if isinstance(value, bool) {
        return None;
    }
    if isinstance(value, int) {
        return value;
    }
    return None;
}

impl build(doc: dict[str, any]) -> Plan {
    plan = root ++> Plan(
        project=text_of(doc.get("project")), start=text_of(doc.get("start")), holidays=[]
    );
    for h in list_of(doc.get("holidays")) {
        day = text_of(h);
        if parse_day(day) is not None and day not in plan.holidays {
            plan.holidays.append(day);
        }
    }
    plan.holidays.sort();
    people: dict[str, Person] = {};
    for raw in list_of(doc.get("people")) {
        if isinstance(raw, dict) {
            called = text_of(raw.get("name"));
            if called != "" and called not in people {
                people[called] = plan ++> Person(name=called);
            }
        }
    }
    teams: set[str] = set();
    for raw in list_of(doc.get("teams")) {
        if isinstance(raw, dict) {
            called = text_of(raw.get("name"));
            if called == "" or called in teams {
                continue;
            }
            teams.add(called);
            t = plan ++> Team(name=called);
            joined: set[str] = set();
            for m in list_of(raw.get("members")) {
                who = text_of(m);
                if who in people and who not in joined {
                    joined.add(who);
                    t +>:Member:+> people[who];
                }
            }
        }
    }
    items: dict[str, Item] = {};
    for raw in list_of(doc.get("items")) {
        if not isinstance(raw, dict) {
            continue;
        }
        called = text_of(raw.get("name"));
        if called == "" or called in items {
            continue;
        }
        kind = text_of(raw.get("kind"));
        done = raw.get("done") is True;
        if kind == "task" {
            est = count_of(raw.get("estimate"));
            task = plan ++> Task(
                name=called, done=done, estimate=est if est is not None and est > 0 else 1
            );
            items[called] = task;
            lead = text_of(raw.get("lead"));
            if lead in people {
                people[lead] +>:Leads:+> task;
            }
            helped: set[str] = {lead};
            for h in list_of(raw.get("helpers")) {
                who = text_of(h);
                if who in people and who not in helped {
                    helped.add(who);
                    people[who] +>:Helps:+> task;
                }
            }
        } elif kind == "approval" {
            a = plan ++> Approval(name=called, done=done);
            items[called] = a;
            who = text_of(raw.get("approver"));
            if who in people {
                people[who] +>:Approves:+> a;
            }
        } elif kind == "milestone" {
            items[called] = plan ++> Milestone(name=called);
        }
    }
    linked: set[str] = set();
    for raw in list_of(doc.get("waits")) {
        if not isinstance(raw, dict) {
            continue;
        }
        waiter = text_of(raw.get("item"));
        on = text_of(raw.get("on"));
        pair = waiter + "\n" + on;
        if waiter not in items or on not in items or pair in linked {
            continue;
        }
        linked.add(pair);
        gap = count_of(raw.get("gap"));
        link_wait(
            items[waiter],
            items[on],
            gap if gap is not None and gap > 0 else 0,
            text_of(raw.get("reason")),
        );
    }
    return plan;
}

impl to_doc(plan: Plan) -> dict[str, any] {
    people: list[any] = [];
    for p in plan.people() {
        people.append({"name": p.name});
    }
    teams: list[any] = [];
    for t in plan.teams() {
        teams.append({"name": t.name, "members": [m.name for m in members_of(t)]});
    }
    items: list[any] = [];
    waits: list[any] = [];
    for it in plan.items() {
        row: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            row["estimate"] = it.estimate;
            lead = it.lead();
            if lead is not None {
                row["lead"] = lead.name;
            }
            row["helpers"] = [h.name for h in it.helpers()];
        }
        if isinstance(it, Approval) {
            ap = it.approver();
            if ap is not None {
                row["approver"] = ap.name;
            }
        }
        if not isinstance(it, Milestone) {
            row["done"] = it.done;
        }
        items.append(row);
        for w in waits_of(it) {
            wrow: dict[str, any] = {"item": it.name, "on": w.on.name, "gap": w.gap};
            if w.reason != "" {
                wrow["reason"] = w.reason;
            }
            waits.append(wrow);
        }
    }
    return {
        "planboard": 1,
        "project": plan.project,
        "start": plan.start,
        "holidays": list(plan.holidays),
        "people": people,
        "teams": teams,
        "items": items,
        "waits": waits,
    };
}

impl load(path: str) -> Plan {
    return build(read_doc(path));
}

impl save(plan: Plan, path: str) {
    text = json.dumps(to_doc(plan), indent=2) + "\n";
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
