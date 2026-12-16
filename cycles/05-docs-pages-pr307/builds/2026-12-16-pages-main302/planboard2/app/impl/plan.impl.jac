impl Item.kind -> str {
    return "item";
}

impl Item.duration -> int {
    return 0;
}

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

impl clear_plan {
    for n in [root -->] {
        root del --> n;
        del n;
    }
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
    if found {
        return found[0];
    }
    return None;
}

impl person_named(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl team_named(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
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

impl waits_on(it: Item) -> list[Item] {
    return [it ->:WaitsFor:->];
}

impl waited_by(it: Item) -> list[Item] {
    return [it <-:WaitsFor:<-];
}

impl wait_link(waiter: Item, on: Item) -> WaitsFor | None {
    found = [edge waiter ->:WaitsFor:-> on];
    if found {
        return found[0];
    }
    return None;
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl done_within(it: Item, memo: dict[str, bool], active: set[str]) -> bool {
    key = jid(it);
    if key in memo {
        return memo[key];
    }
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if key in active {
        return False;
    }
    active.add(key);
    result = True;
    for dep in waits_on(it) {
        if not done_within(dep, memo, active) {
            result = False;
            break;
        }
    }
    active.discard(key);
    memo[key] = result;
    return result;
}

impl is_done(it: Item) -> bool {
    return done_within(it, {}, set());
}

impl is_open(it: Item) -> bool {
    return not is_done(it);
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date like 2027-01-04");
    }
}

impl new_plan(called: str, start: str) {
    clear_plan();
    parse_day(start);
    root ++> Project(name=called, start=start);
}

impl add_person(called: str) -> Person {
    check_name(called);
    if person_named(called) is not None {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_name(called);
    if team_named(called) is not None {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return root ++> Team(name=called);
}

impl check_name(called: str) {
    if called.strip() == "" or called != called.strip() {
        raise PlanError(
            f"'{called}' is not a usable name: names are not empty and do not start or end with a "
            f"space",
        );
    }
}

impl add_item(it: Item) -> Item {
    check_name(it.name);
    if item_named(it.name) is not None {
        raise PlanError(f"there is already an item named '{it.name}'");
    }
    return root ++> it;
}

impl join_team(p: Person, t: Team) -> bool {
    if p in members_of(t) {
        return False;
    }
    t +>:Member:+> p;
    return True;
}

impl add_holiday(day: str) -> bool {
    parse_day(day);
    pr = project();
    if day in pr.holidays {
        return False;
    }
    pr.holidays.append(day);
    pr.holidays.sort();
    return True;
}

impl as_text(v: any) -> str | None {
    if isinstance(v, str) {
        s: str = v;
        return s;
    }
    return None;
}

impl as_count(v: any) -> int | None {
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

impl as_record(v: any) -> dict[str, any] | None {
    if isinstance(v, dict) {
        d: dict[str, any] = v;
        return d;
    }
    return None;
}

impl read_document(path: str) -> dict[str, any] {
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
    return parse_document(text, path);
}

impl parse_document(text: str, origin: str) -> dict[str, any] {
    try {
        doc = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{origin} is not JSON: {e}");
    }
    rec = as_record(doc);
    if rec is None {
        raise PlanError(f"{origin} does not hold a plan: its JSON is not an object");
    }
    return rec;
}

impl load_text(text: str) -> list[str] {
    return load_document(parse_document(text, "the plan"));
}

impl load_plan(path: str) -> list[str] {
    return load_document(read_document(path));
}

impl load_document(doc: dict[str, any]) -> list[str] {
    clear_plan();
    problems: list[str] = [];
    load_project(doc, problems);
    load_people(doc, problems);
    load_teams(doc, problems);
    records = load_items(doc, problems);
    for (it, rec) in records {
        load_people_on(it, rec, problems);
    }
    for (it, rec) in records {
        load_waits(it, rec, problems);
    }
    return problems;
}

impl load_project(doc: dict[str, any], problems: list[str]) {
    rec = as_record(doc.get("project"));
    if rec is None {
        problems.append(
            "the plan has no project: it needs \"project\": {\"name\": ..., \"start\": ...}"
        );
        root ++> Project(name="", start="");
        return;
    }
    called = as_text(rec.get("name"));
    if called is None or called.strip() == "" {
        problems.append("the project has no name");
        called = "";
    }
    start = as_text(rec.get("start"));
    if start is None {
        problems.append("the project has no start date");
        start = "";
    } else {
        try {
            parse_day(start);
        } except PlanError as e {
            problems.append(f"the project's start: {e}");
        }
    }
    holidays: list[str] = [];
    raw = rec.get("holidays", []);
    days = as_list(raw);
    if days is None {
        problems.append("the project's holidays are not a list of dates");
    } else {
        for d in days {
            day = as_text(d);
            if day is None {
                problems.append(f"holiday {json.dumps(d)} is not a date");
                continue;
            }
            try {
                parse_day(day);
                holidays.append(day);
            } except PlanError as e {
                problems.append(f"holiday: {e}");
            }
        }
    }
    root ++> Project(name=called, start=start, holidays=holidays);
}

impl load_people(doc: dict[str, any], problems: list[str]) {
    raw = as_list(doc.get("people", []));
    if raw is None {
        problems.append("\"people\" is not a list of names");
        return;
    }
    for v in raw {
        called = as_text(v);
        if called is None or called.strip() == "" {
            problems.append(f"person {json.dumps(v)} is not a name");
        } elif person_named(called) is not None {
            problems.append(f"person '{called}' is listed twice");
        } else {
            root ++> Person(name=called);
        }
    }
}

impl load_teams(doc: dict[str, any], problems: list[str]) {
    raw = as_list(doc.get("teams", []));
    if raw is None {
        problems.append("\"teams\" is not a list");
        return;
    }
    for v in raw {
        rec = as_record(v);
        if rec is None {
            problems.append(f"team {json.dumps(v)} is not an object with a name and members");
            continue;
        }
        called = as_text(rec.get("name"));
        if called is None or called.strip() == "" {
            problems.append(f"a team has no name: {json.dumps(v)}");
            continue;
        }
        if team_named(called) is not None {
            problems.append(f"team '{called}' is listed twice");
            continue;
        }
        t = root ++> Team(name=called);
        members = as_list(rec.get("members", []));
        if members is None {
            problems.append(f"team '{called}': members are not a list of names");
            continue;
        }
        for m in members {
            who = as_text(m);
            if who is None {
                problems.append(f"team '{called}': member {json.dumps(m)} is not a name");
                continue;
            }
            p = person_named(who);
            if p is None {
                problems.append(f"team '{called}': no person named '{who}'");
            } elif not join_team(p, t) {
                problems.append(f"team '{called}': '{who}' is listed twice");
            }
        }
    }
}

impl load_items(doc: dict[str, any], problems: list[str]) -> list[tuple[Item, dict[str, any]]] {
    records: list[tuple[Item, dict[str, any]]] = [];
    raw = as_list(doc.get("items", []));
    if raw is None {
        problems.append("\"items\" is not a list");
        return records;
    }
    for v in raw {
        rec = as_record(v);
        if rec is None {
            problems.append(f"item {json.dumps(v)} is not an object");
            continue;
        }
        called = as_text(rec.get("name"));
        if called is None or called.strip() == "" {
            problems.append(f"an item has no name: {json.dumps(v)}");
            continue;
        }
        if item_named(called) is not None {
            problems.append(f"item '{called}' is listed twice");
            continue;
        }
        it = make_item(called, rec, problems);
        if it is not None {
            root ++> it;
            records.append((it, rec));
        }
    }
    return records;
}

impl make_item(called: str, rec: dict[str, any], problems: list[str]) -> Item | None {
    kind = as_text(rec.get("kind"));
    done = False;
    raw_done = rec.get("done", False);
    if isinstance(raw_done, bool) {
        done = raw_done;
    } else {
        problems.append(f"item '{called}': done is {json.dumps(raw_done)}, not true or false");
    }
    if kind == "task" {
        est = as_count(rec.get("estimate"));
        if "estimate" not in rec {
            problems.append(f"task '{called}' has no estimate");
            est = 1;
        } elif est is None or est < 0 {
            problems.append(
                f"task '{called}': estimate {json.dumps(rec.get('estimate'))} is not a whole "
                f"number of working days",
            );
            est = 1;
        }
        return Task(name=called, done=done, estimate=est);
    }
    if kind == "approval" {
        if "estimate" in rec {
            problems.append(
                f"approval '{called}' has an estimate: an approval always takes 1 working day"
            );
        }
        return Approval(name=called, done=done);
    }
    if kind == "milestone" {
        if done {
            problems.append(
                f"milestone '{called}' is marked done by hand: a milestone is done when everything "
                f"it waits for is done",
            );
        }
        if "estimate" in rec {
            problems.append(f"milestone '{called}' has an estimate: a milestone takes no time");
        }
        return Milestone(name=called);
    }
    problems.append(
        f"item '{called}': kind {json.dumps(rec.get('kind'))} is not task, approval or milestone"
    );
    return None;
}

impl load_people_on(it: Item, rec: dict[str, any], problems: list[str]) {
    lead = rec.get("lead");
    helpers = rec.get("helpers", []);
    approver = rec.get("approver");
    named: list[str] = [];
    if lead is not None {
        named.append("a lead");
    }
    helper_names = as_list(helpers);
    if helper_names is None {
        problems.append(f"item '{it.name}': helpers are not a list of names");
        helper_names = [];
    }
    if helper_names {
        named.append("helpers");
    }
    if approver is not None {
        named.append("an approver");
    }
    if isinstance(it, Milestone) {
        if named {
            problems.append(
                f"milestone '{it.name}' has people ({', '.join(named)}): a milestone has nobody "
                f"assigned",
            );
        }
        return;
    }
    if isinstance(it, Approval) {
        if lead is not None or helper_names {
            problems.append(
                f"approval '{it.name}' has a lead or helpers: an approval has only its approver"
            );
        }
        if approver is None {
            problems.append(f"approval '{it.name}' has no approver");
            return;
        }
        p = load_person_ref(it, "approver", approver, problems);
        if p is not None {
            p +>:Approves:+> it;
        }
        return;
    }
    if approver is not None {
        problems.append(f"task '{it.name}' has an approver: only an approval has one");
    }
    if lead is not None {
        p = load_person_ref(it, "lead", lead, problems);
        if p is not None {
            p +>:Leads:+> it;
        }
    }
    for h in helper_names {
        p = load_person_ref(it, "helper", h, problems);
        if p is None {
            continue;
        }
        if p in helpers_of(it) {
            problems.append(f"task '{it.name}': helper '{p.name}' is listed twice");
        } elif p == lead_of(it) {
            problems.append(f"task '{it.name}': '{p.name}' is both its lead and a helper");
        } else {
            p +>:Helps:+> it;
        }
    }
}

impl load_person_ref(it: Item, role: str, v: any, problems: list[str]) -> Person | None {
    who = as_text(v);
    if who is None {
        problems.append(f"item '{it.name}': {role} {json.dumps(v)} is not a name");
        return None;
    }
    p = person_named(who);
    if p is None {
        problems.append(f"item '{it.name}': {role} '{who}' is no person in the plan");
    }
    return p;
}

impl load_waits(it: Item, rec: dict[str, any], problems: list[str]) {
    raw = as_list(rec.get("waits_for", []));
    if raw is None {
        problems.append(f"item '{it.name}': waits_for is not a list");
        return;
    }
    for v in raw {
        w = as_record(v);
        if w is None {
            problems.append(
                f"item '{it.name}': wait {json.dumps(v)} is not an object with an item"
            );
            continue;
        }
        called = as_text(w.get("item"));
        if called is None {
            problems.append(f"item '{it.name}': a wait names no item: {json.dumps(v)}");
            continue;
        }
        on = item_named(called);
        if on is None {
            problems.append(
                f"item '{it.name}' waits for '{called}', and there is no item named '{called}'"
            );
            continue;
        }
        gap = as_count(w.get("gap", 0));
        if gap is None or gap < 0 {
            problems.append(
                f"item '{it.name}': the gap after '{called}' is {json.dumps(w.get('gap'))}, not a "
                f"whole number of working days",
            );
            gap = 0;
        }
        reason = as_text(w.get("reason", ""));
        if reason is None {
            problems.append(f"item '{it.name}': the reason for waiting for '{called}' is not text");
            reason = "";
        }
        if wait_link(it, on) is not None {
            problems.append(f"item '{it.name}' waits for '{called}' twice");
            continue;
        }
        it +>:WaitsFor(gap=gap, reason=reason):+> on;
    }
}

impl plan_document -> dict[str, any] {
    pr = project();
    doc: dict[str, any] = {};
    doc["project"] = {"name": pr.name, "start": pr.start, "holidays": list(pr.holidays)};
    doc["people"] = [p.name for p in people()];
    team_docs: list[any] = [];
    for t in teams() {
        team_docs.append({"name": t.name, "members": [p.name for p in members_of(t)]});
    }
    doc["teams"] = team_docs;
    item_docs: list[any] = [];
    for it in items() {
        item_docs.append(item_document(it));
    }
    doc["items"] = item_docs;
    return doc;
}

impl item_document(it: Item) -> dict[str, any] {
    rec: dict[str, any] = {"name": it.name, "kind": it.kind()};
    if isinstance(it, Task) {
        rec["estimate"] = it.estimate;
    }
    if not isinstance(it, Milestone) {
        rec["done"] = it.done;
    }
    if isinstance(it, Approval) {
        ap = approver_of(it);
        if ap is not None {
            rec["approver"] = ap.name;
        }
    }
    if isinstance(it, Task) {
        lead = lead_of(it);
        if lead is not None {
            rec["lead"] = lead.name;
        }
        rec["helpers"] = [p.name for p in helpers_of(it)];
    }
    waits: list[any] = [];
    for on in waits_on(it) {
        link = wait_link(it, on);
        w: dict[str, any] = {"item": on.name};
        if link is not None {
            w["gap"] = link.gap;
            w["reason"] = link.reason;
        }
        waits.append(w);
    }
    rec["waits_for"] = waits;
    return rec;
}

impl save_plan(path: str) {
    text = json.dumps(plan_document(), indent=2) + "\n";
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
