impl problems(doc: dict[str, any]) -> list[str] {
    found: list[str] = [];
    check_top(doc, found);
    check_people_and_teams(doc, found);
    check_items(doc, found);
    check_waits(doc, found);
    check_loops(doc, found);
    return found;
}

impl has_value(raw: dict[str, any], key: str) -> bool {
    if key not in raw {
        return False;
    }
    v = raw[key];
    if v is None or v is False {
        return False;
    }
    if isinstance(v, str) and v == "" {
        return False;
    }
    if isinstance(v, list) and len(v) == 0 {
        return False;
    }
    return True;
}

impl names_in(doc: dict[str, any], key: str) -> list[str] {
    out: list[str] = [];
    for raw in list_of(doc.get(key)) {
        if isinstance(raw, dict) {
            called = text_of(raw.get("name"));
            if called != "" {
                out.append(called);
            }
        }
    }
    return out;
}

impl check_top(doc: dict[str, any], found: list[str]) {
    if text_of(doc.get("project")).strip() == "" {
        found.append("the plan has no project name");
    }
    start = doc.get("start");
    if not isinstance(start, str) or parse_day(start) is None {
        found.append(
            f"the plan's start date is missing or not a date written YYYY-MM-DD: "
            f"{json.dumps(start)}",
        );
    }
    for key in ["holidays", "people", "teams", "items", "waits"] {
        if key in doc and not isinstance(doc[key], list) {
            found.append(f"'{key}' should be a list");
        }
    }
    for h in list_of(doc.get("holidays")) {
        if not isinstance(h, str) or parse_day(h) is None {
            found.append(f"holiday {json.dumps(h)} is not a date written YYYY-MM-DD");
        }
    }
}

impl check_people_and_teams(doc: dict[str, any], found: list[str]) {
    seen: set[str] = set();
    for (i, raw) in enumerate(list_of(doc.get("people"))) {
        if not isinstance(raw, dict) or text_of(raw.get("name")) == "" {
            found.append(f"person #{i + 1} has no name");
            continue;
        }
        called = text_of(raw.get("name"));
        if called in seen {
            found.append(f"person '{called}' is listed twice");
        }
        seen.add(called);
    }
    teams: set[str] = set();
    for (i, raw) in enumerate(list_of(doc.get("teams"))) {
        if not isinstance(raw, dict) or text_of(raw.get("name")) == "" {
            found.append(f"team #{i + 1} has no name");
            continue;
        }
        called = text_of(raw.get("name"));
        if called in teams {
            found.append(f"team '{called}' is listed twice");
        }
        teams.add(called);
        if "members" in raw and not isinstance(raw["members"], list) {
            found.append(f"team '{called}': its members should be a list of names");
        }
        members: set[str] = set();
        for m in list_of(raw.get("members")) {
            who = text_of(m);
            if who == "" {
                found.append(f"team '{called}' has a member that is not a name: {json.dumps(m)}");
            } elif who not in seen {
                found.append(
                    f"team '{called}' has member '{who}', and there is no person named '{who}'"
                );
            } elif who in members {
                found.append(f"team '{called}' lists '{who}' twice");
            }
            members.add(who);
        }
    }
}

impl check_items(doc: dict[str, any], found: list[str]) {
    people = names_in(doc, "people");
    seen: set[str] = set();
    for (i, raw) in enumerate(list_of(doc.get("items"))) {
        if not isinstance(raw, dict) or text_of(raw.get("name")) == "" {
            found.append(f"item #{i + 1} has no name");
            continue;
        }
        called = text_of(raw.get("name"));
        if called in seen {
            found.append(f"item '{called}' is listed twice");
        }
        seen.add(called);
        check_item(raw, called, people, found);
    }
}

