impl is_date(text: any) -> bool {
    if not isinstance(text, str) {
        return False;
    }
    try {
        date.fromisoformat(text);
    } except ValueError {
        return False;
    }
    return True;
}

impl whole(v: any) -> int | None {
    if isinstance(v, bool) or not isinstance(v, int) {
        return None;
    }
    n: int = v;
    return n;
}

impl names_in(v: any, what: str, problems: list[Problem]) -> list[str] {
    out: list[str] = [];
    if v is None {
        return out;
    }
    if not isinstance(v, list) {
        flag(problems, f"{what} is not a list of names");
        return out;
    }
    for n in v as list[any] {
        if isinstance(n, str) and n.strip() {
            s: str = n;
            out.append(s);
        } else {
            flag(problems, f"{what} holds {json.dumps(n)}, which is not a name");
        }
    }
    return out;
}

impl fields_of(v: any) -> dict[str, any] | None {
    if isinstance(v, dict) {
        d: dict[str, any] = v;
        return d;
    }
    return None;
}

impl list_of(data: dict[str, any], key: str, problems: list[Problem]) -> list[any] {
    v = data.get(key);
    if v is None {
        return [];
    }
    if not isinstance(v, list) {
        flag(problems, f"'{key}' is not a list");
        return [];
    }
    return v as list[any];
}

impl read_plan_text(text: str, where: str) -> list[Problem] {
    clear_plan();
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{where} is not valid JSON: {e}");
    }
    top = fields_of(raw);
    if top is None {
        raise PlanError(f"{where} does not hold a plan: it should be a JSON object");
    }
    data: dict[str, any] = top;
    problems: list[Problem] = [];
    project = "";
    pv = data.get("project");
    if isinstance(pv, str) and pv.strip() {
        project = pv;
    } else {
        flag(problems, "the plan has no project name");
    }
    start = "";
    sv = data.get("start");
    if is_date(sv) {
        start = sv;
    } else {
        flag(problems, f"the plan's start date {json.dumps(sv)} is not a date like 2026-01-05");
    }
    holidays: list[str] = [];
    for h in list_of(data, "holidays", problems) {
        if is_date(h) {
            hs: str = h;
            holidays.append(hs);
        } else {
            flag(problems, f"holiday {json.dumps(h)} is not a date like 2026-01-05");
        }
    }
    root ++> Plan(project=project, start=start, holidays=holidays);
    for n in names_in(data.get("people"), "'people'", problems) {
        if find_person(n) is not None {
            flag(problems, f"person '{n}' is listed twice");
        } else {
            root ++> Person(name=n);
        }
    }
    for tv in list_of(data, "teams", problems) {
        tf = fields_of(tv);
        if tf is None {
            flag(problems, f"team {json.dumps(tv)} is not an object with a name and members");
            continue;
        }
        tn = tf.get("name");
        if not isinstance(tn, str) or not tn.strip() {
            flag(problems, f"a team has no name: {json.dumps(tv)}");
            continue;
        }
        tname: str = tn;
        if find_team(tname) is not None {
            flag(problems, f"team '{tname}' is listed twice");
            continue;
        }
        team = root ++> Team(name=tname);
        for m in names_in(tf.get("members"), f"team '{tname}' members", problems) {
            p = find_person(m);
            if p is None {
                flag(problems, f"team '{tname}' has member '{m}', who is not a person in the plan");
            } elif p not in [team ->:Member:->] {
                team +>:Member:+> p;
            }
        }
    }
    raw_items: list[tuple[Item, dict[str, any]]] = [];
    seq = 0;
    for iv in list_of(data, "items", problems) {
        f = fields_of(iv);
        if f is None {
            flag(problems, f"item {json.dumps(iv)} is not an object");
            continue;
        }
        nv = f.get("name");
        if not isinstance(nv, str) or not nv.strip() {
            flag(problems, f"an item has no name: {json.dumps(iv)}");
            continue;
        }
        name: str = nv;
        if find_item(name) is not None {
            flag(problems, f"item '{name}' is listed twice");
            continue;
        }
        kind = f.get("kind");
        dv = f.get("done", False);
        done = False;
        if isinstance(dv, bool) {
            done = dv;
        } else {
            flag(problems, f"item '{name}': 'done' should be true or false");
        }
        seq += 1;
        it: Item | None = None;
        if kind == "task" {
            est = whole(f.get("estimate"));
            if est is None or est < 1 {
                flag(
                    problems,
                    f"task '{name}' has no estimate: it needs a whole number of working days, 1 or "
                    f"more",
                );
                est = 1;
            }
            it = root ++> Task(name=name, seq=seq, done=done, estimate=est);
        } elif kind == "approval" {
            if f.get("estimate") is not None {
                flag(
                    problems,
                    f"approval '{name}' has an estimate: an approval always takes 1 working day",
                );
            }
            it = root ++> Approval(name=name, seq=seq, done=done);
        } elif kind == "milestone" {
            if f.get("estimate") is not None {
                flag(problems, f"milestone '{name}' has an estimate: a milestone takes no time");
            }
            if done {
                flag(
                    problems,
                    f"milestone '{name}' is marked done: a milestone is done when everything it "
                    f"waits for is done",
                );
            }
            it = root ++> Milestone(name=name, seq=seq);
        } else {
            flag(
                problems,
                f"item '{name}' has kind {json.dumps(kind)}: it should be task, approval or "
                f"milestone",
            );
        }
        if it is not None {
            raw_items.append((it, f));
        }
    }
    for (it, f) in raw_items {
        link_people(it, f, problems);
        link_waits(it, f, problems);
    }
    return problems;
}

