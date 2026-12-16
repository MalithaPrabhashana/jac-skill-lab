def text_of(v: any) -> str | None {
    if isinstance(v, str) {
        return v;
    }
    return None;
}

def whole_of(v: any) -> int | None {
    if isinstance(v, bool) {
        return None;
    }
    if isinstance(v, int) {
        return v;
    }
    return None;
}

def entries_of(v: any) -> list[any] {
    found: list[any] = [];
    if isinstance(v, list) {
        for x in v {
            found.append(x);
        }
    }
    return found;
}

def is_record(v: any) -> bool {
    return isinstance(v, dict);
}

def good_name(v: any) -> str | None {
    t = text_of(v);
    if t is None {
        return None;
    }
    try {
        check_name(t, "thing");
    } except PlanError {
        return None;
    }
    return t;
}

def good_date(v: any) -> bool {
    t = text_of(v);
    if t is None {
        return False;
    }
    try {
        as_date(t);
    } except ValueError {
        return False;
    }
    return True;
}

def item_problems(
    rec: any, label: str, kind: str, people_names: set[str], item_names: set[str]
) -> list[str] {
    found: list[str] = [];
    has_estimate = "estimate" in rec;
    lead = rec.get("lead");
    helpers = rec.get("helpers");
    approver = rec.get("approver");
    if "done" in rec and not isinstance(rec["done"], bool) {
        found.append(f"{label}: done is true or false");
    }
    if lead is not None {
        if text_of(lead) is None {
            found.append(f"{label}: lead is a person's name");
        } elif text_of(lead) not in people_names {
            found.append(f"{label}: lead '{text_of(lead)}' is no person");
        }
    }
    helper_names: list[str] = [];
    if helpers is not None {
        if not isinstance(helpers, list) {
            found.append(f"{label}: helpers is a list of people's names");
        }
        for h in entries_of(helpers) {
            ht = text_of(h);
            if ht is None {
                found.append(f"{label}: a helper is a person's name");
            } elif ht not in people_names {
                found.append(f"{label}: helper '{ht}' is no person");
            } elif ht in helper_names {
                found.append(f"{label}: helper '{ht}' is named twice");
            } else {
                helper_names.append(ht);
            }
        }
    }
    lead_name = text_of(lead);
    if lead_name is not None and lead_name in helper_names {
        found.append(f"{label}: {lead_name} is both its lead and a helper");
    }
    if approver is not None {
        at = text_of(approver);
        if at is None {
            found.append(f"{label}: approver is a person's name");
        } elif at not in people_names {
            found.append(f"{label}: approver '{at}' is no person");
        }
    }
    if kind == "task" {
        est = whole_of(rec.get("estimate"));
        if not has_estimate {
            found.append(f"{label}: a task needs an estimate in working days");
        } elif est is None or est < 1 {
            found.append(f"{label}: estimate is a whole number of working days, 1 or more");
        }
        if approver is not None {
            found.append(f"{label}: has an approver, which only an approval has");
        }
    } elif kind == "approval" {
        if approver is None {
            found.append(f"{label}: has no approver: an approval has exactly one");
        }
        if has_estimate {
            found.append(f"{label}: has an estimate: an approval always takes 1 working day");
        }
        if lead is not None or helpers is not None {
            found.append(f"{label}: has a lead or helpers: an approval has only its approver");
        }
    } elif kind == "milestone" {
        if has_estimate {
            found.append(f"{label}: has an estimate: a milestone takes no time");
        }
        who: list[str] = [];
        if lead is not None {
            who.append(f"lead {lead}");
        }
        for h in entries_of(helpers) {
            who.append(f"helper {h}");
        }
        if approver is not None {
            who.append(f"approver {approver}");
        }
        if who {
            found.append(
                f"{label}: has people ({', '.join(who)}): a milestone has nobody assigned"
            );
        }
        if rec.get("done") == True {
            found.append(
                f"{label}: is marked done: a milestone is done when everything it waits for is done"
            );
        }
    }
    waits = rec.get("waits_for");
    if waits is not None and not isinstance(waits, list) {
        found.append(f"{label}: waits_for is a list");
    }
    self_name = text_of(rec.get("name"));
    seen: list[str] = [];
    for w in entries_of(waits) {
        if not is_record(w) {
            found.append(f"{label}: each wait is an object with an item");
            continue;
        }
        target = text_of(w.get("item"));
        if target is None {
            found.append(f"{label}: a wait names no item");
            continue;
        }
        if target not in item_names {
            found.append(f"{label}: waits for '{target}', which is no item");
        } elif self_name is not None and target == self_name {
            found.append(f"{label}: waits for itself");
        } elif target in seen {
            found.append(f"{label}: waits for '{target}' twice");
        }
        seen.append(target);
        if "gap" in w {
            g = whole_of(w["gap"]);
            if g is None or g < 0 {
                found.append(
                    f"{label}: the gap after '{target}' is a whole number of working days, 0 or "
                    f"more",
                );
            }
        }
        if "reason" in w and text_of(w["reason"]) is None {
            found.append(f"{label}: the reason for waiting on '{target}' is text");
        }
    }
    return found;
}

