impl load_plan(path: str) -> list[str] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with planboard init");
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
        raise PlanError(f"{path} does not hold a plan: its top level is not an object");
    }
    doc: dict[str, any] = raw;
    return build_graph(doc);
}

impl build_graph(doc: dict[str, any]) -> list[str] {
    clear_plan();
    problems: list[str] = [];
    read_project(doc, problems);
    read_people(doc, problems);
    read_teams(doc, problems);
    entries = read_items(doc, problems);
    for rec in entries {
        link_item(rec, problems);
    }
    return problems;
}

impl text_of(v: any) -> str | None {
    if isinstance(v, str) {
        s: str = v;
        return s;
    }
    return None;
}

impl count_of(v: any) -> int | None {
    if isinstance(v, bool) {
        return None;
    }
    if isinstance(v, int) {
        n: int = v;
        return n;
    }
    return None;
}

impl list_of(doc: dict[str, any], key: str, where: str, problems: list[str]) -> list[any] {
    v: any = doc.get(key);
    if v is None {
        return [];
    }
    if not isinstance(v, list) {
        problems.append(f"{where}: '{key}' is not a list");
        return [];
    }
    out: list[any] = v;
    return out;
}

impl names_in(doc: dict[str, any], key: str, where: str, problems: list[str]) -> list[str] {
    out: list[str] = [];
    for v in list_of(doc, key, where, problems) {
        s = text_of(v);
        if s is None {
            problems.append(f"{where}: '{key}' holds something that is not a name");
        } else {
            out.append(s);
        }
    }
    return out;
}

impl read_project(doc: dict[str, any], problems: list[str]) {
    called = text_of(doc.get("project"));
    if called is None or not called.strip() {
        problems.append("the plan has no project name");
        called = "";
    }
    start = text_of(doc.get("start"));
    if start is None {
        problems.append("the plan has no start date");
        start = "";
    } else {
        try {
            date.fromisoformat(start);
        } except ValueError {
            problems.append(f"the start date '{start}' is not a date (YYYY-MM-DD)");
        }
    }
    p = root ++> Project(name=called, start=start);
    for h in names_in(doc, "holidays", "holidays", problems) {
        try {
            d = date.fromisoformat(h).isoformat();
            if d not in p.holidays {
                p.holidays.append(d);
            }
        } except ValueError {
            problems.append(f"holidays: '{h}' is not a date (YYYY-MM-DD)");
        }
    }
    p.holidays.sort();
}

impl read_people(doc: dict[str, any], problems: list[str]) {
    for called in names_in(doc, "people", "people", problems) {
        if not called.strip() {
            problems.append("people: a person has an empty name");
        } elif person_named(called) is not None {
            problems.append(f"people: '{called}' is listed twice");
        } else {
            root ++> Person(name=called);
        }
    }
}

impl read_teams(doc: dict[str, any], problems: list[str]) {
    for v in list_of(doc, "teams", "teams", problems) {
        if not isinstance(v, dict) {
            problems.append("teams: a team is not an object");
            continue;
        }
        rec: dict[str, any] = v;
        called = text_of(rec.get("name"));
        if called is None or not called.strip() {
            problems.append("teams: a team has no name");
            continue;
        }
        where = f"team '{called}'";
        if team_named(called) is not None {
            problems.append(f"teams: '{called}' is listed twice");
            continue;
        }
        t = root ++> Team(name=called);
        for m in names_in(rec, "members", where, problems) {
            who = person_named(m);
            if who is None {
                problems.append(f"{where}: member '{m}' is no person in the plan");
            } elif t in teams_of(who) {
                problems.append(f"{where}: '{m}' is listed twice");
            } else {
                who +>:MemberOf:+> t;
            }
        }
    }
}

impl read_items(doc: dict[str, any], problems: list[str]) -> list[Loaded] {
    out: list[Loaded] = [];
    for v in list_of(doc, "items", "items", problems) {
        if not isinstance(v, dict) {
            problems.append("items: an item is not an object");
            continue;
        }
        rec: dict[str, any] = v;
        called = text_of(rec.get("name"));
        if called is None or not called.strip() {
            problems.append("items: an item has no name");
            continue;
        }
        if item_named(called) is not None {
            problems.append(f"items: '{called}' is listed twice");
            continue;
        }
        made = make_item(called, rec, problems);
        if made is not None {
            out.append(Loaded(it=made, doc=rec));
        }
    }
    return out;
}

impl has_key(rec: dict[str, any], key: str) -> bool {
    if key not in rec {
        return False;
    }
    v: any = rec[key];
    if v is None {
        return False;
    }
    if isinstance(v, list) {
        xs: list[any] = v;
        return len(xs) > 0;
    }
    return True;
}

