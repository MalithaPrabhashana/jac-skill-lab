impl new_plan(title: str, start: str) {
    clear_plan();
    root ++> Project(title=title, start=start);
}

impl load_file(path: str) -> list[str] {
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
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return load_data(raw);
}

impl load_data(raw: any) -> list[str] {
    clear_plan();
    if not isinstance(raw, dict) {
        raise PlanError("the plan file does not hold a JSON object");
    }
    doc: dict[str, any] = raw;
    problems: list[str] = [];
    title = text_of(doc.get("project"));
    if title is None or not title.strip() {
        problems.append("the plan has no project name");
        title = "";
    }
    start = text_of(doc.get("start"));
    if start is None {
        problems.append("the plan has no start date");
        start = "";
    } else {
        try {
            parse_date(start);
        } except ValueError {
            problems.append(f"the start date '{start}' is not a date like 2027-01-04");
        }
    }
    holidays: list[str] = [];
    for h in list_of(doc, "holidays", problems) {
        day = text_of(h);
        if day is None {
            problems.append(f"a holiday is not a date: {json.dumps(h)}");
            continue;
        }
        try {
            parse_date(day);
            if day not in holidays {
                holidays.append(day);
            }
        } except ValueError {
            problems.append(f"the holiday '{day}' is not a date like 2027-01-04");
        }
    }
    root ++> Project(title=title, start=start, holidays=holidays);
    load_people(doc, problems);
    load_teams(doc, problems);
    load_items(doc, problems);
    load_waits(doc, problems);
    return problems;
}

impl list_of(doc: dict[str, any], key: str, problems: list[str]) -> list[any] {
    value: any = doc.get(key);
    if value is None {
        return [];
    }
    if not isinstance(value, list) {
        problems.append(f"'{key}' is not a list");
        return [];
    }
    found: list[any] = value;
    return found;
}

impl text_of(value: any) -> str | None {
    if isinstance(value, str) {
        found: str = value;
        return found;
    }
    return None;
}

impl count_of(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    found: int = value;
    return found;
}

impl present(rec: dict[str, any], key: str) -> bool {
    value: any = rec.get(key);
    if value is None {
        return False;
    }
    if isinstance(value, list) and len(value) == 0 {
        return False;
    }
    return True;
}

impl load_people(doc: dict[str, any], problems: list[str]) {
    for given in list_of(doc, "people", problems) {
        called = text_of(given);
        if called is None or not called.strip() {
            problems.append(f"a person has no name: {json.dumps(given)}");
            continue;
        }
        if person_named(called) is not None {
            problems.append(f"the person '{called}' is listed twice");
            continue;
        }
        root ++> Person(name=called);
    }
}

impl load_teams(doc: dict[str, any], problems: list[str]) {
    for given in list_of(doc, "teams", problems) {
        if not isinstance(given, dict) {
            problems.append(f"a team is not an object: {json.dumps(given)}");
            continue;
        }
        rec: dict[str, any] = given;
        called = text_of(rec.get("name"));
        if called is None or not called.strip() {
            problems.append(f"a team has no name: {json.dumps(given)}");
            continue;
        }
        if team_named(called) is not None {
            problems.append(f"the team '{called}' is listed twice");
            continue;
        }
        team = root ++> Team(name=called);
        for m in list_of(rec, "members", problems) {
            who = text_of(m);
            if who is None {
                problems.append(
                    f"team '{called}' has a member that is not a name: {json.dumps(m)}"
                );
                continue;
            }
            person = person_named(who);
            if person is None {
                problems.append(f"team '{called}' names member '{who}', who is not in the plan");
            } elif team not in [person ->:MemberOf:->] {
                person +>:MemberOf:+> team;
            }
        }
    }
}

impl load_items(doc: dict[str, any], problems: list[str]) {
    for given in list_of(doc, "items", problems) {
        if not isinstance(given, dict) {
            problems.append(f"an item is not an object: {json.dumps(given)}");
            continue;
        }
        rec: dict[str, any] = given;
        called = text_of(rec.get("name"));
        if called is None or not called.strip() {
            problems.append(f"an item has no name: {json.dumps(given)}");
            continue;
        }
        if item_named(called) is not None {
            problems.append(f"the item '{called}' is listed twice");
            continue;
        }
        done_value: any = rec.get("done", False);
        done = False;
        if isinstance(done_value, bool) {
            done = done_value;
        } else {
            problems.append(f"item '{called}' has 'done' that is neither true nor false");
        }
        kind = text_of(rec.get("kind"));
        if kind == "task" {
            estimate = 1;
            if not present(rec, "estimate") {
                problems.append(f"task '{called}' has no estimate");
            } else {
                est = count_of(rec.get("estimate"));
                if est is None or est < 1 {
                    problems.append(
                        f"task '{called}' has estimate {json.dumps(rec.get('estimate'))}: it must "
                        f"be a whole number of working days, 1 or more",
                    );
                } else {
                    estimate = est;
                }
            }
            if present(rec, "approver") {
                problems.append(f"task '{called}' has an approver: only an approval has one");
            }
            task = root ++> Task(name=called, done=done, estimate=estimate);
            load_people_on(task, rec, problems);
        } elif kind == "approval" {
            if present(rec, "estimate") {
                problems.append(
                    f"approval '{called}' has an estimate: an approval always takes 1 working day"
                );
            }
            for role in ["lead", "helpers"] {
                if present(rec, role) {
                    problems.append(
                        f"approval '{called}' has {role}: an approval has only its approver"
                    );
                }
            }
            approval = root ++> Approval(name=called, done=done);
            if not present(rec, "approver") {
                problems.append(f"approval '{called}' has no approver");
            } else {
                who = text_of(rec.get("approver"));
                if who is None {
                    problems.append(
                        f"approval '{called}' must have exactly one approver, not "
                        f"{json.dumps(rec.get('approver'))}",
                    );
                } else {
                    person = person_named(who);
                    if person is None {
                        problems.append(
                            f"approval '{called}' names approver '{who}', who is not in the plan"
                        );
                    } else {
                        person +>:Approves:+> approval;
                    }
                }
            }
        } elif kind == "milestone" {
            if present(rec, "estimate") {
                problems.append(f"milestone '{called}' has an estimate: a milestone takes no time");
            }
            for role in ["lead", "helpers", "approver"] {
                if present(rec, role) {
                    problems.append(
                        f"milestone '{called}' has people ({role} {json.dumps(rec.get(role))}): a "
                        f"milestone has nobody assigned",
                    );
                }
            }
            if done {
                problems.append(
                    f"milestone '{called}' is marked done: a milestone is done when everything it "
                    f"waits for is done",
                );
            }
            root ++> Milestone(name=called);
        } else {
            problems.append(
                f"item '{called}' has kind {json.dumps(rec.get('kind'))}: it must be task, "
                f"approval or milestone",
            );
        }
    }
}

