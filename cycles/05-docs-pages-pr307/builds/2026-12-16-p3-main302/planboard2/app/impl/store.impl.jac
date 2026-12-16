impl valid_date(text: any) -> bool {
    if not isinstance(text, str) {
        return False;
    }
    try {
        date.fromisoformat(text);
    } except ValueError {
        return False;
    }
    return len(text) == 10;
}

impl load(path: str) -> list[str] {
    clear_plan();
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init`");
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
        raise PlanError(f"{path} does not hold a plan: expected a JSON object");
    }
    doc: dict[str, any] = raw;
    problems: list[str] = [];
    project = doc.get("project", "");
    if not isinstance(project, str) or project == "" {
        problems.append("the plan has no project name");
        project = "";
    }
    start = doc.get("start", "");
    if not valid_date(start) {
        problems.append(f"the plan's start date {json.dumps(start)} is not a date (YYYY-MM-DD)");
        start = "";
    }
    holidays: list[str] = [];
    raw_holidays = doc.get("holidays", []);
    if isinstance(raw_holidays, list) {
        for h in raw_holidays {
            if valid_date(h) {
                holidays.append(h);
            } else {
                problems.append(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
            }
        }
    } else {
        problems.append("holidays is not a list");
    }
    root ++> Plan(project=project, start=start, holidays=holidays);
    raw_people = doc.get("people", []);
    if not isinstance(raw_people, list) {
        problems.append("people is not a list");
        raw_people = [];
    }
    for p in raw_people {
        pname: any = p.get("name") if isinstance(p, dict) else p;
        if not isinstance(pname, str) or pname == "" {
            problems.append(f"a person with no name: {json.dumps(p)}");
        } elif find_person(pname) is not None {
            problems.append(f"person {pname} is listed twice");
        } else {
            root ++> Person(name=pname);
        }
    }
    raw_teams = doc.get("teams", []);
    if not isinstance(raw_teams, list) {
        problems.append("teams is not a list");
        raw_teams = [];
    }
    for t in raw_teams {
        tname: any = t.get("name") if isinstance(t, dict) else None;
        if not isinstance(tname, str) or tname == "" {
            problems.append(f"a team with no name: {json.dumps(t)}");
            continue;
        }
        if find_team(tname) is not None {
            problems.append(f"team {tname} is listed twice");
            continue;
        }
        team = root ++> Team(name=tname);
        members = t.get("members", []);
        if not isinstance(members, list) {
            problems.append(f"team {tname}: members is not a list");
            continue;
        }
        for m in members {
            who = find_person(m) if isinstance(m, str) else None;
            if who is None {
                problems.append(f"team {tname}: member {json.dumps(m)} does not exist");
            } elif who not in [team ->:Member:->] {
                team +>:Member:+> who;
            }
        }
    }
    raw_items = doc.get("items", []);
    if not isinstance(raw_items, list) {
        problems.append("items is not a list");
        raw_items = [];
    }
    kept: list[tuple[Item, dict[str, any]]] = [];
    for r in raw_items {
        if not isinstance(r, dict) {
            problems.append(f"an item that is not an object: {json.dumps(r)}");
            continue;
        }
        rec: dict[str, any] = r;
        iname = rec.get("name");
        if not isinstance(iname, str) or iname == "" {
            problems.append(f"an item with no name: {json.dumps(r)}");
            continue;
        }
        if find_item(iname) is not None {
            problems.append(f"item {iname} is listed twice");
            continue;
        }
        kind = rec.get("kind");
        title = rec.get("title", "");
        if not isinstance(title, str) {
            title = "";
        }
        done = rec.get("done", False) == True;
        has_people = rec.get("lead") is not None or len(rec.get("helpers", []) or []) > 0;
        if kind == "task" {
            est = rec.get("estimate");
            if not isinstance(est, int) or isinstance(est, bool) or est < 0 {
                problems.append(
                    f"task {iname} has no estimate in working days (a whole number, 0 or more)"
                );
                est = 0;
            }
            if rec.get("approver") is not None {
                problems.append(f"task {iname} has an approver: only approvals have one");
            }
            root ++> Task(name=iname, title=title, done=done, estimate=est);
        } elif kind == "approval" {
            if rec.get("estimate") is not None {
                problems.append(
                    f"approval {iname} has an estimate: an approval always takes 1 working day"
                );
            }
            if rec.get("approver") is None {
                problems.append(f"approval {iname} has no approver");
            }
            if has_people {
                problems.append(
                    f"approval {iname} has a lead or helpers: an approval has only its approver"
                );
            }
            root ++> Approval(name=iname, title=title, done=done);
        } elif kind == "milestone" {
            if has_people or rec.get("approver") is not None {
                problems.append(
                    f"milestone {iname} has people on it: a milestone has nobody assigned"
                );
            }
            if rec.get("estimate") is not None {
                problems.append(f"milestone {iname} has an estimate: a milestone takes no time");
            }
            if done {
                problems.append(
                    f"milestone {iname} is marked done by hand: a milestone is done when "
                    f"everything it waits for is",
                );
            }
            root ++> Milestone(name=iname, title=title);
        } else {
            problems.append(
                f"item {iname} has kind {json.dumps(kind)}: expected task, approval or milestone"
            );
            continue;
        }
        kept.append((item_named(iname), rec));
    }
    for (i, rec) in kept {
        if isinstance(i, Task) {
            lead = rec.get("lead");
            if lead is not None {
                who = find_person(lead) if isinstance(lead, str) else None;
                if who is None {
                    problems.append(f"task {i.name}: lead {json.dumps(lead)} does not exist");
                } else {
                    who +>:Leads:+> i;
                }
            }
            helpers = rec.get("helpers", []) or [];
            if not isinstance(helpers, list) {
                problems.append(f"task {i.name}: helpers is not a list");
                helpers = [];
            }
            for h in helpers {
                who = find_person(h) if isinstance(h, str) else None;
                if who is None {
                    problems.append(f"task {i.name}: helper {json.dumps(h)} does not exist");
                } elif who not in [i <-:Helps:<-] {
                    who +>:Helps:+> i;
                }
            }
        }
        if isinstance(i, Approval) {
            appr = rec.get("approver");
            if appr is not None {
                who = find_person(appr) if isinstance(appr, str) else None;
                if who is None {
                    problems.append(
                        f"approval {i.name}: approver {json.dumps(appr)} does not exist"
                    );
                } else {
                    who +>:Approves:+> i;
                }
            }
        }
        waits = rec.get("waits_for", []) or [];
        if not isinstance(waits, list) {
            problems.append(f"item {i.name}: waits_for is not a list");
            waits = [];
        }
        for w in waits {
            wd: dict[str, any] = w if isinstance(w, dict) else {"item": w};
            target = wd.get("item");
            other = find_item(target) if isinstance(target, str) else None;
            if other is None {
                problems.append(
                    f"item {i.name} waits for {json.dumps(target)}, which does not exist"
                );
                continue;
            }
            gap = wd.get("gap", 0);
            if not isinstance(gap, int) or isinstance(gap, bool) or gap < 0 {
                problems.append(
                    f"item {i.name}: the gap after {other.name} is not a whole number of working "
                    f"days",
                );
                gap = 0;
            }
            reason = wd.get("reason", "");
            if not isinstance(reason, str) {
                reason = "";
            }
            i +>:Waits(gap=gap, reason=reason):+> other;
        }
    }
    return problems;
}

impl save(path: str) {
    p = the_plan();
    doc: dict[str, any] = {
        "project": p.project,
        "start": p.start,
        "holidays": sorted(p.holidays),
        "people": [{"name": x.name} for x in all_people()],
        "teams": [
            {"name": t.name, "members": [m.name for m in [t ->:Member:->]]}
            for t in all_teams()
        ],
        "items": [item_dict(i) for i in all_items()],
    };
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        f.write(json.dumps(doc, indent=2) + "\n");
    }
    os.replace(tmp, path);
}

impl item_dict(i: Item) -> dict[str, any] {
    d: dict[str, any] = {"name": i.name, "kind": i.kind()};
    if i.title {
        d["title"] = i.title;
    }
    if isinstance(i, Task) {
        d["estimate"] = i.estimate;
        lead = lead_of(i);
        if lead is not None {
            d["lead"] = lead.name;
        }
        d["helpers"] = [h.name for h in helpers_of(i)];
    }
    if isinstance(i, Approval) {
        appr = approver_of(i);
        d["approver"] = appr.name if appr is not None else None;
    }
    if not isinstance(i, Milestone) {
        d["done"] = i.done;
    }
    d["waits_for"] = [
        {
            "item": [e -->][0].name if isinstance([e -->][0], Item) else "",
            "gap": e.gap,
            "reason": e.reason,
        }
        for e in [edge i ->:Waits:->]
    ];
    return d;
}

impl start_plan(path: str, project: str, start: str) {
    clear_plan();
    root ++> Plan(project=project, start=start);
    save(path);
}

impl the_plan -> Plan {
    found = [root --> [?:Plan]];
    if not found {
        raise PlanError("the plan file has no plan in it");
    }
    return found[0];
}

impl all_items -> list[Item] {
    return [root --> [?:Item]];
}

impl all_people -> list[Person] {
    return [root --> [?:Person]];
}

impl all_teams -> list[Team] {
    return [root --> [?:Team]];
}

impl find_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    return found[0] if found else None;
}

impl find_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    return found[0] if found else None;
}

impl find_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    return found[0] if found else None;
}

impl item_named(called: str) -> Item {
    i = find_item(called);
    if i is None {
        raise PlanError(f"there is no item called {called}");
    }
    return i;
}

impl person_named(called: str) -> Person {
    p = find_person(called);
    if p is None {
        raise PlanError(f"there is no person called {called}");
    }
    return p;
}

impl team_named(called: str) -> Team {
    t = find_team(called);
    if t is None {
        raise PlanError(f"there is no team called {called}");
    }
    return t;
}

impl lead_of(i: Item) -> Person | None {
    found = [i <-:Leads:<-];
    return found[0] if found else None;
}

impl helpers_of(i: Item) -> list[Person] {
    return [i <-:Helps:<-];
}

impl approver_of(i: Item) -> Person | None {
    found = [i <-:Approves:<-];
    return found[0] if found else None;
}

impl people_on(i: Item) -> list[tuple[Person, str]] {
    out: list[tuple[Person, str]] = [];
    lead = lead_of(i);
    if lead is not None {
        out.append((lead, "lead"));
    }
    for h in helpers_of(i) {
        out.append((h, "helper"));
    }
    appr = approver_of(i);
    if appr is not None {
        out.append((appr, "approver"));
    }
    return out;
}

impl is_done(i: Item) -> bool {
    return done_within(i, set());
}

impl done_within(i: Item, open_path: set[str]) -> bool {
    if not isinstance(i, Milestone) {
        return i.done;
    }
    key = jid(i);
    if key in open_path {
        return False;
    }
    open_path.add(key);
    result = all(done_within(w, open_path) for w in [i ->:Waits:->]);
    open_path.discard(key);
    return result;
}

impl is_open(i: Item) -> bool {
    return not is_done(i);
}

impl clear_plan {
    for n in [root -->] {
        root del --> n;
    }
}