impl read_doc(path: str) -> any {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    }
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    try {
        return json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
}

impl problems(doc: any) -> list[str] {
    if not is_record(doc) {
        return ["the plan is not a JSON object"];
    }
    found: list[str] = [];
    pname = text_of(doc.get("project"));
    if pname is None or not pname.strip() {
        found.append("project: the plan has no project name");
    }
    if not good_date(doc.get("start")) {
        found.append(f"start: '{doc.get('start')}' is not a date like 2027-01-04");
    }
    if doc.get("holidays") is not None and not isinstance(doc.get("holidays"), list) {
        found.append("holidays: is a list of dates");
    }
    for h in entries_of(doc.get("holidays")) {
        if not good_date(h) {
            found.append(f"holidays: '{h}' is not a date like 2027-01-04");
        }
    }
    people_names: set[str] = set();
    if doc.get("people") is not None and not isinstance(doc.get("people"), list) {
        found.append("people: is a list of names");
    }
    for p in entries_of(doc.get("people")) {
        n = good_name(p);
        if n is None {
            found.append(f"people: '{p}' is not a name");
        } elif n in people_names {
            found.append(f"people: '{n}' is named twice");
        } else {
            people_names.add(n);
        }
    }
    team_names: set[str] = set();
    if doc.get("teams") is not None and not isinstance(doc.get("teams"), list) {
        found.append("teams: is a list of teams");
    }
    for t in entries_of(doc.get("teams")) {
        if not is_record(t) {
            found.append("teams: each team is an object with a name and members");
            continue;
        }
        n = good_name(t.get("name"));
        if n is None {
            found.append(f"teams: '{t.get('name')}' is not a name");
            continue;
        }
        if n in team_names {
            found.append(f"team '{n}': is named twice");
        }
        team_names.add(n);
        mems = t.get("members");
        if mems is not None and not isinstance(mems, list) {
            found.append(f"team '{n}': members is a list of names");
        }
        seen: list[str] = [];
        for m in entries_of(mems) {
            mt = text_of(m);
            if mt is None or mt not in people_names {
                found.append(f"team '{n}': member '{m}' is no person");
            } elif mt in seen {
                found.append(f"team '{n}': member '{mt}' is named twice");
            } else {
                seen.append(mt);
            }
        }
    }
    item_names: set[str] = set();
    if doc.get("items") is not None and not isinstance(doc.get("items"), list) {
        found.append("items: is a list of work items");
    }
    for it in entries_of(doc.get("items")) {
        n = good_name(it.get("name")) if is_record(it) else None;
        if n is not None {
            item_names.add(n);
        }
    }
    named: set[str] = set();
    for (i, it) in enumerate(entries_of(doc.get("items"))) {
        if not is_record(it) {
            found.append(f"items: entry {i + 1} is not an object");
            continue;
        }
        n = good_name(it.get("name"));
        if n is None {
            found.append(f"items: entry {i + 1} has no usable name ('{it.get('name')}')");
            continue;
        }
        if n in named {
            found.append(f"item '{n}': is named twice");
            continue;
        }
        named.add(n);
        kind = text_of(it.get("kind"));
        if kind is None or kind not in ["task", "approval", "milestone"] {
            found.append(f"item '{n}': kind '{it.get('kind')}' is not task, approval or milestone");
            continue;
        }
        found.extend(item_problems(it, f"{kind} '{n}'", kind, people_names, item_names));
    }
    return found;
}