impl load_people_on(item: Item, rec: dict[str, any], problems: list[str]) {
    if not isinstance(item, Task) {
        return;
    }
    if present(rec, "lead") {
        who = text_of(rec.get("lead"));
        if who is None {
            problems.append(
                f"task '{item.name}' must have one lead at most, not {json.dumps(rec.get('lead'))}"
            );
        } else {
            person = person_named(who);
            if person is None {
                problems.append(f"task '{item.name}' names lead '{who}', who is not in the plan");
            } else {
                person +>:Leads:+> item;
            }
        }
    }
    for h in list_of(rec, "helpers", problems) {
        who = text_of(h);
        if who is None {
            problems.append(f"task '{item.name}' has a helper that is not a name: {json.dumps(h)}");
            continue;
        }
        person = person_named(who);
        if person is None {
            problems.append(f"task '{item.name}' names helper '{who}', who is not in the plan");
        } elif person in [item <-:Leads:<-] {
            problems.append(f"task '{item.name}' has '{who}' as both lead and helper");
        } elif person not in [item <-:Helps:<-] {
            person +>:Helps:+> item;
        }
    }
}

impl load_waits(doc: dict[str, any], problems: list[str]) {
    for given in list_of(doc, "waits", problems) {
        if not isinstance(given, dict) {
            problems.append(f"a wait is not an object: {json.dumps(given)}");
            continue;
        }
        rec: dict[str, any] = given;
        waiting = text_of(rec.get("item"));
        on = text_of(rec.get("on"));
        if waiting is None or on is None {
            problems.append(f"a wait needs both 'item' and 'on': {json.dumps(given)}");
            continue;
        }
        a = item_named(waiting);
        b = item_named(on);
        if a is None {
            problems.append(f"a wait names item '{waiting}', which is not in the plan");
        }
        if b is None {
            problems.append(f"a wait names item '{on}', which is not in the plan");
        }
        if a is None or b is None {
            continue;
        }
        gap = 0;
        if present(rec, "gap") {
            g = count_of(rec.get("gap"));
            if g is None or g < 0 {
                problems.append(
                    f"the wait of '{waiting}' for '{on}' has gap {json.dumps(rec.get('gap'))}: it "
                    f"must be a whole number of working days, 0 or more",
                );
            } else {
                gap = g;
            }
        }
        reason = "";
        if present(rec, "reason") {
            r = text_of(rec.get("reason"));
            if r is None {
                problems.append(
                    f"the wait of '{waiting}' for '{on}' has a reason that is not text"
                );
            } else {
                reason = r;
            }
        }
        if b in [a ->:WaitsFor:->] {
            problems.append(f"'{waiting}' waits for '{on}' twice");
            continue;
        }
        a +>:WaitsFor(gap=gap, reason=reason):+> b;
    }
}

impl to_data -> dict[str, any] {
    p = project();
    data: dict[str, any] = {
        "planboard": 1,
        "project": p.title,
        "start": p.start,
        "holidays": sorted(p.holidays),
        "people": [person.name for person in [root --> [?:Person]]],
        "teams": [
            {"name": t.name, "members": [m.name for m in members_of(t)]}
            for t in [root --> [?:Team]]
        ],
    };
    items: list[any] = [];
    waits: list[any] = [];
    for item in [root --> [?:Item]] {
        items.append(item_data(item));
        for link in [edge item ->:WaitsFor:->] {
            w: dict[str, any] = {"item": item.name, "on": wait_target(link).name, "gap": link.gap};
            if link.reason {
                w["reason"] = link.reason;
            }
            waits.append(w);
        }
    }
    data["items"] = items;
    data["waits"] = waits;
    return data;
}

impl item_data(item: Item) -> dict[str, any] {
    rec: dict[str, any] = {"name": item.name, "kind": kind_of(item)};
    if isinstance(item, Task) {
        rec["estimate"] = item.estimate;
        lead = lead_of(item);
        if lead is not None {
            rec["lead"] = lead.name;
        }
        helpers = helpers_of(item);
        if helpers {
            rec["helpers"] = [h.name for h in helpers];
        }
    } elif isinstance(item, Approval) {
        approver = approver_of(item);
        if approver is not None {
            rec["approver"] = approver.name;
        }
    }
    if not isinstance(item, Milestone) {
        rec["done"] = item.done;
    }
    return rec;
}

impl save_file(path: str) {
    text = json.dumps(to_data(), indent=2) + "\n";
    spare = path + ".tmp";
    try {
        with open(spare, "w") as f {
            f.write(text);
        }
        os.replace(spare, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
