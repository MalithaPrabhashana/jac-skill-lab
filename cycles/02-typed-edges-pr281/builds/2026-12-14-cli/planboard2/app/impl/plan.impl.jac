impl kind_of(it: Item) -> str {
    if isinstance(it, Task) {
        return "task";
    }
    if isinstance(it, Approval) {
        return "approval";
    }
    return "milestone";
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("there is no plan: start one with `planboard init NAME --start DATE`");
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

impl nearby(called: str, names: list[str]) -> str {
    close = difflib.get_close_matches(called, names, n=1);
    if close {
        return f" (did you mean \"{close[0]}\"?)";
    }
    return "";
}

impl item_named(called: str) -> Item {
    it = find_item(called);
    if it is None {
        raise PlanError(
            f"there is no item named \"{called}\"" + nearby(called, [i.name for i in all_items()])
        );
    }
    return it;
}

impl person_named(called: str) -> Person {
    p = find_person(called);
    if p is None {
        raise PlanError(
            f"there is no person named \"{called}\""
                + nearby(called, [x.name for x in all_people()]),
        );
    }
    return p;
}

impl team_named(called: str) -> Team {
    t = find_team(called);
    if t is None {
        raise PlanError(
            f"there is no team named \"{called}\"" + nearby(called, [x.name for x in all_teams()])
        );
    }
    return t;
}

impl check_name(called: str, what: str) {
    if not called.strip() {
        raise PlanError(f"a {what} needs a name");
    }
    if called != called.strip() or "\n" in called {
        raise PlanError(f"a {what}'s name cannot start or end with spaces or hold a line break");
    }
}

impl parse_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"\"{text}\" is not a date: write it as YYYY-MM-DD");
    }
}

impl is_done(it: Item) -> bool {
    return done_within(it, set());
}

impl done_within(it: Item, seen: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    key = jid(it);
    if key in seen {
        return False;
    }
    seen.add(key);
    finished = True;
    for before in [it ->:WaitsFor:->] {
        if not done_within(before, seen) {
            finished = False;
            break;
        }
    }
    seen.remove(key);
    return finished;
}

impl people_on(it: Item, role: str) -> list[Person] {
    out: list[Person] = [];
    for a in [edge it <-:Assigned:<-] {
        if a.role == role {
            out.extend([a <--]);
        }
    }
    return out;
}

impl lead_of(it: Item) -> Person | None {
    leads = people_on(it, "lead");
    return leads[0] if leads else None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        approvers = people_on(it, "approver");
        return approvers[0] if approvers else None;
    }
    if isinstance(it, Task) {
        return lead_of(it);
    }
    return None;
}

impl waits_on(it: Item) -> list[WaitsFor] {
    return [edge it ->:WaitsFor:->];
}

impl waited_by(it: Item) -> list[WaitsFor] {
    return [edge it <-:WaitsFor:<-];
}

impl teams_of(p: Person) -> list[Team] {
    return [p ->:MemberOf:->];
}

impl members_of(t: Team) -> list[Person] {
    return [t <-:MemberOf:<-];
}

impl roles_of(p: Person) -> list[Assigned] {
    return [edge p ->:Assigned:->];
}

impl clear_plan {
    for n in [root -->] {
        del n;
    }
}

impl start_plan(name: str, start: str) {
    check_name(name, "project");
    parse_date(start);
    clear_plan();
    root ++> Project(name=name, start=start);
}

impl add_person(called: str) -> Person {
    check_name(called, "person");
    if find_person(called) is not None {
        raise PlanError(f"there is already a person named \"{called}\"");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_name(called, "team");
    if find_team(called) is not None {
        raise PlanError(f"there is already a team named \"{called}\"");
    }
    return root ++> Team(name=called);
}

impl join_team(who: str, team: str) -> bool {
    p = person_named(who);
    t = team_named(team);
    if t in teams_of(p) {
        return False;
    }
    p +>:MemberOf:+> t;
    return True;
}

impl add_task(called: str, estimate: int, title: str = "") -> Task {
    check_name(called, "item");
    if find_item(called) is not None {
        raise PlanError(f"there is already an item named \"{called}\"");
    }
    if estimate < 1 {
        raise PlanError("a task's estimate is a whole number of working days, at least 1");
    }
    return root ++> Task(name=called, title=title, estimate=estimate);
}

impl add_approval(called: str, approver: str, title: str = "") -> Approval {
    check_name(called, "item");
    if find_item(called) is not None {
        raise PlanError(f"there is already an item named \"{called}\"");
    }
    p = person_named(approver);
    a = root ++> Approval(name=called, title=title);
    p +>:Assigned(role="approver"):+> a;
    return a;
}

impl add_milestone(called: str, title: str = "") -> Milestone {
    check_name(called, "item");
    if find_item(called) is not None {
        raise PlanError(f"there is already an item named \"{called}\"");
    }
    return root ++> Milestone(name=called, title=title);
}

impl add_holiday(day: str) -> bool {
    d = parse_date(day).isoformat();
    pr = project();
    if d in pr.holidays {
        return False;
    }
    pr.holidays.append(d);
    pr.holidays.sort();
    return True;
}

impl mark_done(called: str) -> bool {
    it = item_named(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"\"{called}\" is a milestone: it is done as soon as everything it waits for is done"
        );
    }
    if it.done {
        return False;
    }
    it.done = True;
    return True;
}