impl check_item(raw: dict[str, any], label: str, people: list[str], found: list[str]) {
    kind = text_of(raw.get("kind"));
    where = f"item '{label}'";
    if kind not in ["task", "approval", "milestone"] {
        found.append(
            f"{where} has kind {json.dumps(raw.get('kind'))}: it should be task, approval or "
            f"milestone",
        );
        return;
    }
    if "done" in raw and not isinstance(raw["done"], bool) {
        found.append(f"{where}: 'done' should be true or false");
    }
    for key in ["lead", "approver"] {
        if has_value(raw, key) {
            who = text_of(raw[key]);
            if who == "" {
                found.append(
                    f"{where}: its {key} should be one person's name, not {json.dumps(raw[key])}"
                );
            } elif who not in people {
                found.append(f"{where} has {key} '{who}', and there is no person named '{who}'");
            }
        }
    }
    if "helpers" in raw and not isinstance(raw["helpers"], list) {
        found.append(f"{where}: its helpers should be a list of names");
    }
    for h in list_of(raw.get("helpers")) {
        who = text_of(h);
        if who == "" {
            found.append(f"{where} has a helper that is not a name: {json.dumps(h)}");
        } elif who not in people {
            found.append(f"{where} has helper '{who}', and there is no person named '{who}'");
        } elif who == text_of(raw.get("lead")) {
            found.append(f"{where}: '{who}' is both its lead and a helper");
        }
    }
    if kind == "task" {
        est = count_of(raw.get("estimate"));
        if est is None or est < 1 {
            found.append(
                f"{where} is a task, and its estimate should be a whole number of working days, 1 "
                f"or more, not {json.dumps(raw.get('estimate'))}",
            );
        }
        if has_value(raw, "approver") {
            found.append(f"{where} is a task, and only an approval has an approver");
        }
    } elif kind == "approval" {
        if not has_value(raw, "approver") {
            found.append(f"{where} is an approval with no approver");
        }
        if "estimate" in raw and raw["estimate"] is not None {
            found.append(
                f"{where} is an approval with an estimate: an approval always takes 1 working day"
            );
        }
        if has_value(raw, "lead") or has_value(raw, "helpers") {
            found.append(
                f"{where} is an approval with a lead or helpers: it has only its approver"
            );
        }
    } else {
        if has_value(raw, "lead") or has_value(raw, "helpers") or has_value(raw, "approver") {
            found.append(
                f"{where} is a milestone with people on it: nobody is assigned to a milestone"
            );
        }
        if "estimate" in raw and raw["estimate"] is not None {
            found.append(f"{where} is a milestone with an estimate: a milestone takes no time");
        }
        if raw.get("done") is True {
            found.append(
                f"{where} is a milestone marked done: a milestone is done only when everything it "
                f"waits for is",
            );
        }
    }
}

impl check_waits(doc: dict[str, any], found: list[str]) {
    items = names_in(doc, "items");
    seen: set[str] = set();
    for (i, raw) in enumerate(list_of(doc.get("waits"))) {
        if not isinstance(raw, dict) {
            found.append(f"wait #{i + 1} is not an object with 'item' and 'on'");
            continue;
        }
        waiter = text_of(raw.get("item"));
        on = text_of(raw.get("on"));
        where = f"wait #{i + 1} ({waiter or '?'} waits for {on or '?'})";
        ok = True;
        for (key, called) in [("item", waiter), ("on", on)] {
            if called == "" {
                found.append(f"{where}: its '{key}' should be an item's name");
                ok = False;
            } elif called not in items {
                found.append(f"{where}: there is no item named '{called}'");
                ok = False;
            }
        }
        if "gap" in raw and raw["gap"] is not None {
            gap = count_of(raw["gap"]);
            if gap is None or gap < 0 {
                found.append(
                    f"{where}: its gap should be a whole number of working days, 0 or more, not "
                    f"{json.dumps(raw['gap'])}",
                );
            }
        }
        if "reason" in raw and raw["reason"] is not None and not isinstance(raw["reason"], str) {
            found.append(f"{where}: its reason should be text");
        }
        if ok {
            pair = waiter + "\n" + on;
            if pair in seen {
                found.append(f"{where} is listed twice");
            }
            seen.add(pair);
        }
    }
}

impl check_loops(doc: dict[str, any], found: list[str]) {
    plan = build(doc);
    for cycle in find_loops(plan) {
        if len(cycle) == 2 {
            found.append(f"loop: '{cycle[0].name}' waits for itself");
        } else {
            found.append(f"loop: {loop_text(cycle)} (each waits for the next)");
        }
    }
}
