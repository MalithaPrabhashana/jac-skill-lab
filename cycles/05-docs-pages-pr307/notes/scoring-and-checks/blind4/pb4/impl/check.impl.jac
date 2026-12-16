impl is_whole(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool);
}

impl is_day(v: any) -> bool {
    if not isinstance(v, str) {
        return False;
    }
    try {
        date.fromisoformat(v);
        return True;
    } except ValueError {
        return False;
    }
}

impl names_in(raw: dict[str, any], key: str, what: str, problems: list[str]) -> list[str] {
    v = raw.get(key, []);
    if not isinstance(v, list) {
        problems.append(f"{what}: should be a list of names");
        return [];
    }
    out: list[str] = [];
    for n in v {
        if not isinstance(n, str) or n.strip() == "" {
            problems.append(f"{what}: {json_text(n)} is not a name");
        } else {
            out.append(n);
        }
    }
    return out;
}

impl json_text(v: any) -> str {
    if isinstance(v, str) {
        return f"'{v}'";
    }
    return str(v);
}

impl check_top(raw: dict[str, any], problems: list[str]) {
    project = raw.get("project", None);
    if not isinstance(project, str) or project.strip() == "" {
        problems.append("the plan has no project name");
    }
    start = raw.get("start", None);
    if not is_day(start) {
        problems.append(f"the start date {json_text(start)} is not a date (YYYY-MM-DD)");
    }
    hols = raw.get("holidays", []);
    if not isinstance(hols, list) {
        problems.append("holidays: should be a list of dates");
    } else {
        for h in hols {
            if not is_day(h) {
                problems.append(f"holiday {json_text(h)} is not a date (YYYY-MM-DD)");
            }
        }
    }
}

impl check_people(raw: dict[str, any], problems: list[str]) -> set[str] {
    people: set[str] = set();
    for n in names_in(raw, "people", "people", problems) {
        if n in people {
            problems.append(f"person {n} is listed twice");
        }
        people.add(n);
    }
    return people;
}

impl check_teams(raw: dict[str, any], people: set[str], problems: list[str]) {
    teams = raw.get("teams", []);
    if not isinstance(teams, list) {
        problems.append("teams: should be a list");
        return;
    }
    seen: set[str] = set();
    for t in teams {
        if not isinstance(t, dict) {
            problems.append(f"teams: {json_text(t)} is not a team");
            continue;
        }
        name = t.get("name", None);
        if not isinstance(name, str) or name.strip() == "" {
            problems.append("a team has no name");
            continue;
        }
        if name in seen {
            problems.append(f"team {name} is listed twice");
        }
        seen.add(name);
        for m in names_in(t, "members", f"team {name} members", problems) {
            if m not in people {
                problems.append(f"team {name} has member {m}, who is not a person in the plan");
            }
        }
    }
}

impl check_person_field(
    r: dict[str, any], key: str, label: str, people: set[str], problems: list[str]
) {
    v = r.get(key, None);
    if v is None {
        return;
    }
    if not isinstance(v, str) {
        problems.append(f"{label} {json_text(v)} is not a name");
    } elif v not in people {
        problems.append(f"{label} {v} is not a person in the plan");
    }
}