impl assign(called: str, who: str, role: str) -> str {
    it = item_named(called);
    p = person_named(who);
    if isinstance(it, Milestone) {
        raise PlanError(f"\"{called}\" is a milestone: nobody is assigned to a milestone");
    }
    mine = [a for a in [edge it <-:Assigned:<-] if [a <--][0] == p];
    held = [a.role for a in mine];
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(
                f"\"{called}\" is an approval: it has one approver and no lead or helpers; use "
                f"--as approver",
            );
        }
        if "approver" in held {
            return f"{who} already approves {called}";
        }
        for other in people_on(it, "approver") {
            other del --> it;
        }
        p +>:Assigned(role="approver"):+> it;
        return f"{who} now approves {called}";
    }
    if role == "approver" {
        raise PlanError(f"\"{called}\" is a task: a task has a lead and helpers, not an approver");
    }
    if role == "lead" {
        if "lead" in held {
            return f"{who} already leads {called}";
        }
        current = lead_of(it);
        if current is not None {
            raise PlanError(
                f"\"{called}\" already has a lead, {current.name}: a task has one lead at most "
                    + f"(`planboard unassign {called} {current.name}` first)",
            );
        }
        p del --> it;
        p +>:Assigned(role="lead"):+> it;
        if "helper" in held {
            return f"{who} now leads {called} (was a helper)";
        }
        return f"{who} now leads {called}";
    }
    if "lead" in held {
        raise PlanError(f"{who} leads \"{called}\" already, and cannot also be a helper on it");
    }
    if "helper" in held {
        return f"{who} already helps on {called}";
    }
    p +>:Assigned(role="helper"):+> it;
    return f"{who} now helps on {called}";
}

impl unassign(called: str, who: str) {
    it = item_named(called);
    p = person_named(who);
    if p not in [it <-:Assigned:<-] {
        raise PlanError(f"{who} is not on \"{called}\"");
    }
    p del --> it;
}

