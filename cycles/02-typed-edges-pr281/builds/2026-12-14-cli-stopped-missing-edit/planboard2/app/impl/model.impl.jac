impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("there is no plan here; start one with `planboard init`");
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

impl find_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl item_named(called: str) -> Item {
    found = find_item(called);
    if found is None {
        raise PlanError(f"there is no item named '{called}'");
    }
    return found;
}

impl find_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl person_named(called: str) -> Person {
    found = find_person(called);
    if found is None {
        raise PlanError(f"there is no person named '{called}'");
    }
    return found;
}

impl find_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl team_named(called: str) -> Team {
    found = find_team(called);
    if found is None {
        raise PlanError(f"there is no team named '{called}'");
    }
    return found;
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

impl waits_of(it: Item) -> list[Item] {
    return [it ->:Waits:->];
}

impl waiters_of(it: Item) -> list[Item] {
    return [it <-:Waits:<-];
}

impl wait_edge(waiter: Item, on: Item) -> Waits | None {
    found = [edge waiter ->:Waits:-> on];
    if found {
        return found[0];
    }
    return None;
}

impl lead_of(it: Item) -> Person | None {
    if isinstance(it, Task) {
        found = [it <-:Leads:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    if isinstance(it, Task) {
        return [it <-:Helps:<-];
    }
    return [];
}

impl approver_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        found = [it <-:Approves:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl is_done(it: Item, seen: set[str] = set()) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if jid(it) in seen {
        return False;
    }
    seen.add(jid(it));
    for before in waits_of(it) {
        if not is_done(before, seen) {
            return False;
        }
    }
    return True;
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl duration_of(it: Item) -> int {
    if isinstance(it, Task) {
        return it.estimate;
    }
    if isinstance(it, Approval) {
        return 1;
    }
    return 0;
}

impl plain_name(text: str, what: str) -> str {
    if text.strip() == "" or text.strip() != text {
        raise PlanError(
            f"a {what} name must not be empty or start or end with spaces: '{text}'"
        );
    }
    return text;
}

impl parse_day(text: str, what: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"{what} '{text}' is not a date written YYYY-MM-DD");
    }
}

impl count_of(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    n: int = value;
    if n < 0 {
        return None;
    }
    return n;
}

impl new_plan(name: str, start: str) {
    plain_name(name, "project");
    parse_day(start, "the start date");
    root ++> Project(name=name, start=start);
}

impl build_plan(doc: dict[str, any]) -> list[str] {
    problems: list[str] = [];
    pname = "";
    pstart = "";
    proj: any = doc.get("project");
    if isinstance(proj, dict) {
        n: any = proj.get("name");
        s: any = proj.get("start");
        if isinstance(n, str) and n.strip() != "" {
            pname = n;
        } else {
            problems.append("the project has no name");
        }
        if isinstance(s, str) {
            pstart = s;
            try {
                date.fromisoformat(s);
            } except ValueError {
                problems.append(f"the project start '{s}' is not a date written YYYY-MM-DD");
            }
        } else {
            problems.append("the project has no start date");
        }
    } else {
        problems.append("the plan has no project with a name and a start date");
    }
    kept_days: list[str] = [];
    raw_days: any = doc.get("holidays", []);
    if isinstance(raw_days, list) {
        for d in raw_days {
            ok = False;
            if isinstance(d, str) {
                try {
                    date.fromisoformat(d);
                    ok = True;
                } except ValueError {}
            }
            if ok {
                if d not in kept_days {
                    kept_days.append(d);
                }
            } else {
                problems.append(f"the holiday {json.dumps(d)} is not a date written YYYY-MM-DD");
            }
        }
    } else {
        problems.append("the holidays are not a list");
    }
    root ++> Project(name=pname, start=pstart, holidays=sorted(kept_days));
    by_person: dict[str, Person] = {};
    raw_people: any = doc.get("people", []);
    if not isinstance(raw_people, list) {
        problems.append("the people are not a list");
        raw_people = [];
    }
    for rec in raw_people {
        who: any = rec;
        if isinstance(rec, dict) {
            who = rec.get("name");
        }
        if not isinstance(who, str) or who.strip() == "" {
            problems.append(f"a person has no name: {json.dumps(rec)}");
        } elif who in by_person {
            problems.append(f"the person '{who}' is listed twice");
        } else {
            by_person[who] = root ++> Person(name=who);
        }
    }
    team_seen: set[str] = set();
    raw_teams: any = doc.get("teams", []);
    if not isinstance(raw_teams, list) {
        problems.append("the teams are not a list");
        raw_teams = [];
    }
    for rec in raw_teams {
        if not isinstance(rec, dict) or not isinstance(rec.get("name"), str) {
            problems.append(f"a team has no name: {json.dumps(rec)}");
            continue;
        }
        tname: str = rec["name"];
        if tname in team_seen {
            problems.append(f"the team '{tname}' is listed twice");
            continue;
        }
        team_seen.add(tname);
        t = root ++> Team(name=tname);
        members: any = rec.get("members", []);
        if not isinstance(members, list) {
            problems.append(f"the members of team '{tname}' are not a list");
            continue;
        }
        for m in members {
            if isinstance(m, str) and m in by_person {
                if by_person[m] not in members_of(t) {
                    t +>:Member:+> by_person[m];
                }
            } else {
                problems.append(f"team '{tname}' lists {json.dumps(m)}, who is not a person in the plan");
            }
        }
    }
    by_item: dict[str, Item] = {};
    entries: list[dict[str, any]] = [];
    raw_items: any = doc.get("items", []);
    if not isinstance(raw_items, list) {
        problems.append("the items are not a list");
        raw_items = [];
    }
    for rec in raw_items {
        if not isinstance(rec, dict) {
            problems.append(f"an item is not an object: {json.dumps(rec)}");
            continue;
        }
        e: dict[str, any] = rec;
        iname: any = e.get("name");
        if not isinstance(iname, str) or iname.strip() == "" {
            problems.append(f"an item has no name: {json.dumps(e)}");
            continue;
        }
        if iname in by_item {
            problems.append(f"the item '{iname}' is listed twice");
            continue;
        }
        kind: any = e.get("kind");
        done: any = e.get("done", False);
        if not isinstance(done, bool) {
            problems.append(f"'{iname}' says done is {json.dumps(done)}, which is not true or false");
            done = False;
        }
        is_done_now: bool = done;
        if kind == "task" {
            est = count_of(e.get("estimate"));
            if "estimate" not in e {
                problems.append(f"task '{iname}' has no estimate");
                est = 1;
            } elif est is None or est == 0 {
                problems.append(
                    f"task '{iname}' has the estimate {json.dumps(e.get('estimate'))}, which is not a whole number of working days above 0"
                );
                est = 1;
            }
            if "approver" in e {
                problems.append(f"task '{iname}' has an approver; only an approval has one");
            }
            by_item[iname] = root ++> Task(name=iname, done=is_done_now, estimate=est);
        } elif kind == "approval" {
            if "estimate" in e {
                problems.append(f"approval '{iname}' has an estimate; an approval always takes 1 working day");
            }
            if "lead" in e or "helpers" in e {
                problems.append(f"approval '{iname}' has a lead or helpers; an approval has only its approver");
            }
            if "approver" not in e or e["approver"] is None or e["approver"] == "" {
                problems.append(f"approval '{iname}' has no approver");
            }
            by_item[iname] = root ++> Approval(name=iname, done=is_done_now);
        } elif kind == "milestone" {
            if "lead" in e or "helpers" in e or "approver" in e {
                problems.append(f"milestone '{iname}' has people on it; a milestone has nobody assigned");
            }
            if "estimate" in e {
                problems.append(f"milestone '{iname}' has an estimate; a milestone takes no time");
            }
            if is_done_now {
                problems.append(
                    f"milestone '{iname}' is marked done by hand; a milestone is done when everything it waits for is done"
                );
            }
            by_item[iname] = root ++> Milestone(name=iname);
        } else {
            problems.append(
                f"item '{iname}' has the kind {json.dumps(kind)}; the kinds are task, approval and milestone"
            );
            continue;
        }
        entries.append(e);
    }
    for e in entries {
        wname: str = e["name"];
        it = by_item[wname];
        if isinstance(it, Task) {
            lead: any = e.get("lead");
            if lead is not None {
                if isinstance(lead, str) and lead in by_person {
                    by_person[lead] +>:Leads:+> it;
                } else {
                    problems.append(f"task '{wname}' is led by {json.dumps(lead)}, who is not a person in the plan");
                }
            }
            helpers: any = e.get("helpers", []);
            if not isinstance(helpers, list) {
                problems.append(f"the helpers of task '{wname}' are not a list");
                helpers = [];
            }
            for h in helpers {
                if isinstance(h, str) and h in by_person {
                    p = by_person[h];
                    if p not in helpers_of(it) and p is not lead_of(it) {
                        p +>:Helps:+> it;
                    }
                } else {
                    problems.append(f"task '{wname}' is helped by {json.dumps(h)}, who is not a person in the plan");
                }
            }
        }
        if isinstance(it, Approval) {
            who: any = e.get("approver");
            if who is not None and who != "" {
                if isinstance(who, str) and who in by_person {
                    by_person[who] +>:Approves:+> it;
                } else {
                    problems.append(
                        f"approval '{wname}' is approved by {json.dumps(who)}, who is not a person in the plan"
                    );
                }
            }
        }
        waits: any = e.get("waits_for", []);
        if not isinstance(waits, list) {
            problems.append(f"what '{wname}' waits for is not a list");
            waits = [];
        }
        for w in waits {
            on: any = w;
            gap: any = 0;
            reason: any = "";
            if isinstance(w, dict) {
                on = w.get("item");
                gap = w.get("gap", 0);
                reason = w.get("reason", "");
            }
            if not isinstance(on, str) or on not in by_item {
                problems.append(f"'{wname}' waits for {json.dumps(on)}, which is not an item in the plan");
                continue;
            }
            g = count_of(gap);
            if g is None {
                problems.append(
                    f"the wait of '{wname}' for '{on}' has the gap {json.dumps(gap)}, which is not a whole number of working days"
                );
                g = 0;
            }
            if not isinstance(reason, str) {
                problems.append(f"the wait of '{wname}' for '{on}' has a reason that is not text");
                reason = "";
            }
            why: str = reason;
            if wait_edge(it, by_item[on]) is not None {
                problems.append(f"'{wname}' waits for '{on}' twice");
                continue;
            }
            it +>:Waits(gap=g, reason=why):+> by_item[on];
        }
    }
    return problems;
}

impl plan_doc -> dict[str, any] {
    p = project();
    doc: dict[str, any] = {
        "project": {"name": p.name, "start": p.start},
        "holidays": sorted(p.holidays),
        "people": [x.name for x in people()],
        "teams": [
            {"name": t.name, "members": [m.name for m in members_of(t)]}
            for t in teams()
        ],
    };
    out: list[dict[str, any]] = [];
    for it in items() {
        e: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if not isinstance(it, Milestone) {
            e["done"] = it.done;
        }
        if isinstance(it, Task) {
            e["estimate"] = it.estimate;
            lead = lead_of(it);
            if lead is not None {
                e["lead"] = lead.name;
            }
            helpers = helpers_of(it);
            if helpers {
                e["helpers"] = [h.name for h in helpers];
            }
        }
        if isinstance(it, Approval) {
            who = approver_of(it);
            if who is not None {
                e["approver"] = who.name;
            }
        }
        waits: list[dict[str, any]] = [];
        for on in waits_of(it) {
            w = wait_edge(it, on);
            one: dict[str, any] = {"item": on.name};
            if w is not None {
                if w.gap {
                    one["gap"] = w.gap;
                }
                if w.reason {
                    one["reason"] = w.reason;
                }
            }
            waits.append(one);
        }
        if waits {
            e["waits_for"] = waits;
        }
        out.append(e);
    }
    doc["items"] = out;
    return doc;
}

impl load_plan(path: str) -> list[str] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init`");
    }
    text = "";
    try {
        with open(path, encoding="utf-8") as f {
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
    if not isinstance(data, dict) {
        raise PlanError(f"{path} does not hold a plan: its top level is not a JSON object");
    }
    return build_plan(data);
}

impl save_plan(path: str) {
    text = json.dumps(plan_doc(), indent=2) + "\n";
    fresh = path + ".tmp";
    with open(fresh, "w", encoding="utf-8") as f {
        f.write(text);
    }
    os.replace(fresh, path);
}
