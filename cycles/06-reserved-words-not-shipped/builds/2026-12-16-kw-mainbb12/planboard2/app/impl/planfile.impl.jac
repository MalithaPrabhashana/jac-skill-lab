impl load_plan(path: str) -> list[str] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init`");
    }
    text = "";
    try {
        with open(path, encoding="utf-8") as handle {
            text = handle.read();
        }
    } except UnicodeDecodeError {
        raise PlanError(f"{path} is not a text file");
    } except OSError as err {
        raise PlanError(f"cannot read {path}: {err}");
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except json.JSONDecodeError as err {
        raise PlanError(f"{path} is not valid JSON: {err}");
    }
    return decode_plan(data);
}

impl read_date(raw: any) -> date | None {
    if not isinstance(raw, str) {
        return None;
    }
    try {
        return date.fromisoformat(raw);
    } except ValueError {
        return None;
    }
}

impl read_names(raw: any, where: str, problems: list[str]) -> list[str] {
    names: list[str] = [];
    if raw is None {
        return names;
    }
    if not isinstance(raw, list) {
        problems.append(f"{where} should be a list of names");
        return names;
    }
    held: list[any] = raw;
    for value in held {
        if isinstance(value, str) and value.strip() {
            names.append(value);
        } else {
            problems.append(f"{where} holds {json.dumps(value)}, which is not a name");
        }
    }
    return names;
}

impl decode_plan(data: any) -> list[str] {
    problems: list[str] = [];
    if not isinstance(data, dict) {
        raise PlanError("the plan file should hold one JSON object");
    }
    doc: dict[str, any] = data;
    called = "(unnamed)";
    raw_name: any = doc.get("project");
    if isinstance(raw_name, str) and raw_name.strip() {
        called = raw_name;
    } else {
        problems.append("the project has no name ('project' should be a string)");
    }
    start = read_date(doc.get("start"));
    if start is None {
        problems.append(
            f"the project's start date {json.dumps(doc.get('start'))} is not a date like 2027-01-04"
        );
        start = date.today();
    }
    plan = root ++> Project(name=called, start=start);
    for raw in read_names(doc.get("holidays"), "'holidays'", problems) {
        day = read_date(raw);
        if day is None {
            problems.append(f"the holiday '{raw}' is not a date like 2027-01-04");
        } elif day in plan.holidays {
            problems.append(f"the holiday {raw} is listed twice");
        } else {
            plan.holidays.append(day);
        }
    }
    plan.holidays.sort();
    for who in read_names(doc.get("people"), "'people'", problems) {
        if [root --> [?:Person, name == who]] {
            problems.append(f"the person '{who}' is listed twice");
        } else {
            root ++> Person(name=who);
        }
    }
    raw_teams: any = doc.get("teams");
    if raw_teams is not None and not isinstance(raw_teams, list) {
        problems.append("'teams' should be a list of teams");
    } elif raw_teams is not None {
        team_list: list[any] = raw_teams;
        for raw_team in team_list {
            if not isinstance(raw_team, dict) {
                problems.append(f"'teams' holds {json.dumps(raw_team)}, which is not a team");
                continue;
            }
            team_doc: dict[str, any] = raw_team;
            team_name: any = team_doc.get("name");
            if not isinstance(team_name, str) or not team_name.strip() {
                problems.append(f"a team has no name: {json.dumps(raw_team)}");
                continue;
            }
            if [root --> [?:Team, name == team_name]] {
                problems.append(f"the team '{team_name}' is listed twice");
                continue;
            }
            team = root ++> Team(name=team_name);
            where = f"team '{team_name}'";
            for member in read_names(team_doc.get("members"), f"{where}'s members", problems) {
                found = [root --> [?:Person, name == member]];
                if not found {
                    problems.append(f"{where}: its member '{member}' does not exist");
                } elif found[0] in members_of(team) {
                    problems.append(f"{where}: '{member}' is listed twice");
                } else {
                    team +>:Member:+> found[0];
                }
            }
        }
    }
    raw_items: any = doc.get("items");
    made: list[tuple[dict[str, any], Item]] = [];
    if raw_items is not None and not isinstance(raw_items, list) {
        problems.append("'items' should be a list of work items");
    } elif raw_items is not None {
        item_list: list[any] = raw_items;
        for (index, raw_item) in enumerate(item_list) {
            item = read_item(raw_item, index, problems);
            if item is not None {
                item_doc: dict[str, any] = raw_item;
                made.append((item_doc, item));
            }
        }
    }
    for (item_doc, item) in made {
        read_staff(item_doc, item, problems);
    }
    for (item_doc, item) in made {
        read_waits(item_doc, item, problems);
    }
    return problems;
}

impl read_item(raw: any, index: int, problems: list[str]) -> Item | None {
    if not isinstance(raw, dict) {
        problems.append(f"item {index + 1} of 'items' is {json.dumps(raw)}, which is not an item");
        return None;
    }
    doc: dict[str, any] = raw;
    called: any = doc.get("name");
    if not isinstance(called, str) or not called.strip() {
        problems.append(f"item {index + 1} of 'items' has no name");
        return None;
    }
    if [root --> [?:Item, name == called]] {
        problems.append(f"the item '{called}' is listed twice");
        return None;
    }
    where = f"item '{called}'";
    kind: any = doc.get("kind");
    done_raw: any = doc.get("done", False);
    done = False;
    if isinstance(done_raw, bool) {
        done = done_raw;
    } else {
        problems.append(f"{where}: 'done' should be true or false");
    }
    estimate: any = doc.get("estimate");
    if kind == "task" {
        days = 1;
        if estimate is None {
            problems.append(f"{where}: a task needs an estimate in working days");
        } elif isinstance(estimate, bool) or not isinstance(estimate, int) or estimate < 1 {
            problems.append(
                f"{where}: its estimate {json.dumps(estimate)} is not a whole number of working "
                f"days, 1 or more",
            );
        } else {
            days = estimate;
        }
        return root ++> Task(name=called, done=done, estimate=days);
    }
    if kind == "approval" {
        if estimate is not None {
            problems.append(
                f"{where}: an approval has an estimate ({json.dumps(estimate)}); approvals always "
                f"take 1 working day",
            );
        }
        return root ++> Approval(name=called, done=done);
    }
    if kind == "milestone" {
        if estimate is not None {
            problems.append(f"{where}: a milestone has an estimate; milestones take no time");
        }
        if done_raw == True {
            problems.append(
                f"{where}: a milestone is marked done by hand; it is done when everything it waits "
                f"for is done",
            );
        }
        return root ++> Milestone(name=called);
    }
    problems.append(
        f"{where}: its kind {json.dumps(kind)} should be \"task\", \"approval\" or \"milestone\""
    );
    return None;
}

impl read_staff(raw: dict[str, any], item: Item, problems: list[str]) {
    where = f"item '{item.name}'";
    lead: any = raw.get("lead");
    approver: any = raw.get("approver");
    helpers = read_names(raw.get("helpers"), f"{where}'s helpers", problems);
    wanted: list[tuple[str, Role]] = [];
    if lead is not None {
        if isinstance(lead, str) {
            wanted.append((lead, Role.LEAD));
        } else {
            problems.append(f"{where}: its lead {json.dumps(lead)} is not a name");
        }
    }
    for helper in helpers {
        wanted.append((helper, Role.HELPER));
    }
    if approver is not None {
        if isinstance(approver, str) {
            wanted.append((approver, Role.APPROVER));
        } else {
            problems.append(f"{where}: its approver {json.dumps(approver)} is not a name");
        }
    }
    if isinstance(item, Milestone) {
        if wanted {
            names = ", ".join([w[0] for w in wanted]);
            problems.append(
                f"{where}: a milestone has people ({names}); nobody is assigned to a milestone"
            );
        }
        return;
    }
    if isinstance(item, Approval) {
        if lead is not None or helpers {
            problems.append(f"{where}: an approval has a lead or helpers; it has only an approver");
        }
        if approver is None {
            problems.append(f"{where}: an approval has no approver");
        }
    }
    if isinstance(item, Task) and approver is not None {
        problems.append(f"{where}: a task has an approver; tasks have a lead and helpers");
    }
    placed: set[str] = set();
    for (who, role) in wanted {
        if isinstance(item, Approval) and role != Role.APPROVER {
            continue;
        }
        if isinstance(item, Task) and role == Role.APPROVER {
            continue;
        }
        found = [root --> [?:Person, name == who]];
        if not found {
            problems.append(f"{where}: its {role.value} '{who}' does not exist");
            continue;
        }
        if who in placed {
            problems.append(f"{where}: '{who}' is on it twice");
            continue;
        }
        placed.add(who);
        found[0] +>:Works(role=role):+> item;
    }
}

impl read_waits(raw: dict[str, any], item: Item, problems: list[str]) {
    where = f"item '{item.name}'";
    waits: any = raw.get("waits_for");
    if waits is None {
        return;
    }
    if not isinstance(waits, list) {
        problems.append(f"{where}: 'waits_for' should be a list");
        return;
    }
    wait_list: list[any] = waits;
    for entry_raw in wait_list {
        target_name: any = None;
        gap: any = 0;
        reason: any = "";
        if isinstance(entry_raw, str) {
            target_name = entry_raw;
        } elif isinstance(entry_raw, dict) {
            entry_doc: dict[str, any] = entry_raw;
            target_name = entry_doc.get("item");
            gap = entry_doc.get("gap", 0);
            reason = entry_doc.get("reason", "");
        }
        if not isinstance(target_name, str) {
            problems.append(f"{where}: it waits for {json.dumps(entry_raw)}, which names no item");
            continue;
        }
        found = [root --> [?:Item, name == target_name]];
        if not found {
            problems.append(f"{where}: it waits for '{target_name}', which does not exist");
            continue;
        }
        if isinstance(gap, bool) or not isinstance(gap, int) or gap < 0 {
            problems.append(
                f"{where}: the gap after '{target_name}' is {json.dumps(gap)}, not a whole number "
                f"of days, 0 or more",
            );
            gap = 0;
        }
        if reason is None {
            reason = "";
        }
        if not isinstance(reason, str) {
            problems.append(f"{where}: the reason for waiting on '{target_name}' is not text");
            reason = "";
        }
        target = found[0];
        if target in [item ->:WaitsFor:->] {
            problems.append(f"{where}: it waits for '{target_name}' twice");
            continue;
        }
        item +>:WaitsFor(gap=gap, reason=reason):+> target;
    }
}

impl encode_item(item: Item) -> dict[str, any] {
    doc: dict[str, any] = {"name": item.name, "kind": kind_of(item)};
    if isinstance(item, Task) {
        doc["estimate"] = item.estimate;
    }
    if not isinstance(item, Milestone) {
        doc["done"] = item.done;
    }
    if isinstance(item, Task) {
        lead = lead_of(item);
        doc["lead"] = lead.name if lead is not None else None;
        doc["helpers"] = [p.name for p in staff_of(item, Role.HELPER)];
    }
    if isinstance(item, Approval) {
        approvers = staff_of(item, Role.APPROVER);
        doc["approver"] = approvers[0].name if approvers else None;
    }
    waits: list[any] = [];
    for link in waits_of(item) {
        one: dict[str, any] = {"item": wait_target(link).name};
        if link.gap {
            one["gap"] = link.gap;
        }
        if link.reason {
            one["reason"] = link.reason;
        }
        waits.append(one);
    }
    doc["waits_for"] = waits;
    return doc;
}

impl encode_plan -> dict[str, any] {
    plan = project();
    team_docs: list[any] = [];
    for team in teams() {
        team_doc: dict[str, any] = {
            "name": team.name,
            "members": [p.name for p in members_of(team)],
        };
        team_docs.append(team_doc);
    }
    return {
        "project": plan.name,
        "start": plan.start.isoformat(),
        "holidays": [d.isoformat() for d in plan.holidays],
        "people": [p.name for p in people()],
        "teams": team_docs,
        "items": [encode_item(i) for i in items()],
    };
}

impl save_plan(path: str) {
    text = json.dumps(encode_plan(), indent=2, ensure_ascii=False) + "\n";
    partial = path + ".tmp";
    try {
        with open(partial, "w", encoding="utf-8") as handle {
            handle.write(text);
        }
        os.replace(partial, path);
    } except OSError as err {
        raise PlanError(f"cannot write {path}: {err}");
    }
}