impl add_wait(called: str, on: str, gap: int = 0, reason: str = "") -> bool {
    it = item_named(called);
    other = item_named(on);
    if gap < 0 {
        raise PlanError("a gap is a whole number of working days, 0 or more");
    }
    if it == other {
        raise PlanError(
            f"that would make a loop: {called} -> {called} (an item cannot wait for itself)"
        );
    }
    for w in waits_on(it) {
        if [w -->][0] == other {
            w.gap = gap;
            w.reason = reason;
            return False;
        }
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> other;
    return True;
}

impl remove_wait(called: str, on: str) {
    it = item_named(called);
    other = item_named(on);
    if other not in [it ->:WaitsFor:->] {
        raise PlanError(f"\"{called}\" does not wait for \"{on}\"");
    }
    it del --> other;
}

impl load_plan(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(
            f"there is no plan at {path}: start one with `planboard init NAME --start DATE`"
        );
    }
    text = "";
    try {
        with open(path, encoding="utf-8") as fh {
            text = fh.read();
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
        raise PlanError(f"{path} is not a plan: it should hold one JSON object");
    }
    data: dict[str, any] = raw;
    clear_plan();
    out = Loaded();
    broken = out.broken;
    rules = out.rules;
    def name_in(v: any) -> str | None {
        if isinstance(v, str) and v.strip() and v == v.strip() {
            return v;
        }
        return None;
    }
    def list_in(v: any, what: str) -> list[any] {
        if v is None {
            return [];
        }
        if isinstance(v, list) {
            return v;
        }
        broken.append(f"{what} should be a list");
        return [];
    }
    def whole(v: any) -> int | None {
        if isinstance(v, bool) or not isinstance(v, int) {
            return None;
        }
        return v;
    }
    pname = name_in(data.get("project"));
    if pname is None {
        broken.append("the plan has no project name (\"project\")");
        pname = "unnamed";
    }
    start: str = "";
    sv = data.get("start");
    if isinstance(sv, str) {
        try {
            start = date.fromisoformat(sv).isoformat();
        } except ValueError {
            broken.append(f"the start date \"{sv}\" is not a date (YYYY-MM-DD)");
        }
    } else {
        broken.append("the plan has no start date (\"start\")");
    }
    holidays: list[str] = [];
    for h in list_in(data.get("holidays"), "\"holidays\"") {
        if isinstance(h, str) {
            try {
                d = date.fromisoformat(h).isoformat();
                if d not in holidays {
                    holidays.append(d);
                }
                continue;
            } except ValueError {}
        }
        broken.append(f"the holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
    }
    holidays.sort();
    root ++> Project(name=pname, start=start, holidays=holidays);
    for (i, rec) in enumerate(list_in(data.get("people"), "\"people\"")) {
        pv: any = rec.get("name") if isinstance(rec, dict) else rec;
        nm = name_in(pv);
        if nm is None {
            broken.append(f"person {i + 1} has no name");
        } elif find_person(nm) is not None {
            broken.append(f"there are two people named \"{nm}\"");
        } else {
            root ++> Person(name=nm);
        }
    }
    for (i, rec) in enumerate(list_in(data.get("teams"), "\"teams\"")) {
        if not isinstance(rec, dict) {
            broken.append(f"team {i + 1} should be an object with a name and members");
            continue;
        }
        nm = name_in(rec.get("name"));
        if nm is None {
            broken.append(f"team {i + 1} has no name");
            continue;
        }
        if find_team(nm) is not None {
            broken.append(f"there are two teams named \"{nm}\"");
            continue;
        }
        t = root ++> Team(name=nm);
        for m in list_in(rec.get("members"), f"the members of team \"{nm}\"") {
            mn = name_in(m);
            p = find_person(mn) if mn is not None else None;
            if p is None {
                broken.append(
                    f"team \"{nm}\" has the member {json.dumps(m)}, who is not a person in the plan"
                );
            } elif t in teams_of(p) {
                rules.append(f"team \"{nm}\" lists {mn} twice");
            } else {
                p +>:MemberOf:+> t;
            }
        }
    }
    raw_items = list_in(data.get("items"), "\"items\"");
    made: list[tuple[Item, dict[str, any]]] = [];
    for (i, rec) in enumerate(raw_items) {
        if not isinstance(rec, dict) {
            broken.append(f"item {i + 1} should be an object");
            continue;
        }
        fields: dict[str, any] = rec;
        nm = name_in(fields.get("name"));
        if nm is None {
            broken.append(f"item {i + 1} has no name");
            continue;
        }
        if find_item(nm) is not None {
            broken.append(f"there are two items named \"{nm}\"");
            continue;
        }
        tv = fields.get("title", "");
        title: str = tv if isinstance(tv, str) else "";
        dv = fields.get("done", False);
        if not isinstance(dv, bool) {
            broken.append(
                f"item \"{nm}\" has \"done\" set to {json.dumps(dv)}: it should be true or false"
            );
            dv = False;
        }
        done: bool = dv;
        kind = fields.get("kind");
        est = fields.get("estimate");
        it: Item | None = None;
        if kind == "task" {
            e = whole(est);
            if e is None or e < 1 {
                broken.append(
                    f"task \"{nm}\" needs an estimate of at least 1 working day, and has "
                    f"{json.dumps(est)}",
                );
            } else {
                it = root ++> Task(name=nm, title=title, done=done, estimate=e);
            }
        } elif kind == "approval" {
            ae: int | None = None;
            if est is not None {
                ae = whole(est);
                if ae is None {
                    ae = 1;
                }
                rules.append(
                    f"approval \"{nm}\" has an estimate ({json.dumps(est)}): an approval always "
                    f"takes 1 working day",
                );
            }
            it = root ++> Approval(name=nm, title=title, done=done, estimate=ae);
        } elif kind == "milestone" {
            if done {
                rules.append(
                    f"milestone \"{nm}\" is marked done: a milestone is done when everything it "
                    f"waits for is done",
                );
            }
            if est is not None {
                rules.append(f"milestone \"{nm}\" has an estimate: a milestone takes no time");
            }
            it = root ++> Milestone(name=nm, title=title);
        } else {
            broken.append(
                f"item \"{nm}\" has the kind {json.dumps(kind)}: it should be task, approval or "
                f"milestone",
            );
        }
        if it is not None {
            made.append((it, fields));
        }
    }
    for (it, fields) in made {
        nm = it.name;
        kind = kind_of(it);
        def person_for(v: any, role: str) -> Person | None {
            pn = name_in(v);
            p = find_person(pn) if pn is not None else None;
            if p is None {
                broken.append(
                    f"{kind} \"{nm}\" has the {role} {json.dumps(v)}, who is not a person in the "
                    f"plan",
                );
            }
            return p;
        }
        lv = fields.get("lead");
        if lv is not None {
            p = person_for(lv, "lead");
            if p is not None {
                p +>:Assigned(role="lead"):+> it;
            }
        }
        for hv in list_in(fields.get("helpers"), f"the helpers of {kind} \"{nm}\"") {
            p = person_for(hv, "helper");
            if p is None {
                continue;
            }
            if p in [it <-:Assigned:<-] {
                rules.append(
                    f"{p.name} is on {kind} \"{nm}\" more than once (as lead and helper, or twice "
                    f"as a helper)",
                );
                continue;
            }
            p +>:Assigned(role="helper"):+> it;
        }
        av = fields.get("approver");
        if av is not None {
            p = person_for(av, "approver");
            if p is not None {
                p +>:Assigned(role="approver"):+> it;
            }
        }
        if isinstance(it, Approval) {
            if not people_on(it, "approver") and av is None {
                rules.append(f"approval \"{nm}\" has no approver: an approval has exactly one");
            }
            if people_on(it, "lead") or people_on(it, "helper") {
                rules.append(
                    f"approval \"{nm}\" has a lead or helpers: an approval has one approver and "
                    f"nobody else",
                );
            }
        } elif isinstance(it, Milestone) {
            if [it <-:Assigned:<-] or (av is not None) {
                rules.append(
                    f"milestone \"{nm}\" has people on it: a milestone has nobody assigned"
                );
            }
        } elif people_on(it, "approver") {
            rules.append(f"task \"{nm}\" has an approver: a task has a lead and helpers");
        }
    }
    for (it, fields) in made {
        nm = it.name;
        for w in list_in(fields.get("waits_for"), f"what item \"{nm}\" waits for") {
            wv: any = w.get("item") if isinstance(w, dict) else w;
            on = name_in(wv);
            other = find_item(on) if on is not None else None;
            if other is None {
                broken.append(
                    f"item \"{nm}\" waits for {json.dumps(wv)}, which is not an item in the plan"
                );
                continue;
            }
            gap = 0;
            reason = "";
            if isinstance(w, dict) {
                gv = w.get("gap", 0);
                g = whole(gv if gv is not None else 0);
                if g is None or g < 0 {
                    broken.append(
                        f"item \"{nm}\" waits for \"{on}\" with the gap {json.dumps(gv)}: a gap is "
                        f"a whole number of working days, 0 or more",
                    );
                    continue;
                }
                gap = g;
                rv = w.get("reason", "");
                reason = rv if isinstance(rv, str) else "";
            }
            if other in [it ->:WaitsFor:->] {
                rules.append(f"item \"{nm}\" waits for \"{on}\" twice");
                continue;
            }
            it +>:WaitsFor(gap=gap, reason=reason):+> other;
        }
    }
    return out;
}

impl read_plan(path: str) {
    loaded = load_plan(path);
    n = len(loaded.broken);
    if n {
        word = "problem" if n == 1 else "problems";
        raise PlanError(
            f"{path} has {n} {word} to fix by hand first ({loaded.broken[0]}); `planboard check` "
            f"lists them all",
        );
    }
}

impl plan_to_data -> dict[str, any] {
    pr = project();
    people: list[any] = [];
    for p in all_people() {
        people.append({"name": p.name});
    }
    teams: list[any] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [m.name for m in members_of(t)]});
    }
    items: list[any] = [];
    for it in all_items() {
        row: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if it.title {
            row["title"] = it.title;
        }
        leads = [p.name for p in people_on(it, "lead")];
        helpers = [p.name for p in people_on(it, "helper")];
        approvers = [p.name for p in people_on(it, "approver")];
        if isinstance(it, Task) {
            row["estimate"] = it.estimate;
            row["done"] = it.done;
            row["lead"] = leads[0] if leads else None;
            row["helpers"] = helpers;
        } elif isinstance(it, Approval) {
            if it.estimate is not None {
                row["estimate"] = it.estimate;
            }
            row["done"] = it.done;
            row["approver"] = approvers[0] if approvers else None;
        }
        if not isinstance(it, Task) {
            if leads {
                row["lead"] = leads[0];
            }
            if helpers {
                row["helpers"] = helpers;
            }
        }
        if not isinstance(it, Approval) and approvers {
            row["approver"] = approvers[0];
        }
        waits: list[any] = [];
        for w in waits_on(it) {
            waits.append({"item": [w -->][0].name, "gap": w.gap, "reason": w.reason});
        }
        row["waits_for"] = waits;
        items.append(row);
    }
    return {
        "planboard": 1,
        "project": pr.name,
        "start": pr.start,
        "holidays": list(pr.holidays),
        "people": people,
        "teams": teams,
        "items": items,
    };
}

impl save_plan(path: str) {
    text = json.dumps(plan_to_data(), indent=2) + "\n";
    spare = path + ".tmp";
    try {
        with open(spare, "w", encoding="utf-8") as fh {
            fh.write(text);
        }
        os.replace(spare, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