impl link_people(it: Item, f: dict[str, any], problems: list[Problem]) {
    label = f"{it.kind()} '{it.name}'";
    lv = f.get("lead");
    helpers = names_in(f.get("helpers"), f"{label} helpers", problems);
    av = f.get("approver");
    if isinstance(it, Milestone) {
        who: list[str] = [];
        if lv is not None {
            who.append(f"lead '{lv}'" if isinstance(lv, str) else f"lead {json.dumps(lv)}");
        }
        for h in helpers {
            who.append(f"helper '{h}'");
        }
        if av is not None {
            who.append(f"approver '{av}'" if isinstance(av, str) else f"approver {json.dumps(av)}");
        }
        if who {
            flag(
                problems, f"{label} has people ({', '.join(who)}): a milestone has nobody assigned"
            );
        }
        return;
    }
    if isinstance(it, Approval) {
        if lv is not None or helpers {
            flag(
                problems,
                f"{label} has a lead or helpers: an approval has one approver and nobody else",
            );
        }
        if av is None {
            flag(problems, f"{label} has no approver", lossy=False);
        } elif not isinstance(av, str) {
            flag(problems, f"{label} has approver {json.dumps(av)}, which is not a name");
        } else {
            an: str = av;
            p = find_person(an);
            if p is None {
                flag(problems, f"{label} has approver '{an}', who is not a person in the plan");
            } else {
                p +>:Approves:+> it;
            }
        }
        return;
    }
    if av is not None {
        flag(problems, f"{label} has an approver: only an approval has one");
    }
    if lv is not None {
        if not isinstance(lv, str) {
            flag(problems, f"{label} has lead {json.dumps(lv)}, which is not a name");
        } else {
            ln: str = lv;
            p = find_person(ln);
            if p is None {
                flag(problems, f"{label} has lead '{ln}', who is not a person in the plan");
            } else {
                p +>:Leads:+> it;
            }
        }
    }
    for h in helpers {
        p = find_person(h);
        if p is None {
            flag(problems, f"{label} has helper '{h}', who is not a person in the plan");
        } elif p in [it <-:Leads:<-] {
            flag(problems, f"{label} has '{h}' as both lead and helper");
        } elif p not in [it <-:Helps:<-] {
            p +>:Helps:+> it;
        }
    }
}

impl link_waits(it: Item, f: dict[str, any], problems: list[Problem]) {
    label = f"{it.kind()} '{it.name}'";
    wv = f.get("waits");
    if wv is None {
        return;
    }
    if not isinstance(wv, list) {
        flag(problems, f"{label}: 'waits' is not a list");
        return;
    }
    for w in wv as list[any] {
        wf = fields_of(w);
        if wf is None {
            flag(problems, f"{label} has a wait {json.dumps(w)} that is not an object");
            continue;
        }
        on = wf.get("for");
        if not isinstance(on, str) {
            flag(problems, f"{label} has a wait with no item: {json.dumps(w)}");
            continue;
        }
        on_name: str = on;
        other = find_item(on_name);
        if other is None {
            flag(problems, f"{label} waits for '{on_name}', which is not an item in the plan");
            continue;
        }
        gap = 0;
        gv = wf.get("gap", 0);
        g = whole(gv);
        if g is None or g < 0 {
            flag(
                problems,
                f"{label} waits for '{on_name}' with gap {json.dumps(gv)}: a gap is a whole number "
                f"of working days, 0 or more",
            );
        } else {
            gap = g;
        }
        reason = "";
        rv = wf.get("reason", "");
        if isinstance(rv, str) {
            reason = rv;
        } elif rv is not None {
            flag(problems, f"{label} waits for '{on_name}' with a reason that is not text");
        }
        if other in [it ->:Waits:->] {
            flag(problems, f"{label} waits for '{on_name}' twice");
            continue;
        }
        it +>:Waits(gap=gap, reason=reason):+> other;
    }
}

impl load_plan(path: str) -> list[Problem] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    }
    text = "";
    try {
        with open(path, encoding="utf-8") as fh {
            text = fh.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    return read_plan_text(text, path);
}

impl plan_data -> dict[str, any] {
    plan = the_plan();
    teams: list[any] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [p.name for p in members_of(t)]});
    }
    items: list[any] = [];
    for it in all_items() {
        f: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            f["estimate"] = it.estimate;
        }
        if not isinstance(it, Milestone) {
            f["done"] = it.done;
        }
        lead = lead_of(it);
        if lead is not None {
            f["lead"] = lead.name;
        }
        helpers = helpers_of(it);
        if helpers {
            f["helpers"] = [p.name for p in helpers];
        }
        approver = approver_of(it);
        if approver is not None {
            f["approver"] = approver.name;
        }
        waits: list[any] = [];
        for l in waits_for(it) {
            w: dict[str, any] = {"for": l.other.name};
            if l.gap {
                w["gap"] = l.gap;
            }
            if l.reason {
                w["reason"] = l.reason;
            }
            waits.append(w);
        }
        if waits {
            f["waits"] = waits;
        }
        items.append(f);
    }
    return {
        "project": plan.project,
        "start": plan.start,
        "holidays": sorted(plan.holidays),
        "people": [p.name for p in all_people()],
        "teams": teams,
        "items": items,
    };
}

impl save_plan(path: str) {
    text = json.dumps(plan_data(), indent=2) + "\n";
    tmp = path + ".tmp";
    try {
        with open(tmp, "w", encoding="utf-8") as fh {
            fh.write(text);
        }
        os.replace(tmp, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl new_plan(project: str, start: str) {
    clear_plan();
    root ++> Plan(project=project, start=start);
}

impl flag(problems: list[Problem], text: str, lossy: bool = True) {
    problems.append(Problem(text=text, lossy=lossy));
}