impl make_item(called: str, rec: dict[str, any], problems: list[str]) -> Item | None {
    where = f"item '{called}'";
    kind = text_of(rec.get("kind"));
    done_v: any = rec.get("done", False);
    done = False;
    if isinstance(done_v, bool) {
        b: bool = done_v;
        done = b;
    } else {
        problems.append(f"{where}: 'done' is neither true nor false");
    }
    if kind == "task" {
        est = count_of(rec.get("estimate"));
        if est is None {
            problems.append(f"{where}: a task needs an estimate in working days");
            est = 1;
        } elif est < 1 {
            problems.append(f"{where}: its estimate {est} is not 1 or more working days");
            est = 1;
        }
        if has_key(rec, "approver") {
            problems.append(f"{where}: a task has no approver; give it a lead instead");
        }
        return root ++> Task(name=called, estimate=est, done=done);
    }
    if kind == "approval" {
        if has_key(rec, "estimate") {
            problems.append(f"{where}: an approval always takes 1 working day and has no estimate");
        }
        if not has_key(rec, "approver") {
            problems.append(f"{where}: an approval needs exactly one approver, and has none");
        }
        if has_key(rec, "lead") or has_key(rec, "helpers") {
            problems.append(f"{where}: an approval has an approver, not a lead or helpers");
        }
        return root ++> Approval(name=called, done=done);
    }
    if kind == "milestone" {
        if has_key(rec, "estimate") {
            problems.append(f"{where}: a milestone takes no time and has no estimate");
        }
        for key in ["lead", "helpers", "approver"] {
            if has_key(rec, key) {
                problems.append(
                    f"{where}: a milestone has nobody assigned, but it has a {key.rstrip('s')}"
                );
            }
        }
        if done {
            problems.append(f"{where}: a milestone cannot be marked done by hand");
        }
        return root ++> Milestone(name=called);
    }
    if kind is None {
        problems.append(f"{where}: it has no kind (task, approval or milestone)");
    } else {
        problems.append(f"{where}: '{kind}' is no kind of item (task, approval or milestone)");
    }
    return None;
}

impl link_item(rec: Loaded, problems: list[str]) {
    it = rec.it;
    doc = rec.doc;
    where = f"item '{it.name}'";
    if isinstance(it, Task) {
        lead = doc.get("lead");
        if lead is not None {
            s = text_of(lead);
            who = person_named(s) if s is not None else None;
            if who is None {
                problems.append(f"{where}: its lead '{lead}' is no person in the plan");
            } else {
                who +>:Leads:+> it;
            }
        }
        for h in names_in(doc, "helpers", where, problems) {
            helper = person_named(h);
            if helper is None {
                problems.append(f"{where}: its helper '{h}' is no person in the plan");
            } elif helper is lead_of(it) or helper in helpers_of(it) {
                problems.append(f"{where}: '{h}' is on it twice");
            } else {
                helper +>:Helps:+> it;
            }
        }
    }
    if isinstance(it, Approval) {
        approver = doc.get("approver");
        if approver is not None {
            s = text_of(approver);
            who = person_named(s) if s is not None else None;
            if who is None {
                problems.append(f"{where}: its approver '{approver}' is no person in the plan");
            } else {
                who +>:Approves:+> it;
            }
        }
    }
    for v in list_of(doc, "waits_for", where, problems) {
        if not isinstance(v, dict) {
            problems.append(f"{where}: an rec of 'waits_for' is not an object");
            continue;
        }
        w: dict[str, any] = v;
        target_name = text_of(w.get("item"));
        if target_name is None {
            problems.append(f"{where}: an rec of 'waits_for' names no item");
            continue;
        }
        target = item_named(target_name);
        if target is None {
            problems.append(f"{where}: it waits for '{target_name}', which is no item in the plan");
            continue;
        }
        gap = count_of(w.get("gap", 0));
        if gap is None or gap < 0 {
            problems.append(
                f"{where}: its gap after '{target_name}' is not 0 or more working days"
            );
            gap = 0;
        }
        reason = text_of(w.get("reason", "")) or "";
        if [edge it ->:WaitsFor:-> target] {
            problems.append(f"{where}: it waits for '{target_name}' twice");
            continue;
        }
        it +>:WaitsFor(gap=gap, reason=reason):+> target;
    }
}

impl plan_doc -> dict[str, any] {
    p = project();
    doc: dict[str, any] = {"project": p.name, "start": p.start, "holidays": list(p.holidays)};
    doc["people"] = [who.name for who in people()];
    team_docs: list[dict[str, any]] = [];
    for t in teams() {
        team_docs.append({"name": t.name, "members": [m.name for m in members_of(t)]});
    }
    doc["teams"] = team_docs;
    item_docs: list[dict[str, any]] = [];
    for it in items() {
        d: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if isinstance(it, Task) {
            d["estimate"] = it.estimate;
            lead = lead_of(it);
            if lead is not None {
                d["lead"] = lead.name;
            }
            helpers = [h.name for h in helpers_of(it)];
            if helpers {
                d["helpers"] = helpers;
            }
        }
        if isinstance(it, Approval) {
            approver = approver_of(it);
            if approver is not None {
                d["approver"] = approver.name;
            }
        }
        if not isinstance(it, Milestone) {
            d["done"] = it.done;
        }
        waits: list[dict[str, any]] = [];
        for w in waits_of(it) {
            wd: dict[str, any] = {"item": w.other.name};
            if w.gap {
                wd["gap"] = w.gap;
            }
            if w.reason {
                wd["reason"] = w.reason;
            }
            waits.append(wd);
        }
        d["waits_for"] = waits;
        item_docs.append(d);
    }
    doc["items"] = item_docs;
    return doc;
}

impl save_plan(path: str) {
    text = json.dumps(plan_doc(), indent=2) + "\n";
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
