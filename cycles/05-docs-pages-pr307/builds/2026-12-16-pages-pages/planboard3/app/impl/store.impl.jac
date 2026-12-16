impl valid_name(called: str) -> bool {
    return re.match(NAME_RULE, called) is not None;
}

impl parse_date(text: str) -> date | None {
    if re.match("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", text) is None {
        return None;
    }
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl new_plan(called: str, start: str) {
    root ++> Project(name=called, start=start);
}

impl text_of(v: any) -> str | None {
    if isinstance(v, str) {
        return v;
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

impl names_in(v: any, where: str, problems: list[str]) -> list[str] {
    found: list[str] = [];
    if v is None {
        return found;
    }
    if not isinstance(v, list) {
        problems.append(f"{where}: should be a list of names");
        return found;
    }
    entries: list[any] = v;
    for x in entries {
        t = text_of(x);
        if t is None {
            problems.append(f"{where}: {json.dumps(x)} is not a name");
        } else {
            found.append(t);
        }
    }
    return found;
}

impl claim(called: str, what: str, taken: dict[str, str], problems: list[str]) -> bool {
    if not valid_name(called) {
        problems.append(
            f"{what} '{called}': a name is letters, digits, '_', '.' and '-', starting with a "
            f"letter or digit",
        );
        return False;
    }
    if called in taken {
        problems.append(f"{what} '{called}': the name is already used by a {taken[called]}");
        return False;
    }
    taken[called] = what;
    return True;
}

impl read_plan(path: str) -> list[str] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    }
    raw: any = None;
    try {
        with open(path) as fh {
            raw = json.loads(fh.read());
        }
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: it should be a JSON object");
    }
    data: dict[str, any] = raw;
    return build(data);
}

impl build(data: dict[str, any]) -> list[str] {
    problems: list[str] = [];
    known = {"project", "start", "holidays", "people", "teams", "items", "waits"};
    for k in data.keys() {
        if k not in known {
            problems.append(f"plan: unknown field '{k}'");
        }
    }
    pname = text_of(data.get("project"));
    if pname is None or pname == "" {
        problems.append("plan: 'project' should be the project's name");
        pname = "";
    }
    start = text_of(data.get("start"));
    if start is None or parse_date(start) is None {
        problems.append("plan: 'start' should be a date written YYYY-MM-DD");
        start = "";
    }
    proj = root ++> Project(name=pname, start=start);
    build_holidays(proj, data.get("holidays"), problems);
    taken: dict[str, str] = {};
    for p in names_in(data.get("people"), "people", problems) {
        if claim(p, "person", taken, problems) {
            root ++> Person(name=p);
        }
    }
    build_teams(data.get("teams"), taken, problems);
    build_items(data.get("items"), taken, problems);
    build_waits(data.get("waits"), problems);
    return problems;
}

impl build_holidays(proj: Project, v: any, problems: list[str]) {
    if v is None {
        return;
    }
    if not isinstance(v, list) {
        problems.append("holidays: should be a list");
        return;
    }
    entries: list[any] = v;
    for x in entries {
        if not isinstance(x, dict) {
            problems.append(f"holidays: {json.dumps(x)} should be an object with a date");
            continue;
        }
        h: dict[str, any] = x;
        d = text_of(h.get("date"));
        if d is None or parse_date(d) is None {
            problems.append(f"holidays: {json.dumps(x)} has no date written YYYY-MM-DD");
            continue;
        }
        label = text_of(h.get("name"));
        proj.holidays[d] = label if label is not None else "";
    }
}

impl build_teams(v: any, taken: dict[str, str], problems: list[str]) {
    if v is None {
        return;
    }
    if not isinstance(v, list) {
        problems.append("teams: should be a list");
        return;
    }
    entries: list[any] = v;
    for x in entries {
        if not isinstance(x, dict) {
            problems.append(f"teams: {json.dumps(x)} should be an object with a name");
            continue;
        }
        t: dict[str, any] = x;
        called = text_of(t.get("name"));
        if called is None {
            problems.append(f"teams: {json.dumps(x)} has no name");
            continue;
        }
        if not claim(called, "team", taken, problems) {
            continue;
        }
        tm = root ++> Team(name=called);
        for m in names_in(t.get("members"), f"team '{called}'", problems) {
            who = find_person(m);
            if who is None {
                problems.append(f"team '{called}': member '{m}' does not exist");
            } elif who in [tm ->:Member:->] {
                problems.append(f"team '{called}': member '{m}' is listed twice");
            } else {
                tm +>:Member:+> who;
            }
        }
    }
}

impl build_items(v: any, taken: dict[str, str], problems: list[str]) {
    if v is None {
        return;
    }
    if not isinstance(v, list) {
        problems.append("items: should be a list");
        return;
    }
    entries: list[any] = v;
    for x in entries {
        if not isinstance(x, dict) {
            problems.append(f"items: {json.dumps(x)} should be an object with a name and a kind");
            continue;
        }
        build_item(x, taken, problems);
    }
}

impl build_item(x: dict[str, any], taken: dict[str, str], problems: list[str]) {
    called = text_of(x.get("name"));
    if called is None {
        problems.append(f"items: {json.dumps(x)} has no name");
        return;
    }
    kind = text_of(x.get("kind"));
    if kind not in ["task", "approval", "milestone"] {
        problems.append(f"item '{called}': kind should be task, approval or milestone");
        return;
    }
    if not claim(called, kind, taken, problems) {
        return;
    }
    where = f"{kind} '{called}'";
    allowed = {"name", "kind", "title", "done", "estimate", "lead", "helpers", "approver"};
    for k in x.keys() {
        if k not in allowed {
            problems.append(f"{where}: unknown field '{k}'");
        }
    }
    title = text_of(x.get("title"));
    if x.get("title") is not None and title is None {
        problems.append(f"{where}: title should be text");
    }
    done_v = x.get("done");
    done = False;
    if done_v is not None {
        if isinstance(done_v, bool) {
            flag: bool = done_v;
            done = flag;
        } else {
            problems.append(f"{where}: done should be true or false");
        }
    }
    est = x.get("estimate");
    lead = x.get("lead");
    helpers = x.get("helpers");
    approver = x.get("approver");
    has_helpers = helpers is not None and not (isinstance(helpers, list) and len(helpers) == 0);
    t = title if title is not None else "";
    if kind == "task" {
        n = count_of(est);
        if est is None {
            problems.append(f"{where}: has no estimate");
        } elif n is None or n < 1 {
            problems.append(
                f"{where}: estimate should be a whole number of working days, 1 or more"
            );
        }
        if approver is not None {
            problems.append(f"{where}: a task has no approver; give it a lead instead");
        }
        tk = root ++> Task(
            name=called, title=t, done=done, estimate=n if n is not None and n > 0 else 1
        );
        if lead is not None {
            ln = text_of(lead);
            lp = find_person(ln) if ln is not None else None;
            if lp is None {
                problems.append(f"{where}: lead {json.dumps(lead)} does not exist");
            } else {
                lp +>:Works(role="lead"):+> tk;
            }
        }
        for h in names_in(helpers, f"{where} helpers", problems) {
            hp = find_person(h);
            if hp is None {
                problems.append(f"{where}: helper '{h}' does not exist");
            } elif tk in [hp ->:Works:->] {
                problems.append(f"{where}: '{h}' is on it twice");
            } else {
                hp +>:Works(role="helper"):+> tk;
            }
        }
    } elif kind == "approval" {
        if est is not None {
            problems.append(f"{where}: an approval always takes 1 working day and has no estimate");
        }
        if lead is not None or has_helpers {
            problems.append(f"{where}: an approval has one approver and no lead or helpers");
        }
        ap = root ++> Approval(name=called, title=t, done=done);
        if approver is None {
            problems.append(f"{where}: has no approver");
        } else {
            an = text_of(approver);
            pp = find_person(an) if an is not None else None;
            if pp is None {
                problems.append(f"{where}: approver {json.dumps(approver)} does not exist");
            } else {
                pp +>:Approves:+> ap;
            }
        }
    } else {
        if est is not None {
            problems.append(f"{where}: a milestone takes no time and has no estimate");
        }
        if lead is not None or has_helpers or approver is not None {
            problems.append(f"{where}: a milestone has nobody assigned");
        }
        if done {
            problems.append(
                f"{where}: a milestone is never marked done; it is done when everything it waits "
                f"for is",
            );
        }
        root ++> Milestone(name=called, title=t);
    }
}

impl build_waits(v: any, problems: list[str]) {
    if v is None {
        return;
    }
    if not isinstance(v, list) {
        problems.append("waits: should be a list");
        return;
    }
    entries: list[any] = v;
    for x in entries {
        if not isinstance(x, dict) {
            problems.append(
                f"waits: {json.dumps(x)} should be an object with an item and what it waits on"
            );
            continue;
        }
        w: dict[str, any] = x;
        a = text_of(w.get("item"));
        b = text_of(w.get("on"));
        if a is None or b is None {
            problems.append(
                f"waits: {json.dumps(x)} should name an 'item' and the item it waits 'on'"
            );
            continue;
        }
        ai = find_item(a);
        bi = find_item(b);
        if ai is None {
            problems.append(f"waits: '{a}' waits for '{b}', and there is no item '{a}'");
        }
        if bi is None {
            problems.append(f"waits: '{a}' waits for '{b}', and there is no item '{b}'");
        }
        gap = 0;
        if w.get("gap") is not None {
            g = count_of(w.get("gap"));
            if g is None or g < 0 {
                problems.append(
                    f"waits: '{a}' waits for '{b}' with a gap that is not a whole number of days, "
                    f"0 or more",
                );
            } else {
                gap = g;
            }
        }
        reason = text_of(w.get("reason"));
        if w.get("reason") is not None and reason is None {
            problems.append(f"waits: '{a}' waits for '{b}' with a reason that is not text");
        }
        if ai is not None and bi is not None {
            if bi in [ai ->:Waits:->] {
                problems.append(f"waits: '{a}' waits for '{b}' twice");
            } else {
                ai +>:Waits(gap=gap, reason=reason if reason is not None else ""):+> bi;
            }
        }
    }
}

impl plan_data -> dict[str, any] {
    proj = project();
    hol: list[any] = [];
    for d in sorted(proj.holidays.keys()) {
        h: dict[str, any] = {"date": d};
        if proj.holidays[d] {
            h["name"] = proj.holidays[d];
        }
        hol.append(h);
    }
    teams: list[any] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [p.name for p in [t ->:Member:->]]});
    }
    items: list[any] = [];
    waits: list[any] = [];
    for it in all_items() {
        rec: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if it.title {
            rec["title"] = it.title;
        }
        if isinstance(it, Task) {
            rec["estimate"] = it.estimate;
            ld = lead_of(it);
            if ld is not None {
                rec["lead"] = ld.name;
            }
            hs = helpers_of(it);
            if hs {
                rec["helpers"] = [h.name for h in hs];
            }
        }
        ap = approver_of(it);
        if ap is not None {
            rec["approver"] = ap.name;
        }
        if not isinstance(it, Milestone) {
            rec["done"] = it.done;
        }
        items.append(rec);
        for link in waits_for(it) {
            w: dict[str, any] = {"item": it.name, "on": link.other.name};
            if link.gap {
                w["gap"] = link.gap;
            }
            if link.reason {
                w["reason"] = link.reason;
            }
            waits.append(w);
        }
    }
    return {
        "project": proj.name,
        "start": proj.start,
        "holidays": hol,
        "people": [p.name for p in all_people()],
        "teams": teams,
        "items": items,
        "waits": waits,
    };
}

impl save_plan(path: str) {
    text = json.dumps(plan_data(), indent=2) + "\n";
    tmp = path + ".tmp";
    with open(tmp, "w") as fh {
        fh.write(text);
    }
    os.replace(tmp, path);
}

impl clear_plan {
    for n in [root -->] {
        root del --> n;
    }
}
