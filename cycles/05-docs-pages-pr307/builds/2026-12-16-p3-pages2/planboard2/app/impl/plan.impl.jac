impl Task.kind -> str {
    return "task";
}

impl Task.duration -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.duration -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl Milestone.duration -> int {
    return 0;
}

impl Item.kind -> str {
    return "item";
}

impl Item.duration -> int {
    return 0;
}

impl parse_date(text: str) -> date {
    try {
        return date.fromisoformat(text.strip());
    } except ValueError {
        raise PlanError(f"'{text}' is not a date of the form YYYY-MM-DD");
    }
}

impl clear_plan {
    for n in [root -->] {
        del n;
    }
}

impl new_plan(project: str, start: str) -> Plan {
    clear_plan();
    return root ++> Plan(project=project, start=parse_date(start).isoformat());
}

impl read_plan_file(path: str) -> dict[str, any] {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init`");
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
    } except json.JSONDecodeError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: its top is not a JSON object");
    }
    data: dict[str, any] = raw;
    return data;
}

impl text_of(v: any) -> str {
    if isinstance(v, str) {
        return v;
    }
    return "";
}

impl int_of(v: any, fallback: int) -> int {
    if isinstance(v, bool) {
        return fallback;
    }
    if isinstance(v, int) {
        n: int = v;
        return n;
    }
    return fallback;
}

impl list_of(v: any) -> list[any] {
    if isinstance(v, list) {
        xs: list[any] = v;
        return xs;
    }
    return [];
}

impl names_of(v: any) -> list[str] {
    return [text_of(x) for x in list_of(v) if text_of(x) != ""];
}

impl build_plan(data: dict[str, any]) -> Plan {
    clear_plan();
    project = text_of(data.get("project"));
    start = text_of(data.get("start"));
    try {
        start = parse_date(start).isoformat();
    } except PlanError {
        raise PlanError(f"the plan's start date '{start}' is not a date of the form YYYY-MM-DD");
    }
    holidays: list[str] = [];
    for h in names_of(data.get("holidays")) {
        try {
            holidays.append(parse_date(h).isoformat());
        } except PlanError {}
    }
    plan = root ++> Plan(project=project, start=start, holidays=holidays);
    for pname in names_of(data.get("people")) {
        if find_person(pname) is None {
            root ++> Person(name=pname);
        }
    }
    for t in list_of(data.get("teams")) {
        if not isinstance(t, dict) {
            continue;
        }
        tdata: dict[str, any] = t;
        tname = text_of(tdata.get("name"));
        if tname == "" or find_team(tname) is not None {
            continue;
        }
        team = root ++> Team(name=tname);
        for m in names_of(tdata.get("members")) {
            who = find_person(m);
            if who is not None {
                join_team(who, team);
            }
        }
    }
    raw_items: list[dict[str, any]] = [];
    for i in list_of(data.get("items")) {
        if not isinstance(i, dict) {
            continue;
        }
        idata: dict[str, any] = i;
        iname = text_of(idata.get("name"));
        kind = text_of(idata.get("kind"));
        if iname == "" or find_item(iname) is not None {
            continue;
        }
        done = idata.get("done") == True;
        if kind == "task" {
            root ++> Task(name=iname, done=done, estimate=max(0, int_of(idata.get("estimate"), 0)));
        } elif kind == "approval" {
            a = root ++> Approval(name=iname, done=done);
            who = find_person(text_of(idata.get("approver")));
            if who is not None {
                who +>:Approves:+> a;
            }
        } elif kind == "milestone" {
            root ++> Milestone(name=iname);
        } else {
            continue;
        }
        raw_items.append(idata);
    }
    for idata in raw_items {
        it = item_named(text_of(idata.get("name")));
        if isinstance(it, Task) {
            lead = find_person(text_of(idata.get("lead")));
            if lead is not None {
                lead +>:Leads:+> it;
            }
            for h in names_of(idata.get("helpers")) {
                helper = find_person(h);
                if helper is not None and helper is not lead and it not in [helper ->:Helps:->] {
                    helper +>:Helps:+> it;
                }
            }
        }
        for w in list_of(idata.get("waits_for")) {
            if not isinstance(w, dict) {
                continue;
            }
            wdata: dict[str, any] = w;
            on = find_item(text_of(wdata.get("item")));
            if on is None or on in [it ->:WaitsFor:->] {
                continue;
            }
            it +>:WaitsFor(
                gap=max(0, int_of(wdata.get("gap"), 0)), reason=text_of(wdata.get("reason"))
            ):+> on;
        }
    }
    return plan;
}

impl load_plan(path: str) -> Plan {
    return build_plan(read_plan_file(path));
}

impl plan_data(plan: Plan) -> dict[str, any] {
    items: list[dict[str, any]] = [];
    for it in all_items() {
        rec: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            rec["estimate"] = it.estimate;
        }
        if not isinstance(it, Milestone) {
            rec["done"] = it.done;
        }
        if isinstance(it, Approval) {
            approver = approver_of(it);
            rec["approver"] = approver.name if approver is not None else "";
        }
        if isinstance(it, Task) {
            lead = lead_of(it);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            helpers = [p.name for p in helpers_of(it)];
            if helpers {
                rec["helpers"] = helpers;
            }
        }
        waits: list[dict[str, any]] = [];
        for (on, e) in waits_of(it) {
            w: dict[str, any] = {"item": on.name};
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
    teams: list[dict[str, any]] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [p.name for p in [t <-:Member:<-]]});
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

impl save_plan(plan: Plan, path: str) {
    text = json.dumps(plan_data(plan), indent=2) + "\n";
    try {
        with open(path, "w") as f {
            f.write(text);
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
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
    it = find_item(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl person_named(called: str) -> Person {
    who = find_person(called);
    if who is None {
        raise PlanError(f"no person named '{called}'");
    }
    return who;
}

impl team_named(called: str) -> Team {
    team = find_team(called);
    if team is None {
        raise PlanError(f"no team named '{called}'");
    }
    return team;
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    return found[0] if found else None;
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    return found[0] if found else None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl is_done(it: Item) -> bool {
    return done_within(it, set[str](), {});
}

impl done_within(it: Item, path: set[str], memo: dict[str, bool]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    key = jid(it);
    if key in memo {
        return memo[key];
    }
    if key in path {
        return False;
    }
    path.add(key);
    result = True;
    for on in [it ->:WaitsFor:->] {
        if not done_within(on, path, memo) {
            result = False;
            break;
        }
    }
    path.remove(key);
    memo[key] = result;
    return result;
}

impl is_open(it: Item) -> bool {
    return not is_done(it);
}

impl waits_of(it: Item) -> list[tuple[Item, WaitsFor]] {
    return list(zip([it ->:WaitsFor:->], [edge it ->:WaitsFor:->]));
}

impl waiters_of(it: Item) -> list[tuple[Item, WaitsFor]] {
    return list(zip([it <-:WaitsFor:<-], [edge it <-:WaitsFor:<-]));
}

impl add_person(called: str) -> Person {
    if find_person(called) is not None {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    if find_team(called) is not None {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return root ++> Team(name=called);
}

impl join_team(who: Person, team: Team) -> bool {
    if team in [who ->:Member:->] {
        return False;
    }
    who +>:Member:+> team;
    return True;
}

impl check_new_item(called: str) {
    if called.strip() == "" {
        raise PlanError("an item needs a name");
    }
    if find_item(called) is not None {
        raise PlanError(f"there is already an item named '{called}'");
    }
}

impl add_task(called: str, days: int) -> Task {
    check_new_item(called);
    if days < 0 {
        raise PlanError("an estimate is a number of working days, 0 or more");
    }
    return root ++> Task(name=called, estimate=days);
}

impl add_approval(called: str, approver: Person) -> Approval {
    check_new_item(called);
    a = root ++> Approval(name=called);
    approver +>:Approves:+> a;
    return a;
}

impl add_milestone(called: str) -> Milestone {
    check_new_item(called);
    return root ++> Milestone(name=called);
}

impl mark_done(it: Item) -> bool {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done {
        return False;
    }
    it.done = True;
    return True;
}

impl assign(it: Item, who: Person, role: str) -> str {
    if isinstance(it, Milestone) {
        raise PlanError(f"'{it.name}' is a milestone: nobody is assigned to a milestone");
    }
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(
                f"'{it.name}' is an approval: it has one approver and no lead or helpers (use --as "
                f"approver)",
            );
        }
        old = approver_of(it);
        if old is who {
            return f"{who.name} already approves {it.name}";
        }
        if old is not None {
            old del ->:Approves:-> it;
        }
        who +>:Approves:+> it;
        return f"{who.name} now approves {it.name}"
            + (f" (was {old.name})" if old is not None else "");
    }
    if role == "approver" {
        raise PlanError(f"'{it.name}' is a task: it has a lead and helpers, not an approver");
    }
    if role == "lead" {
        old = lead_of(it);
        if old is who {
            return f"{who.name} already leads {it.name}";
        }
        if old is not None {
            old del ->:Leads:-> it;
        }
        if it in [who ->:Helps:->] {
            who del ->:Helps:-> it;
        }
        who +>:Leads:+> it;
        return f"{who.name} now leads {it.name}"
            + (f" (was {old.name})" if old is not None else "");
    }
    if it in [who ->:Helps:->] {
        return f"{who.name} already helps on {it.name}";
    }
    if lead_of(it) is who {
        who del ->:Leads:-> it;
    }
    who +>:Helps:+> it;
    return f"{who.name} now helps on {it.name}";
}

impl add_wait(waiter: Item, on: Item, gap: int, reason: str) -> WaitsFor {
    if gap < 0 {
        raise PlanError("a gap is a number of working days, 0 or more");
    }
    for e in [edge waiter ->:WaitsFor:-> on] {
        e.gap = gap;
        e.reason = reason;
        return e;
    }
    waiter +>:WaitsFor(gap=gap, reason=reason):+> on;
    return [edge waiter ->:WaitsFor:-> on][0];
}

impl add_holiday(plan: Plan, day: str) -> bool {
    iso = parse_date(day).isoformat();
    if iso in plan.holidays {
        return False;
    }
    plan.holidays.append(iso);
    plan.holidays.sort();
    return True;
}
