impl parse_day(text: str) -> date | None {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl create_plan(path: str, name: str, start: str, replace: bool) {
    if os.path.exists(path) and not replace {
        raise PlanError(f"{path} exists already; pass --force to start it again");
    }
    clear_plan();
    root ++> Project(name=name, start=start);
    save_plan(path);
}

impl load_plan(path: str) -> list[str] {
    clear_plan();
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init`");
    }
    try {
        with open(path, encoding="utf-8") as f {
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
        raise PlanError(f"{path} does not hold a plan: it is not a JSON object");
    }
    doc: dict[str, any] = raw;
    problems: list[str] = [];
    name = text_of(doc.get("project"));
    if name is None {
        problems.append("the plan has no project name");
        name = "";
    }
    start = text_of(doc.get("start"));
    if start is None or parse_day(start) is None {
        raise PlanError(f"{path} has no valid start date (YYYY-MM-DD)");
    }
    holidays: list[str] = [];
    for h in list_of(doc.get("holidays"), "holidays", problems) {
        day = text_of(h);
        if day is None or parse_day(day) is None {
            problems.append(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
        } else {
            holidays.append(day);
        }
    }
    root ++> Project(name=name, start=start, holidays=sorted(set(holidays)));
    read_people(doc, problems);
    read_teams(doc, problems);
    read_items(doc, problems);
    read_links(doc, problems);
    return problems;
}

impl claim(name: str, what: str, problems: list[str]) -> bool {
    if not valid_name(name) {
        problems.append(f"{what} name '{name}' is not a valid name");
        return False;
    }
    taken = kind_of_name(name);
    if taken is not None {
        problems.append(f"the name '{name}' is used twice (a {taken} and a {what})");
        return False;
    }
    return True;
}

impl list_of(value: any, what: str, problems: list[str]) -> list[any] {
    if value is None {
        return [];
    }
    if not isinstance(value, list) {
        problems.append(f"'{what}' should be a list");
        return [];
    }
    result: list[any] = value;
    return result;
}

impl text_of(value: any) -> str | None {
    if isinstance(value, str) {
        result: str = value;
        return result;
    }
    return None;
}

impl int_of(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    result: int = value;
    return result;
}

impl read_people(doc: dict[str, any], problems: list[str]) {
    for rec in list_of(doc.get("people"), "people", problems) {
        name: str | None = None;
        if isinstance(rec, dict) {
            name = text_of(rec.get("name"));
        } else {
            name = text_of(rec);
        }
        if name is None {
            problems.append(f"a person has no name: {json.dumps(rec)}");
        } elif claim(name, "person", problems) {
            root ++> Person(name=name);
        }
    }
}

impl read_teams(doc: dict[str, any], problems: list[str]) {
    for rec in list_of(doc.get("teams"), "teams", problems) {
        if not isinstance(rec, dict) {
            problems.append(f"a team is not an object: {json.dumps(rec)}");
            continue;
        }
        name = text_of(rec.get("name"));
        if name is None {
            problems.append(f"a team has no name: {json.dumps(rec)}");
            continue;
        }
        if not claim(name, "team", problems) {
            continue;
        }
        team = root ++> Team(name=name);
        for who in list_of(rec.get("members"), f"members of team {name}", problems) {
            member = text_of(who);
            person = find_person(member) if member is not None else None;
            if person is None {
                problems.append(
                    f"team '{name}' has a member that does not exist: {json.dumps(who)}"
                );
            } elif person not in [team ->:Member:->] {
                team +>:Member:+> person;
            }
        }
    }
}

impl read_items(doc: dict[str, any], problems: list[str]) {
    for rec in list_of(doc.get("items"), "items", problems) {
        if not isinstance(rec, dict) {
            problems.append(f"an item is not an object: {json.dumps(rec)}");
            continue;
        }
        name = text_of(rec.get("name"));
        if name is None {
            problems.append(f"an item has no name: {json.dumps(rec)}");
            continue;
        }
        kind = text_of(rec.get("kind"));
        if kind not in ["task", "approval", "milestone"] {
            problems.append(f"item '{name}' has an unknown kind: {json.dumps(rec.get('kind'))}");
            continue;
        }
        if not claim(name, kind, problems) {
            continue;
        }
        title = text_of(rec.get("title")) or "";
        done = rec.get("done", False);
        if not isinstance(done, bool) {
            problems.append(f"item '{name}': 'done' should be true or false");
            done = False;
        }
        estimate: int | None = None;
        if rec.get("estimate") is not None {
            estimate = int_of(rec.get("estimate"));
            if estimate is None or estimate < 0 {
                problems.append(
                    f"item '{name}': the estimate should be a whole number of days, 0 or more"
                );
                estimate = None;
            }
        }
        item: Item = Task(name=name);
        if kind == "task" {
            item = Task(name=name, title=title, done=done, estimate=estimate);
        } elif kind == "approval" {
            item = Approval(name=name, title=title, done=done, estimate=estimate);
        } else {
            item = Milestone(name=name, title=title, done=done, estimate=estimate);
        }
        root ++> item;
    }
}

impl link_person(item: Item, who: any, role: str, problems: list[str]) {
    name = text_of(who);
    person = find_person(name) if name is not None else None;
    if person is None {
        problems.append(
            f"item '{item.name}' names a {role} that does not exist: {json.dumps(who)}"
        );
        return;
    }
    if role == "lead" {
        person +>:Leads:+> item;
    } elif role == "helper" {
        if person not in [item <-:Helps:<-] {
            person +>:Helps:+> item;
        }
    } else {
        person +>:Approves:+> item;
    }
}

impl read_links(doc: dict[str, any], problems: list[str]) {
    for rec in list_of(doc.get("items"), "items", problems) {
        if not isinstance(rec, dict) {
            continue;
        }
        name = text_of(rec.get("name"));
        item = find_item(name) if name is not None else None;
        if item is None or name is None {
            continue;
        }
        if rec.get("lead") is not None {
            link_person(item, rec.get("lead"), "lead", problems);
        }
        for who in list_of(rec.get("helpers"), f"helpers of {name}", problems) {
            link_person(item, who, "helper", problems);
        }
        if rec.get("approver") is not None {
            link_person(item, rec.get("approver"), "approver", problems);
        }
        for w in list_of(rec.get("waits_for"), f"waits_for of {name}", problems) {
            other_name: str | None = None;
            gap: int | None = 0;
            reason = "";
            if isinstance(w, dict) {
                other_name = text_of(w.get("item"));
                if w.get("gap") is not None {
                    gap = int_of(w.get("gap"));
                }
                reason = text_of(w.get("reason")) or "";
            } else {
                other_name = text_of(w);
            }
            other = find_item(other_name) if other_name is not None else None;
            if other is None {
                problems.append(
                    f"item '{name}' waits for an item that does not exist: {json.dumps(w)}"
                );
                continue;
            }
            if gap is None or gap < 0 {
                problems.append(
                    f"item '{name}': the gap after '{other.name}' should be a whole number of "
                    f"days, 0 or more",
                );
                gap = 0;
            }
            if other in [item ->:WaitsFor:->] {
                problems.append(f"item '{name}' waits for '{other.name}' twice");
                continue;
            }
            item +>:WaitsFor(gap=gap or 0, reason=reason):+> other;
        }
    }
}

impl save_plan(path: str) {
    proj = project();
    items: list[dict[str, any]] = [];
    for item in all_items() {
        rec: dict[str, any] = {"name": item.name, "kind": item.kind()};
        if item.title {
            rec["title"] = item.title;
        }
        if item.estimate is not None {
            rec["estimate"] = item.estimate;
        }
        if not isinstance(item, Milestone) or item.done {
            rec["done"] = item.done;
        }
        leads = [p.name for p in [item <-:Leads:<-]];
        if len(leads) == 1 {
            rec["lead"] = leads[0];
        }
        helpers = [p.name for p in helpers_of(item)];
        if helpers {
            rec["helpers"] = helpers;
        }
        approver = approver_of(item);
        if approver is not None {
            rec["approver"] = approver.name;
        }
        waits: list[dict[str, any]] = [];
        for w in waits_of(item) {
            one: dict[str, any] = {"item": w.other.name};
            if w.gap {
                one["gap"] = w.gap;
            }
            if w.reason {
                one["reason"] = w.reason;
            }
            waits.append(one);
        }
        if waits {
            rec["waits_for"] = waits;
        }
        items.append(rec);
    }
    doc: dict[str, any] = {
        "planboard": 1,
        "project": proj.name,
        "start": proj.start,
        "holidays": proj.holidays,
        "people": [{"name": p.name} for p in all_people()],
        "teams": [
            {"name": t.name, "members": [p.name for p in members_of(t)]}
            for t in all_teams()
        ],
        "items": items,
    };
    temp = path + ".tmp";
    try {
        with open(temp, "w", encoding="utf-8") as f {
            f.write(json.dumps(doc, indent=2) + "\n");
        }
        os.replace(temp, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