impl check_item(r: dict[str, any], people: set[str], problems: list[str]) {
    name: str = r["name"];
    kind = r.get("kind", None);
    has_people = r.get("lead", None) is not None
        or r.get("approver", None) is not None
        or bool(r.get("helpers", []));
    if kind == "task" {
        est = r.get("estimate", None);
        if est is None {
            problems.append(f"task {name} has no estimate");
        } elif not is_whole(est) or est < 1 {
            problems.append(
                f"task {name} has estimate {json_text(est)}: it should be a whole number of "
                f"working days, 1 or more",
            );
        } elif est > MOST_DAYS {
            problems.append(f"task {name} has estimate {est}: more than {MOST_DAYS} working days");
        }
        if r.get("approver", None) is not None {
            problems.append(
                f"task {name} has an approver: only approvals have one (a task has a lead and "
                f"helpers)",
            );
        }
        check_person_field(r, "lead", f"task {name} lead", people, problems);
        helpers = r.get("helpers", []);
        if not isinstance(helpers, list) {
            problems.append(f"task {name} helpers: should be a list of names");
        } else {
            for h in helpers {
                if not isinstance(h, str) {
                    problems.append(f"task {name} helper {json_text(h)} is not a name");
                } elif h not in people {
                    problems.append(f"task {name} helper {h} is not a person in the plan");
                } elif h == r.get("lead", None) {
                    problems.append(f"task {name}: {h} is both its lead and a helper");
                }
            }
        }
    } elif kind == "approval" {
        if r.get("approver", None) is None {
            problems.append(f"approval {name} has no approver");
        } else {
            check_person_field(r, "approver", f"approval {name} approver", people, problems);
        }
        if r.get("estimate", None) is not None {
            problems.append(
                f"approval {name} has an estimate: an approval always takes 1 working day"
            );
        }
        if r.get("lead", None) is not None or bool(r.get("helpers", [])) {
            problems.append(
                f"approval {name} has a lead or helpers: an approval has only its approver"
            );
        }
    } elif kind == "milestone" {
        if has_people {
            problems.append(f"milestone {name} has people on it: a milestone has nobody assigned");
        }
        if r.get("estimate", None) is not None {
            problems.append(f"milestone {name} has an estimate: a milestone takes no time");
        }
        if r.get("done", False) is True {
            problems.append(
                f"milestone {name} is marked done: a milestone is done when everything it waits "
                f"for is done",
            );
        }
    } else {
        problems.append(
            f"item {name} has kind {json_text(kind)}: it should be task, approval or milestone"
        );
    }
    done = r.get("done", False);
    if not isinstance(done, bool) {
        problems.append(f"item {name} has done {json_text(done)}: it should be true or false");
    }
}

impl check_waits(r: dict[str, any], items: set[str], problems: list[str]) {
    name: str = r["name"];
    waits = r.get("waits_for", []);
    if not isinstance(waits, list) {
        problems.append(f"item {name} waits_for: should be a list");
        return;
    }
    seen: set[str] = set();
    for w in waits {
        if not isinstance(w, dict) {
            problems.append(f"item {name} waits_for: {json_text(w)} is not a wait");
            continue;
        }
        on = w.get("item", None);
        if not isinstance(on, str) {
            problems.append(f"item {name} waits for {json_text(on)}, which is not an item name");
            continue;
        }
        if on not in items {
            problems.append(f"item {name} waits for {on}, which is not an item in the plan");
        }
        if on in seen {
            problems.append(f"item {name} waits for {on} twice");
        }
        seen.add(on);
        gap = w.get("gap", 0);
        if not is_whole(gap) or gap < 0 or gap > MOST_DAYS {
            problems.append(
                f"item {name} waits for {on} with gap {json_text(gap)}: it should be a whole "
                f"number of working days, 0 to {MOST_DAYS}",
            );
        }
        reason = w.get("reason", "");
        if not isinstance(reason, str) {
            problems.append(
                f"item {name} waits for {on} with reason {json_text(reason)}: it should be text"
            );
        }
    }
}

impl check_items(raw: dict[str, any], people: set[str], problems: list[str]) {
    entries = raw.get("items", []);
    if not isinstance(entries, list) {
        problems.append("items: should be a list");
        return;
    }
    named: list[dict[str, any]] = [];
    items: set[str] = set();
    for r in entries {
        if not isinstance(r, dict) {
            problems.append(f"items: {json_text(r)} is not an item");
            continue;
        }
        name = r.get("name", None);
        if not isinstance(name, str) or name.strip() == "" {
            problems.append(f"an item has no name (kind {json_text(r.get('kind', None))})");
            continue;
        }
        if name in items {
            problems.append(f"item {name} is listed twice");
            continue;
        }
        items.add(name);
        named.append(r);
    }
    for r in named {
        check_item(r, people, problems);
        check_waits(r, items, problems);
    }
}

impl raw_problems(raw: dict[str, any]) -> list[str] {
    problems: list[str] = [];
    check_top(raw, problems);
    people = check_people(raw, problems);
    check_teams(raw, people, problems);
    check_items(raw, people, problems);
    return problems;
}
