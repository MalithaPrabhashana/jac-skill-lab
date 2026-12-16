impl parse_date(text: str) -> date | None {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl clear_graph {
    for n in [root -->] {
        del n;
    }
    problems = [];
    lossy = False;
}

impl new_plan(name: str, start: str) -> Project {
    clear_graph();
    return root ++> Project(name=name, start=start);
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl items -> list[Item] {
    return [root --> [?:Item]];
}

impl people -> list[Person] {
    return [root --> [?:Person]];
}

impl teams -> list[Team] {
    return [root --> [?:Team]];
}

impl item_named(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    return found[0] if found else None;
}

impl person_named(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    return found[0] if found else None;
}

impl team_named(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    return found[0] if found else None;
}

impl find_item(called: str) -> Item {
    it = item_named(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl find_person(called: str) -> Person {
    p = person_named(called);
    if p is None {
        raise PlanError(f"no person named '{called}'");
    }
    return p;
}

impl find_team(called: str) -> Team {
    t = team_named(called);
    if t is None {
        raise PlanError(f"no team named '{called}'");
    }
    return t;
}

impl kind_of(it: Item) -> str {
    if isinstance(it, Task) {
        return "task";
    }
    if isinstance(it, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration(it: Item) -> int {
    if isinstance(it, Approval) {
        return 1;
    }
    if isinstance(it, Milestone) {
        return 0;
    }
    est = it.estimate;
    return est if est is not None and est > 0 else 0;
}

impl waits(it: Item) -> list[WaitsFor] {
    return [edge it ->:WaitsFor:->];
}

impl waited_by(it: Item) -> list[WaitsFor] {
    return [edge it <-:WaitsFor:<-];
}

impl prereqs(it: Item) -> list[Item] {
    return [it ->:WaitsFor:->];
}

impl dependents(it: Item) -> list[Item] {
    return [it <-:WaitsFor:<-];
}

impl edge_source(e: WaitsFor) -> Item {
    src: Item = [e <--][0];
    return src;
}

impl edge_target(e: WaitsFor) -> Item {
    dst: Item = [e -->][0];
    return dst;
}

impl done_within(it: Item, visiting: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if it.name in visiting {
        return False;
    }
    visiting.add(it.name);
    for p in prereqs(it) {
        if not done_within(p, visiting) {
            visiting.remove(it.name);
            return False;
        }
    }
    visiting.remove(it.name);
    return True;
}

impl is_done(it: Item) -> bool {
    return done_within(it, set[str]());
}

impl roles_on(it: Item) -> list[tuple[Person, str]] {
    out: list[tuple[Person, str]] = [];
    for e in [edge it <-:Role:<-] {
        p: Person = [e <--][0];
        out.append((p, e.role));
    }
    return out;
}

impl people_in(it: Item, role: str) -> list[Person] {
    return [p for (p, r) in roles_on(it) if r == role];
}

impl lead_of(it: Item) -> Person | None {
    leads = people_in(it, "lead");
    return leads[0] if leads else None;
}

impl approver_of(it: Item) -> Person | None {
    found = people_in(it, "approver");
    return found[0] if found else None;
}

impl roles_of(p: Person) -> list[tuple[Item, str]] {
    out: list[tuple[Item, str]] = [];
    for e in [edge p ->:Role:->] {
        it: Item = [e -->][0];
        out.append((it, e.role));
    }
    return out;
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl add_role(p: Person, it: Item, role: str) {
    p +>:Role(role=role):+> it;
}

impl add_wait(it: Item, on: Item, gap: int, reason: str) {
    it +>:WaitsFor(gap=gap, reason=reason):+> on;
}

impl as_str(v: any) -> str | None {
    if isinstance(v, str) {
        s: str = v;
        return s;
    }
    return None;
}

impl as_int(v: any) -> int | None {
    if isinstance(v, bool) {
        return None;
    }
    if isinstance(v, int) {
        n: int = v;
        return n;
    }
    return None;
}

impl as_list(v: any) -> list[any] | None {
    if isinstance(v, list) {
        xs: list[any] = v;
        return xs;
    }
    return None;
}

impl as_dict(v: any) -> dict[str, any] | None {
    if isinstance(v, dict) {
        d: dict[str, any] = v;
        return d;
    }
    return None;
}

impl note(text: str, loses: bool) {
    problems.append(text);
    if loses {
        lossy = True;
    }
}

impl names_in(v: any, what: str) -> list[str] {
    if v is None {
        return [];
    }
    xs = as_list(v);
    if xs is None {
        note(f"{what} is not a list of names", True);
        return [];
    }
    out: list[str] = [];
    for x in xs {
        s = as_str(x);
        if s is None {
            note(f"{what} has an entry that is not a name: {json.dumps(x)}", True);
        } else {
            out.append(s);
        }
    }
    return out;
}

impl load_people(doc: dict[str, any]) {
    for n in names_in(doc.get("people"), "the people list") {
        if person_named(n) is not None {
            note(f"person '{n}' is listed twice", True);
        } else {
            root ++> Person(name=n);
        }
    }
}

impl load_teams(doc: dict[str, any]) {
    raw = doc.get("teams");
    if raw is None {
        return;
    }
    xs = as_list(raw);
    if xs is None {
        note("the teams list is not a list", True);
        return;
    }
    for x in xs {
        d = as_dict(x);
        n = as_str(d.get("name")) if d is not None else None;
        if d is None or n is None {
            note(f"a team has no name: {json.dumps(x)}", True);
            continue;
        }
        if team_named(n) is not None {
            note(f"team '{n}' is listed twice", True);
            continue;
        }
        t = root ++> Team(name=n);
        for m in names_in(d.get("members"), f"team '{n}' members") {
            p = person_named(m);
            if p is None {
                note(f"team '{n}' lists member '{m}', who is not a person in the plan", True);
            } elif p in members_of(t) {
                note(f"team '{n}' lists member '{m}' twice", True);
            } else {
                t +>:Member:+> p;
            }
        }
    }
}

impl make_item(n: str, kind: str) -> Item | None {
    if kind == "task" {
        return root ++> Task(name=n);
    }
    if kind == "approval" {
        return root ++> Approval(name=n);
    }
    if kind == "milestone" {
        return root ++> Milestone(name=n);
    }
    return None;
}

impl load_item(x: any) -> tuple[Item, dict[str, any]] | None {
    d = as_dict(x);
    n = as_str(d.get("name")) if d is not None else None;
    if d is None or n is None {
        note(f"an item has no name: {json.dumps(x)}", True);
        return None;
    }
    if item_named(n) is not None {
        note(f"item '{n}' is listed twice", True);
        return None;
    }
    kind = as_str(d.get("kind"));
    it = make_item(n, kind or "");
    if it is None {
        note(
            f"item '{n}' has kind {json.dumps(d.get('kind'))}, which is not task, approval or "
            f"milestone",
            True,
        );
        return None;
    }
    est_raw = d.get("estimate");
    if est_raw is not None {
        est = as_int(est_raw);
        if est is None {
            note(
                f"item '{n}' has an estimate that is not a whole number of days: "
                f"{json.dumps(est_raw)}",
                True,
            );
        } else {
            it.estimate = est;
        }
    }
    done_raw = d.get("done");
    if done_raw is not None {
        if isinstance(done_raw, bool) {
            flag: bool = done_raw;
            it.done = flag;
        } else {
            note(
                f"item '{n}' has done set to {json.dumps(done_raw)}, which is not true or false",
                True,
            );
        }
    }
    return (it, d);
}

impl link_person(it: Item, who: str, role: str) {
    p = person_named(who);
    if p is None {
        note(f"item '{it.name}' has {role} '{who}', who is not a person in the plan", True);
    } else {
        add_role(p, it, role);
    }
}

impl link_item(it: Item, d: dict[str, any]) {
    for key in ["lead", "approver"] {
        raw = d.get(key);
        if raw is None {
            continue;
        }
        who = as_str(raw);
        if who is None {
            note(f"item '{it.name}' has a {key} that is not a name: {json.dumps(raw)}", True);
        } else {
            link_person(it, who, key);
        }
    }
    for h in names_in(d.get("helpers"), f"item '{it.name}' helpers") {
        link_person(it, h, "helper");
    }
    raw_waits = d.get("waits_for");
    if raw_waits is None {
        return;
    }
    ws = as_list(raw_waits);
    if ws is None {
        note(f"item '{it.name}' has waits_for that is not a list", True);
        return;
    }
    for w in ws {
        wd = as_dict(w);
        other = as_str(wd.get("item")) if wd is not None else None;
        if wd is None or other is None {
            note(f"item '{it.name}' waits for something with no item name: {json.dumps(w)}", True);
            continue;
        }
        target = item_named(other);
        if target is None {
            note(f"item '{it.name}' waits for '{other}', which is not an item in the plan", True);
            continue;
        }
        gap_raw = wd.get("gap");
        gap = 0;
        if gap_raw is not None {
            g = as_int(gap_raw);
            if g is None {
                note(
                    f"item '{it.name}' waits for '{other}' with a gap that is not a whole number: "
                    f"{json.dumps(gap_raw)}",
                    True,
                );
            } else {
                gap = g;
            }
        }
        reason = as_str(wd.get("reason")) or "";
        add_wait(it, target, gap, reason);
    }
}

impl load_dates(doc: dict[str, any]) -> tuple[str, list[str]] {
    start = as_str(doc.get("start")) or "";
    if parse_date(start) is None {
        note(f"the start date {json.dumps(doc.get('start'))} is not a date like 2026-01-05", False);
    }
    hols: list[str] = [];
    for h in names_in(doc.get("holidays"), "the holidays list") {
        if parse_date(h) is None {
            note(f"holiday '{h}' is not a date like 2026-01-05", True);
        } elif h not in hols {
            hols.append(h);
        }
    }
    return (start, hols);
}

impl load(path: str) -> Project {
    clear_graph();
    if not os.path.exists(path) {
        raise PlanError(
            f"there is no plan at {path}; start one with 'planboard init NAME --start DATE'"
        );
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    doc = as_dict(data);
    if doc is None {
        raise PlanError(f"{path} does not hold a plan: it is not a JSON object");
    }
    pname = as_str(doc.get("project"));
    if pname is None {
        note("the plan has no project name", False);
        pname = "";
    }
    (start, hols) = load_dates(doc);
    proj = root ++> Project(name=pname, start=start, holidays=hols);
    load_people(doc);
    load_teams(doc);
    loaded: list[tuple[Item, dict[str, any]]] = [];
    raw_items = doc.get("items");
    xs = as_list(raw_items) if raw_items is not None else [];
    if xs is None {
        note("the items list is not a list", True);
        xs = [];
    }
    for x in xs {
        got = load_item(x);
        if got is not None {
            loaded.append(got);
        }
    }
    for (it, d) in loaded {
        link_item(it, d);
    }
    return proj;
}

impl item_doc(it: Item) -> dict[str, any] {
    d: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
    if it.estimate is not None {
        d["estimate"] = it.estimate;
    }
    if not isinstance(it, Milestone) or it.done {
        d["done"] = it.done;
    }
    lead = lead_of(it);
    if lead is not None {
        d["lead"] = lead.name;
    }
    helpers = [p.name for p in people_in(it, "helper")];
    if helpers {
        d["helpers"] = helpers;
    }
    approver = approver_of(it);
    if approver is not None {
        d["approver"] = approver.name;
    }
    ws: list[any] = [];
    for e in waits(it) {
        w: dict[str, any] = {"item": edge_target(e).name};
        if e.gap != 0 {
            w["gap"] = e.gap;
        }
        if e.reason {
            w["reason"] = e.reason;
        }
        ws.append(w);
    }
    d["waits_for"] = ws;
    return d;
}

impl save(path: str) {
    if lossy {
        raise PlanError(
            f"{path} has problems that would be lost if it were written; run 'planboard check' and "
            f"fix the file first",
        );
    }
    proj = project();
    doc: dict[str, any] = {
        "project": proj.name,
        "start": proj.start,
        "holidays": proj.holidays,
        "people": [p.name for p in people()],
        "teams": [{"name": t.name, "members": [m.name for m in members_of(t)]} for t in teams()],
        "items": [item_doc(it) for it in items()],
    };
    text = json.dumps(doc, indent=2) + "\n";
    try {
        with open(path, "w") as f {
            f.write(text);
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl noted(prefix: str) -> bool {
    return any(p.startswith(prefix) for p in problems);
}

impl structure_problems -> list[str] {
    out: list[str] = [];
    for it in items() {
        n = it.name;
        roles = roles_on(it);
        leads = [p.name for (p, r) in roles if r == "lead"];
        helpers = [p.name for (p, r) in roles if r == "helper"];
        approvers = [p.name for (p, r) in roles if r == "approver"];
        if isinstance(it, Task) {
            if it.estimate is None and not noted(f"item '{n}' has an estimate") {
                out.append(f"task '{n}' has no estimate");
            }
            if approvers {
                out.append(
                    f"task '{n}' has an approver ({', '.join(approvers)}); only approvals have one"
                );
            }
            if len(leads) > 1 {
                out.append(f"task '{n}' has more than one lead: {', '.join(leads)}");
            }
        } elif isinstance(it, Approval) {
            if not approvers and not noted(f"item '{n}' has approver") {
                out.append(f"approval '{n}' has no approver");
            } elif len(approvers) > 1 {
                out.append(f"approval '{n}' has more than one approver: {', '.join(approvers)}");
            }
            if it.estimate is not None {
                out.append(
                    f"approval '{n}' has an estimate; an approval always takes 1 working day"
                );
            }
            if leads or helpers {
                out.append(
                    f"approval '{n}' has a lead or helpers ({', '.join(leads + helpers)}); an "
                    f"approval has only its approver",
                );
            }
        } else {
            on = leads + helpers + approvers;
            if on {
                out.append(
                    f"milestone '{n}' has people on it ({', '.join(on)}); a milestone has nobody "
                    f"assigned",
                );
            }
            if it.estimate is not None {
                out.append(f"milestone '{n}' has an estimate; a milestone takes no time");
            }
            if it.done {
                out.append(
                    f"milestone '{n}' is marked done by hand; a milestone is done when everything "
                    f"it waits for is done",
                );
            }
        }
        if it.estimate is not None and it.estimate < 0 {
            out.append(f"item '{n}' has a negative estimate ({it.estimate})");
        }
        for e in waits(it) {
            if e.gap < 0 {
                out.append(
                    f"item '{n}' waits for '{edge_target(e).name}' with a negative gap ({e.gap})"
                );
            }
        }
        for p in set(helpers) & set(leads) {
            out.append(f"'{p}' is both lead and helper on '{n}'");
        }
    }
    return out;
}