impl build(doc: any) {
    for old in [root -->] {
        del old;
    }
    if not is_record(doc) {
        return;
    }
    pname = text_of(doc.get("project"));
    start = text_of(doc.get("start"));
    plan = root ++> Project(
        name=pname if pname is not None else "",
        start=start if start is not None and good_date(start) else "2000-01-03",
    );
    for h in entries_of(doc.get("holidays")) {
        ht = text_of(h);
        if ht is not None and good_date(ht) and ht not in plan.holidays {
            plan.holidays.append(ht);
        }
    }
    plan.holidays.sort();
    who: dict[str, Person] = {};
    for p in entries_of(doc.get("people")) {
        n = good_name(p);
        if n is not None and n not in who {
            who[n] = root ++> Person(name=n);
        }
    }
    groups: dict[str, Team] = {};
    for t in entries_of(doc.get("teams")) {
        if not is_record(t) {
            continue;
        }
        n = good_name(t.get("name"));
        if n is None or n in groups {
            continue;
        }
        group = root ++> Team(name=n);
        groups[n] = group;
        for m in entries_of(t.get("members")) {
            mt = text_of(m);
            if mt is not None and mt in who and who[mt] not in [group ->:Member:->] {
                group +>:Member:+> who[mt];
            }
        }
    }
    made: dict[str, Item] = {};
    recs: dict[str, any] = {};
    for rec in entries_of(doc.get("items")) {
        if not is_record(rec) {
            continue;
        }
        n = good_name(rec.get("name"));
        kind = text_of(rec.get("kind"));
        if n is None or n in made or kind is None {
            continue;
        }
        title = text_of(rec.get("title"));
        heading = title if title is not None else "";
        done = rec.get("done") == True;
        lead = text_of(rec.get("lead"));
        approver = text_of(rec.get("approver"));
        if kind == "task" {
            est = whole_of(rec.get("estimate"));
            task = root ++> Task(
                name=n,
                title=heading,
                done=done,
                estimate=est if est is not None and est >= 1 else 1,
            );
            made[n] = task;
            if lead is not None and lead in who {
                who[lead] +>:Leads:+> task;
            }
            for h in entries_of(rec.get("helpers")) {
                ht = text_of(h);
                if ht is not None
                    and ht in who
                    and ht != lead
                    and who[ht] not in [task <-:Helps:<-]
                {
                    who[ht] +>:Helps:+> task;
                }
            }
        } elif kind == "approval" {
            appr = root ++> Approval(name=n, title=heading, done=done);
            made[n] = appr;
            if approver is not None and approver in who {
                who[approver] +>:Approves:+> appr;
            }
        } elif kind == "milestone" {
            made[n] = root ++> Milestone(name=n, title=heading);
        } else {
            continue;
        }
        recs[n] = rec;
    }
    for (n, rec) in recs.items() {
        for w in entries_of(rec.get("waits_for")) {
            if not is_record(w) {
                continue;
            }
            target = text_of(w.get("item"));
            if target is None or target not in made or target == n {
                continue;
            }
            if made[target] in [made[n] ->:WaitsFor:->] {
                continue;
            }
            g = whole_of(w.get("gap"));
            why = text_of(w.get("reason"));
            made[n] +>:WaitsFor(
                gap=g if g is not None and g >= 0 else 0, reason=why if why is not None else ""
            ):+> made[target];
        }
    }
}

impl to_doc -> dict[str, any] {
    plan = project();
    doc: dict[str, any] = {
        "planboard": 1,
        "project": plan.name,
        "start": plan.start,
        "holidays": list(plan.holidays),
    };
    doc["people"] = [p.name for p in people()];
    team_docs: list[any] = [];
    for t in teams() {
        team_docs.append({"name": t.name, "members": [m.name for m in members(t)]});
    }
    doc["teams"] = team_docs;
    item_docs: list[any] = [];
    for it in items() {
        rec: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if it.title {
            rec["title"] = it.title;
        }
        if isinstance(it, Task) {
            rec["estimate"] = it.estimate;
            lead = lead_of(it);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            helpers = helpers_of(it);
            if helpers {
                rec["helpers"] = [h.name for h in helpers];
            }
        }
        if isinstance(it, Approval) {
            approver = approver_of(it);
            if approver is not None {
                rec["approver"] = approver.name;
            }
        }
        if not isinstance(it, Milestone) {
            rec["done"] = it.done;
        }
        waits: list[any] = [];
        for link in waits_for(it) {
            w: dict[str, any] = {"item": link.other.name};
            if link.gap {
                w["gap"] = link.gap;
            }
            if link.reason {
                w["reason"] = link.reason;
            }
            waits.append(w);
        }
        if waits {
            rec["waits_for"] = waits;
        }
        item_docs.append(rec);
    }
    doc["items"] = item_docs;
    return doc;
}

impl load(path: str) {
    doc = read_doc(path);
    found = problems(doc);
    if found {
        more = "" if len(found) == 1 else f" (and {len(found) - 1} more)";
        raise PlanError(
            f"{path} has a problem{more}: {found[0]}\nrun `planboard check` to see every problem"
        );
    }
    build(doc);
}

impl save(path: str) {
    text = json.dumps(to_doc(), indent=2) + "\n";
    spare = path + ".tmp";
    try {
        with open(spare, "w") as f {
            f.write(text);
        }
        os.replace(spare, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
