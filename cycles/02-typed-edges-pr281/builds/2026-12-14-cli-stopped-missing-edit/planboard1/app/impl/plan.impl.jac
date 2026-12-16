impl Item.kind -> str {
    return "item";
}

impl Item.length -> int {
    return 0;
}

impl Task.kind -> str {
    return "task";
}

impl Task.length -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.length -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl parse_date(text: str) -> date | None {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        return None;
    }
}

impl plan_node -> Plan {
    found = [root --> [?:Plan]];
    if not found {
        raise PlanError("no plan is loaded");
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

impl get_item(called: str) -> Item | None {
    found = [root --> [?:Item, name == called]];
    return found[0] if found else None;
}

impl get_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    return found[0] if found else None;
}

impl get_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    return found[0] if found else None;
}

impl find_item(called: str) -> Item {
    found = get_item(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl find_person(called: str) -> Person {
    found = get_person(called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl find_team(called: str) -> Team {
    found = get_team(called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl name_taken(called: str) -> bool {
    return (
        get_item(called) is not None
        or get_person(called) is not None
        or get_team(called) is not None
    );
}

impl check_new_name(called: str) {
    if called.strip() == "" or called != called.strip() {
        raise PlanError(f"'{called}' is not a usable name");
    }
    if name_taken(called) {
        raise PlanError(f"the name '{called}' is already used in the plan");
    }
}

impl lead_of(t: Task) -> Person | None {
    found = [t <-:Leads:<-];
    return found[0] if found else None;
}

impl helpers_of(t: Task) -> list[Person] {
    return [t <-:Helps:<-];
}

impl approver_of(a: Approval) -> Person | None {
    found = [a <-:Approves:<-];
    return found[0] if found else None;
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl new_plan(project: str, start: str) {
    root ++> Plan(project=project, start=start);
}

impl add_person(called: str) -> Person {
    check_new_name(called);
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_new_name(called);
    return root ++> Team(name=called);
}

impl join_team(who: Person, team: Team) {
    if who in members_of(team) {
        raise PlanError(f"{who.name} is already in {team.name}");
    }
    team +>:Member:+> who;
}

impl leave_team(who: Person, team: Team) {
    if who not in members_of(team) {
        raise PlanError(f"{who.name} is not in {team.name}");
    }
    team del ->:Member:-> who;
}

impl add_task(called: str, estimate: int) -> Task {
    check_new_name(called);
    if estimate < 1 {
        raise PlanError("a task's estimate is at least 1 working day");
    }
    return root ++> Task(name=called, estimate=estimate);
}

impl add_approval(called: str, approver: Person) -> Approval {
    check_new_name(called);
    item = root ++> Approval(name=called);
    approver +>:Approves:+> item;
    return item;
}

impl add_milestone(called: str) -> Milestone {
    check_new_name(called);
    return root ++> Milestone(name=called);
}

impl is_done(i: Item) -> bool {
    if isinstance(i, Milestone) {
        return milestone_done(i, {});
    }
    return i.done;
}

impl milestone_done(m: Milestone, known: dict[str, bool]) -> bool {
    key = jid(m);
    if key in known {
        return known[key];
    }
    known[key] = False;
    finished = True;
    for before in [m ->:WaitsFor:->] {
        if isinstance(before, Milestone) {
            if not milestone_done(before, known) {
                finished = False;
                break;
            }
        } elif not before.done {
            finished = False;
            break;
        }
    }
    known[key] = finished;
    return finished;
}

impl mark_done(item: Item, finished: bool) {
    if isinstance(item, Milestone) {
        raise PlanError(
            f"{item.name} is a milestone: it is done when everything it waits for is done"
        );
    }
    item.done = finished;
}

impl read_raw(path: str) -> dict[str, any] {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}; start one with `planboard init`");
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
    if not isinstance(data, dict) {
        raise PlanError(f"{path} does not hold a plan: its top level is not a JSON object");
    }
    found: dict[str, any] = data;
    return found;
}

impl is_name(v: any) -> bool {
    return isinstance(v, str) and v.strip() != "" and v == v.strip();
}

impl is_count(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool);
}

impl name_list(v: any) -> list[str] {
    names: list[str] = [];
    if isinstance(v, list) {
        for x in v {
            if is_name(x) {
                names.append(x);
            }
        }
    }
    return names;
}

impl problems(raw: dict[str, any]) -> list[str] {
    found: list[str] = [];
    if not is_name(raw.get("project")) {
        found.append("the plan has no project name");
    }
    start = raw.get("start");
    if not isinstance(start, str) or parse_date(start) is None {
        found.append("the plan has no start date (YYYY-MM-DD)");
    }
    holidays = raw.get("holidays", []);
    if not isinstance(holidays, list) {
        found.append("holidays is not a list of dates");
    } else {
        for h in holidays {
            if not isinstance(h, str) or parse_date(h) is None {
                found.append(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
            }
        }
    }
    seen: dict[str, str] = {};
    def claim(v: any, what: str) {
        if not is_name(v) {
            found.append(f"a {what} has no usable name: {json.dumps(v)}");
            return;
        }
        if v in seen {
            found.append(f"the name '{v}' is used twice (a {seen[v]} and a {what})");
            return;
        }
        seen[v] = what;
    }
    people = raw.get("people", []);
    if not isinstance(people, list) {
        found.append("people is not a list of names");
        people = [];
    }
    for p in people {
        claim(p, "person");
    }
    teams = raw.get("teams", []);
    if not isinstance(teams, list) {
        found.append("teams is not a list");
        teams = [];
    }
    for t in teams {
        if not isinstance(t, dict) {
            found.append(f"a team is not an object: {json.dumps(t)}");
            continue;
        }
        claim(t.get("name"), "team");
    }
    items = raw.get("items", []);
    if not isinstance(items, list) {
        found.append("items is not a list");
        items = [];
    }
    for i in items {
        if not isinstance(i, dict) {
            found.append(f"an item is not an object: {json.dumps(i)}");
            continue;
        }
        claim(i.get("name"), "item");
    }
    def is_person(v: any) -> bool {
        return is_name(v) and seen.get(v, "") == "person";
    }
    def is_item(v: any) -> bool {
        return is_name(v) and seen.get(v, "") == "item";
    }
    for t in teams {
        if not isinstance(t, dict) {
            continue;
        }
        tname = str(t.get("name"));
        members = t.get("members", []);
        if not isinstance(members, list) {
            found.append(f"team {tname}: members is not a list of names");
            continue;
        }
        for m in members {
            if not is_person(m) {
                found.append(f"team {tname}: member {json.dumps(m)} is not a person in the plan");
            }
        }
    }
    for i in items {
        if not isinstance(i, dict) {
            continue;
        }
        iname = str(i.get("name"));
        kind = i.get("kind");
        if kind not in KINDS {
            found.append(
                f"item {iname}: kind {json.dumps(kind)} is not task, approval or milestone"
            );
            continue;
        }
        done = i.get("done", False);
        if not isinstance(done, bool) {
            found.append(f"item {iname}: done is not true or false");
        }
        has_estimate = "estimate" in i;
        has_lead = "lead" in i and i["lead"] is not None;
        helpers = i.get("helpers", []);
        has_helpers = isinstance(helpers, list) and len(helpers) > 0;
        has_approver = "approver" in i and i["approver"] is not None;
        if kind == "task" {
            est = i.get("estimate");
            if not is_count(est) or est < 1 {
                found.append(
                    f"task {iname}: estimate is not a whole number of working days, 1 or more"
                );
            }
            if has_approver {
                found.append(f"task {iname}: a task has no approver");
            }
        } elif kind == "approval" {
            if has_estimate {
                found.append(
                    f"approval {iname}: has an estimate; an approval always takes 1 working day"
                );
            }
            if not has_approver {
                found.append(f"approval {iname}: has no approver");
            } elif not is_person(i["approver"]) {
                found.append(
                    f"approval {iname}: approver {json.dumps(i['approver'])} is not a person in "
                    f"the plan",
                );
            }
            if has_lead or has_helpers {
                found.append(
                    f"approval {iname}: has a lead or helpers; an approval has only its approver"
                );
            }
        } else {
            if has_estimate {
                found.append(f"milestone {iname}: has an estimate; a milestone takes no time");
            }
            if has_lead or has_helpers or has_approver {
                found.append(f"milestone {iname}: has people assigned; a milestone has nobody");
            }
            if done is True {
                found.append(
                    f"milestone {iname}: is marked done; a milestone is done when everything it "
                    f"waits for is done",
                );
            }
        }
        if kind == "task" {
            if has_lead and not is_person(i["lead"]) {
                found.append(
                    f"task {iname}: lead {json.dumps(i['lead'])} is not a person in the plan"
                );
            }
            if not isinstance(helpers, list) {
                found.append(f"task {iname}: helpers is not a list of names");
            } else {
                for h in helpers {
                    if not is_person(h) {
                        found.append(
                            f"task {iname}: helper {json.dumps(h)} is not a person in the plan"
                        );
                    }
                }
            }
        }
        waits = i.get("waits_for", []);
        if not isinstance(waits, list) {
            found.append(f"item {iname}: waits_for is not a list");
            continue;
        }
        for w in waits {
            if not isinstance(w, dict) {
                found.append(f"item {iname}: a wait is not an object: {json.dumps(w)}");
                continue;
            }
            other = w.get("item");
            if not is_item(other) {
                found.append(
                    f"item {iname}: waits for {json.dumps(other)}, which is not an item in the plan"
                );
            }
            gap = w.get("gap", 0);
            if not is_count(gap) or gap < 0 {
                found.append(
                    f"item {iname}: the gap after {json.dumps(other)} is not a whole number of "
                    f"working days, 0 or more",
                );
            }
            reason = w.get("reason", "");
            if not isinstance(reason, str) {
                found.append(
                    f"item {iname}: the reason for waiting on {json.dumps(other)} is not text"
                );
            }
        }
    }
    return found;
}

impl build(raw: dict[str, any]) {
    holidays: list[str] = [];
    for h in raw.get("holidays", []) {
        if isinstance(h, str) and parse_date(h) is not None and h not in holidays {
            holidays.append(h);
        }
    }
    root ++> Plan(
        project=str(raw.get("project", "")),
        start=str(raw.get("start", "")),
        holidays=sorted(holidays),
    );
    people = raw.get("people", []);
    if isinstance(people, list) {
        for p in people {
            if is_name(p) and not name_taken(p) {
                root ++> Person(name=p);
            }
        }
    }
    teams = raw.get("teams", []);
    teams_list: list[any] = teams if isinstance(teams, list) else [];
    for t in teams_list {
        if isinstance(t, dict) and is_name(t.get("name")) and not name_taken(t["name"]) {
            team = root ++> Team(name=t["name"]);
            for m in name_list(t.get("members", [])) {
                who = get_person(m);
                if who is not None and who not in members_of(team) {
                    team +>:Member:+> who;
                }
            }
        }
    }
    items = raw.get("items", []);
    items_list: list[any] = items if isinstance(items, list) else [];
    for i in items_list {
        if not isinstance(i, dict) or not is_name(i.get("name")) or name_taken(i["name"]) {
            continue;
        }
        called: str = i["name"];
        done = i.get("done", False) is True;
        kind = i.get("kind");
        if kind == "task" {
            est = i.get("estimate", 1);
            task = root ++> Task(
                name=called, done=done, estimate=est if is_count(est) and est >= 1 else 1
            );
            lead = i.get("lead");
            if is_name(lead) {
                who = get_person(lead);
                if who is not None {
                    who +>:Leads:+> task;
                }
            }
            for h in name_list(i.get("helpers", [])) {
                who = get_person(h);
                if who is not None and who not in helpers_of(task) {
                    who +>:Helps:+> task;
                }
            }
        } elif kind == "approval" {
            appr = root ++> Approval(name=called, done=done);
            approver = i.get("approver");
            if is_name(approver) {
                who = get_person(approver);
                if who is not None {
                    who +>:Approves:+> appr;
                }
            }
        } elif kind == "milestone" {
            root ++> Milestone(name=called);
        }
    }
    for i in items_list {
        if not isinstance(i, dict) or not is_name(i.get("name")) {
            continue;
        }
        waiter = get_item(i["name"]);
        waits = i.get("waits_for", []);
        if waiter is None or not isinstance(waits, list) {
            continue;
        }
        for w in waits {
            if not isinstance(w, dict) or not is_name(w.get("item")) {
                continue;
            }
            target = get_item(w["item"]);
            if target is None {
                continue;
            }
            gap = w.get("gap", 0);
            reason = w.get("reason", "");
            waiter +>:WaitsFor(
                gap=gap if is_count(gap) and gap >= 0 else 0,
                reason=reason if isinstance(reason, str) else "",
            ):+> target;
        }
    }
}

impl load(path: str) {
    raw = read_raw(path);
    found = problems(raw);
    if found {
        noun = "problem" if len(found) == 1 else "problems";
        raise PlanError(
            f"{path} has {len(found)} {noun} (first: {found[0]}); `planboard check` lists them"
        );
    }
    build(raw);
}

impl to_raw -> dict[str, any] {
    p = plan_node();
    teams: list[any] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [m.name for m in members_of(t)]});
    }
    items: list[any] = [];
    for i in all_items() {
        rec: dict[str, any] = {"name": i.name, "kind": i.kind()};
        if isinstance(i, Task) {
            rec["estimate"] = i.estimate;
            lead = lead_of(i);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            helpers = helpers_of(i);
            if helpers {
                rec["helpers"] = [h.name for h in helpers];
            }
        }
        if isinstance(i, Approval) {
            appr = approver_of(i);
            if appr is not None {
                rec["approver"] = appr.name;
            }
        }
        if not isinstance(i, Milestone) {
            rec["done"] = i.done;
        }
        waits: list[any] = [];
        for e in [edge i ->:WaitsFor:->] {
            target: Item = [e -->][0];
            w: dict[str, any] = {"item": target.name};
            if e.gap {
                w["gap"] = e.gap;
            }
            if e.reason {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
        if waits {
            rec["waits_for"] = waits;
        }
        items.append(rec);
    }
    return {
        "project": p.project,
        "start": p.start,
        "holidays": p.holidays,
        "people": [x.name for x in all_people()],
        "teams": teams,
        "items": items,
    };
}

impl save(path: str) {
    text = json.dumps(to_raw(), indent=2) + "\n";
    try {
        with open(path, "w") as f {
            f.write(text);
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}
