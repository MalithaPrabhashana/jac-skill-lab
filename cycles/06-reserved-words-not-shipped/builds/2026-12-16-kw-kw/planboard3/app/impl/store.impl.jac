impl text_of(v: any) -> str {
    if isinstance(v, str) {
        return v;
    }
    return "";
}

impl list_of(v: any) -> list[any] {
    if isinstance(v, list) {
        return v;
    }
    return [];
}

impl int_of(v: any) -> int | None {
    if isinstance(v, bool) {
        return None;
    }
    if isinstance(v, int) {
        return v;
    }
    return None;
}

impl is_date(v: any) -> bool {
    if not isinstance(v, str) {
        return False;
    }
    try {
        date.fromisoformat(v);
    } except ValueError {
        return False;
    }
    return len(v) == 10;
}

impl read_doc(path: str) -> dict[str, any] {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init NAME START`");
    }
    text = "";
    with open(path) as f {
        text = f.read();
    }
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: it should be a JSON object");
    }
    doc: dict[str, any] = raw;
    return doc;
}

impl write_doc(path: str, doc: dict[str, any]) {
    spare = path + ".tmp";
    with open(spare, "w") as f {
        f.write(json.dumps(doc, indent=2) + "\n");
    }
    os.replace(spare, path);
}

impl doc_problems(doc: dict[str, any]) -> list[str] {
    problems: list[str] = [];
    if not text_of(doc.get("project")) {
        problems.append("the plan has no project name");
    }
    if not is_date(doc.get("start")) {
        problems.append(
            f"the start date {json.dumps(doc.get('start'))} is not a date like 2027-01-04"
        );
    }
    for key in ["holidays", "people", "teams", "items"] {
        if key in doc and not isinstance(doc[key], list) {
            problems.append(f"'{key}' should be a list");
        }
    }
    for h in list_of(doc.get("holidays")) {
        if not is_date(h) {
            problems.append(f"the holiday {json.dumps(h)} is not a date like 2027-01-04");
        }
    }
    people: set[str] = set();
    for p in list_of(doc.get("people")) {
        who = text_of(p);
        if not who {
            problems.append(f"the person {json.dumps(p)} has no name");
        } elif who in people {
            problems.append(f"person '{who}' is listed twice");
        }
        people.add(who);
    }
    team_names: set[str] = set();
    for t in list_of(doc.get("teams")) {
        if not isinstance(t, dict) {
            problems.append(f"the team {json.dumps(t)} is not a team");
            continue;
        }
        called = text_of(t.get("name"));
        if not called {
            problems.append(f"a team has no name");
            continue;
        }
        if called in team_names {
            problems.append(f"team '{called}' is listed twice");
        }
        team_names.add(called);
        if "members" in t and not isinstance(t["members"], list) {
            problems.append(f"team '{called}': 'members' should be a list");
        }
        for m in list_of(t.get("members")) {
            if text_of(m) not in people {
                problems.append(
                    f"team '{called}': member {json.dumps(m)} is not a person in the plan"
                );
            }
        }
    }
    names: set[str] = set();
    for raw in list_of(doc.get("items")) {
        if isinstance(raw, dict) {
            called = text_of(raw.get("name"));
            if called and called in names {
                problems.append(f"item '{called}' is listed twice");
            }
            names.add(called);
        }
    }
    for (at, raw) in enumerate(list_of(doc.get("items"))) {
        problems.extend(item_problems(raw, at, people, names));
    }
    return problems;
}

impl item_problems(raw: any, at: int, people: set[str], names: set[str]) -> list[str] {
    problems: list[str] = [];
    if not isinstance(raw, dict) {
        return [f"item number {at + 1} is not an item"];
    }
    called = text_of(raw.get("name"));
    if not called {
        return [f"item number {at + 1} has no name"];
    }
    label = f"item '{called}'";
    kind = text_of(raw.get("kind"));
    if kind not in KINDS {
        problems.append(
            f"{label} has the unknown kind {json.dumps(raw.get('kind'))}: use task, approval or "
            f"milestone",
        );
    } else {
        label = f"{kind} '{called}'";
    }
    has_estimate = "estimate" in raw and raw["estimate"] is not None;
    if kind == "task" {
        est = int_of(raw.get("estimate"));
        if not has_estimate {
            problems.append(f"{label} has no estimate");
        } elif est is None or est < 0 {
            problems.append(
                f"{label} has the estimate {json.dumps(raw['estimate'])}: it should be a whole "
                f"number of working days",
            );
        }
    } elif kind == "approval" and has_estimate {
        problems.append(f"{label} has an estimate: an approval always takes 1 working day");
    } elif kind == "milestone" and has_estimate {
        problems.append(f"{label} has an estimate: a milestone takes no time");
    }
    if "done" in raw and not isinstance(raw["done"], bool) {
        problems.append(f"{label}: 'done' should be true or false");
    }
    if kind == "milestone" and raw.get("done") == True {
        problems.append(
            f"{label} is marked done by hand: a milestone is done when everything it waits for is"
        );
    }
    lead = raw.get("lead");
    helpers = list_of(raw.get("helpers"));
    approver = raw.get("approver");
    if "helpers" in raw and not isinstance(raw["helpers"], list) {
        problems.append(f"{label}: 'helpers' should be a list");
    }
    named: list[tuple[str, any]] = [];
    if lead is not None {
        named.append(("lead", lead));
    }
    for h in helpers {
        named.append(("helper", h));
    }
    if approver is not None {
        named.append(("approver", approver));
    }
    if kind == "approval" {
        if approver is None {
            problems.append(f"{label} has no approver");
        }
        if lead is not None or helpers {
            problems.append(f"{label} has a lead or helpers: an approval has only its approver");
        }
    } elif kind == "milestone" {
        if named {
            roles = ", ".join([f"{role} {json.dumps(who)}" for (role, who) in named]);
            problems.append(f"{label} has people on it ({roles}): a milestone has nobody assigned");
        }
    } elif kind == "task" and approver is not None {
        problems.append(f"{label} has an approver: only approvals have one");
    }
    for (role, who) in named {
        if text_of(who) not in people {
            problems.append(f"{label}: {role} {json.dumps(who)} is not a person in the plan");
        }
    }
    if "waits_for" in raw and not isinstance(raw["waits_for"], list) {
        problems.append(f"{label}: 'waits_for' should be a list");
    }
    for w in list_of(raw.get("waits_for")) {
        if not isinstance(w, dict) {
            problems.append(f"{label}: the wait {json.dumps(w)} names no item");
            continue;
        }
        target = text_of(w.get("item"));
        if target not in names {
            problems.append(
                f"{label} waits for {json.dumps(w.get('item'))}, which is not an item in the plan"
            );
        }
        gap = int_of(w.get("gap", 0));
        if gap is None or gap < 0 {
            problems.append(
                f"{label}: the gap after '{target}' should be a whole number of working days"
            );
        }
        if "reason" in w and not isinstance(w["reason"], str) {
            problems.append(f"{label}: the reason for waiting on '{target}' should be text");
        }
    }
    return problems;
}

impl clear_graph {
    for n in [root -->] {
        root del --> n;
    }
}

impl build(doc: dict[str, any]) {
    clear_graph();
    root ++> Plan(
        project=text_of(doc.get("project")),
        start=text_of(doc.get("start")),
        holidays=[text_of(h) for h in list_of(doc.get("holidays")) if is_date(h)],
    );
    folk: dict[str, Person] = {};
    for p in list_of(doc.get("people")) {
        who = text_of(p);
        if who and who not in folk {
            folk[who] = root ++> Person(name=who);
        }
    }
    for t in list_of(doc.get("teams")) {
        if not isinstance(t, dict) {
            continue;
        }
        called = text_of(t.get("name"));
        if not called or team_named(called) is not None {
            continue;
        }
        team = root ++> Team(name=called);
        for m in list_of(t.get("members")) {
            who = text_of(m);
            if who in folk and folk[who] not in [team ->:Member:->] {
                team +>:Member:+> folk[who];
            }
        }
    }
    made: dict[str, Item] = {};
    rows: list[dict[str, any]] = [];
    for raw in list_of(doc.get("items")) {
        if not isinstance(raw, dict) {
            continue;
        }
        row: dict[str, any] = raw;
        called = text_of(row.get("name"));
        if not called or called in made {
            continue;
        }
        kind = text_of(row.get("kind"));
        done = row.get("done") == True;
        it: Item | None = None;
        if kind == "task" {
            est = int_of(row.get("estimate"));
            it = root ++> Task(name=called, done=done, estimate=max(est or 0, 0));
        } elif kind == "approval" {
            it = root ++> Approval(name=called, done=done);
        } elif kind == "milestone" {
            it = root ++> Milestone(name=called);
        }
        if it is not None {
            made[called] = it;
            rows.append(row);
        }
    }
    for row in rows {
        it = made[text_of(row.get("name"))];
        lead = text_of(row.get("lead"));
        if lead in folk and lead_of(it) is None {
            folk[lead] +>:Leads:+> it;
        }
        for h in list_of(row.get("helpers")) {
            who = text_of(h);
            if who in folk and folk[who] not in helpers_of(it) {
                folk[who] +>:Helps:+> it;
            }
        }
        approver = text_of(row.get("approver"));
        if approver in folk and approver_of(it) is None {
            folk[approver] +>:Approves:+> it;
        }
        for w in list_of(row.get("waits_for")) {
            if not isinstance(w, dict) {
                continue;
            }
            target = text_of(w.get("item"));
            if target not in made or wait_on(it, made[target]) is not None {
                continue;
            }
            gap = int_of(w.get("gap", 0));
            it +>:Waits(gap=max(gap or 0, 0), reason=text_of(w.get("reason"))):+> made[target];
        }
    }
}

impl to_doc -> dict[str, any] {
    plan = the_plan();
    out_items: list[dict[str, any]] = [];
    for it in items() {
        row: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            row["estimate"] = it.estimate;
        }
        if not isinstance(it, Milestone) {
            row["done"] = it.done;
        }
        lead = lead_of(it);
        if lead is not None {
            row["lead"] = lead.name;
        }
        helpers = helpers_of(it);
        if helpers {
            row["helpers"] = [h.name for h in helpers];
        }
        approver = approver_of(it);
        if approver is not None {
            row["approver"] = approver.name;
        }
        waits: list[dict[str, any]] = [];
        for target in waits_for(it) {
            e = wait_on(it, target);
            if e is not None {
                w: dict[str, any] = {"item": target.name, "gap": e.gap};
                if e.reason {
                    w["reason"] = e.reason;
                }
                waits.append(w);
            }
        }
        row["waits_for"] = waits;
        out_items.append(row);
    }
    out_teams: list[dict[str, any]] = [];
    for t in teams() {
        out_teams.append({"name": t.name, "members": [m.name for m in [t ->:Member:->]]});
    }
    doc: dict[str, any] = {
        "project": plan.project,
        "start": plan.start,
        "holidays": sorted(plan.holidays),
        "people": [p.name for p in people()],
        "teams": out_teams,
        "items": out_items,
    };
    return doc;
}

impl load_plan(path: str) {
    doc = read_doc(path);
    problems = doc_problems(doc);
    if problems {
        count = "1 problem" if len(problems) == 1 else f"{len(problems)} problems";
        raise PlanError(
            f"{path} has {count}, the first: {problems[0]}. `planboard check` lists them all"
        );
    }
    build(doc);
}

impl save_plan(path: str) {
    write_doc(path, to_doc());
}

impl new_plan(path: str, project: str, start: str) {
    if os.path.exists(path) {
        raise PlanError(f"there is a plan at {path} already");
    }
    doc: dict[str, any] = {
        "project": project,
        "start": start,
        "holidays": [],
        "people": [],
        "teams": [],
        "items": [],
    };
    write_doc(path, doc);
}
