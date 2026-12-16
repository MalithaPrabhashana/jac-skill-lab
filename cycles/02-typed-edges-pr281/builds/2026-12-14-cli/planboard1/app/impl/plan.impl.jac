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

impl Plan.items -> list[Item] {
    return [self --> [?:Item]];
}

impl Plan.people -> list[Person] {
    return [self --> [?:Person]];
}

impl Plan.teams -> list[Team] {
    return [self --> [?:Team]];
}

impl Plan.find_item(called: str) -> Item | None {
    found = [self --> [?:Item, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.find_person(called: str) -> Person | None {
    found = [self --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.find_team(called: str) -> Team | None {
    found = [self --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl Plan.item(called: str) -> Item {
    found = self.find_item(called);
    if found is None {
        raise PlanError(f"no item called '{called}' in the plan");
    }
    return found;
}

impl Plan.person(called: str) -> Person {
    found = self.find_person(called);
    if found is None {
        raise PlanError(f"no person called '{called}' in the plan");
    }
    return found;
}

impl Plan.team(called: str) -> Team {
    found = self.find_team(called);
    if found is None {
        raise PlanError(f"no team called '{called}' in the plan");
    }
    return found;
}

impl Plan.add_task(called: str, estimate: int) -> Task {
    if self.find_item(called) is not None {
        raise PlanError(f"there is already an item called '{called}'");
    }
    return self ++> Task(name=called, estimate=estimate);
}

impl Plan.add_approval(called: str, approver: Person | None) -> Approval {
    if self.find_item(called) is not None {
        raise PlanError(f"there is already an item called '{called}'");
    }
    made = self ++> Approval(name=called);
    if approver is not None {
        approver +>:Approves:+> made;
    }
    return made;
}

impl Plan.add_milestone(called: str) -> Milestone {
    if self.find_item(called) is not None {
        raise PlanError(f"there is already an item called '{called}'");
    }
    return self ++> Milestone(name=called);
}

impl Plan.add_person(called: str) -> Person {
    if self.find_person(called) is not None {
        raise PlanError(f"there is already a person called '{called}'");
    }
    return self ++> Person(name=called);
}

impl Plan.add_team(called: str) -> Team {
    if self.find_team(called) is not None {
        raise PlanError(f"there is already a team called '{called}'");
    }
    return self ++> Team(name=called);
}

impl Plan.add_holiday(day: date) {
    if day in self.holidays {
        raise PlanError(f"{day.isoformat()} is already a holiday");
    }
    self.holidays.append(day);
    self.holidays.sort();
}

impl Plan.join(who: Person, into: Team) {
    if who in [into ->:Member:->] {
        raise PlanError(f"{who.name} is already in team {into.name}");
    }
    into +>:Member:+> who;
}

impl Plan.mark_done(it: Item) -> bool {
    if isinstance(it, Task) {
        was = it.done;
        it.done = True;
        return not was;
    }
    if isinstance(it, Approval) {
        was = it.done;
        it.done = True;
        return not was;
    }
    raise PlanError(
        f"'{it.name}' is a milestone: it is done as soon as everything it waits for is done, and "
        f"cannot be marked by hand",
    );
}

impl Plan.assign(it: Item, who: Person, role: str) {
    if role == "approver" {
        if not isinstance(it, Approval) {
            raise PlanError(
                f"'{it.name}' is {article(it.kind())}; only an approval has an approver"
            );
        }
        current = approver_of(it);
        if current is not None {
            if current is who {
                raise PlanError(f"{who.name} already approves '{it.name}'");
            }
            current del ->:Approves:-> it;
        }
        who +>:Approves:+> it;
        return;
    }
    if not isinstance(it, Task) {
        raise PlanError(f"'{it.name}' is {article(it.kind())}; only a task has a lead and helpers");
    }
    held = role_on(who, it);
    if held != "" {
        raise PlanError(f"{who.name} is already the {held} of '{it.name}'");
    }
    if role == "lead" {
        current = lead_of(it);
        if current is not None {
            raise PlanError(
                f"'{it.name}' already has a lead, {current.name}; 'planboard unassign {it.name} "
                f"{current.name}' first",
            );
        }
        who +>:Leads:+> it;
    } else {
        who +>:Helps:+> it;
    }
}

impl Plan.unassign(it: Item, who: Person) {
    held = role_on(who, it);
    if held == "" {
        raise PlanError(f"{who.name} is not on '{it.name}'");
    }
    if held == "approver" {
        raise PlanError(
            f"an approval has exactly one approver; 'planboard assign {it.name} PERSON --approver' "
            f"replaces {who.name}",
        );
    }
    if isinstance(it, Task) {
        if held == "lead" {
            who del ->:Leads:-> it;
        } else {
            who del ->:Helps:-> it;
        }
    }
}

impl Plan.add_wait(waiter: Item, on: Item, gap: int, reason: str) {
    if waiter is on {
        raise PlanError(f"'{waiter.name}' cannot wait for itself");
    }
    if wait_edge(waiter, on) is not None {
        raise PlanError(f"'{waiter.name}' already waits for '{on.name}'");
    }
    waiter +>:Waits(gap=gap, reason=reason):+> on;
}

impl Plan.remove_wait(waiter: Item, on: Item) {
    if wait_edge(waiter, on) is None {
        raise PlanError(f"'{waiter.name}' does not wait for '{on.name}'");
    }
    waiter del ->:Waits:-> on;
}

impl Plan.to_json -> dict[str, any] {
    items: list[any] = [];
    waits: list[any] = [];
    for it in self.items() {
        rec: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            rec["estimate"] = it.estimate;
            rec["done"] = it.done;
            lead = lead_of(it);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            helpers = [p.name for p in helpers_of(it)];
            if helpers {
                rec["helpers"] = helpers;
            }
        } elif isinstance(it, Approval) {
            rec["done"] = it.done;
            approver = approver_of(it);
            if approver is not None {
                rec["approver"] = approver.name;
            }
        }
        items.append(rec);
        for e in [edge it ->:Waits:->] {
            w: dict[str, any] = {"item": it.name, "waits_for": [e -->][0].name};
            if e.gap != 0 {
                w["gap"] = e.gap;
            }
            if e.reason != "" {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
    }
    return {
        "project": self.project,
        "start": self.start.isoformat(),
        "holidays": [d.isoformat() for d in self.holidays],
        "people": [p.name for p in self.people()],
        "teams": [
            {"name": t.name, "members": [p.name for p in members_of(t)]}
            for t in self.teams()
        ],
        "items": items,
        "waits": waits,
    };
}

impl new_plan(project: str, start: date, path: str) -> Plan {
    for old in [root --> [?:Plan]] {
        root del --> old;
    }
    return root ++> Plan(project=project, start=start, path=path);
}

impl load_plan(path: str) -> Plan {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}; 'planboard init NAME' starts one");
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
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return read_plan(raw, path);
}

impl read_plan(raw: any, path: str) -> Plan {
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: its top level is not a JSON object");
    }
    doc: dict[str, any] = raw;
    problems: list[str] = [];
    def shown(v: any) -> str {
        return json.dumps(v);
    }
    def name_in(v: any) -> str {
        if isinstance(v, str) {
            return v;
        }
        return "";
    }
    def list_in(rec: dict[str, any], key: str, where: str) -> list[any] {
        v = rec.get(key);
        if v is None {
            return [];
        }
        if isinstance(v, list) {
            return v;
        }
        problems.append(f"{where}: \"{key}\" should be a list, not {shown(v)}");
        return [];
    }
    def strays(rec: dict[str, any], known: list[str], where: str) {
        for k in rec.keys() {
            if k not in known {
                problems.append(f"{where}: unknown field \"{k}\"");
            }
        }
    }
    strays(doc, ["project", "start", "holidays", "people", "teams", "items", "waits"], "the plan");
    project = name_in(doc.get("project"));
    if project.strip() == "" {
        problems.append(
            "the plan: \"project\" should name the project, not " + shown(doc.get("project"))
        );
    }
    start = date.today();
    given = parse_date(name_in(doc.get("start")));
    if given is None {
        problems.append(
            "the plan: \"start\" should be a date like 2027-01-04, not " + shown(doc.get("start"))
        );
    } else {
        start = given;
    }
    plan = new_plan(project, start, path);
    for h in list_in(doc, "holidays", "the plan") {
        day = parse_date(name_in(h));
        if day is None {
            problems.append(f"holiday {shown(h)} is not a date like 2027-01-04");
        } elif day in plan.holidays {
            problems.append(f"holiday {day.isoformat()} is listed twice");
        } else {
            plan.holidays.append(day);
        }
    }
    plan.holidays.sort();
    for p in list_in(doc, "people", "the plan") {
        called = name_in(p);
        if called.strip() == "" {
            problems.append(f"person {shown(p)} should be a name");
        } elif plan.find_person(called) is not None {
            problems.append(f"person '{called}' is listed twice");
        } else {
            plan.add_person(called);
        }
    }
    for t in list_in(doc, "teams", "the plan") {
        if not isinstance(t, dict) {
            problems.append(f"team {shown(t)} should be an object with a name and members");
            continue;
        }
        trec: dict[str, any] = t;
        called = name_in(trec.get("name"));
        if called.strip() == "" {
            problems.append(f"team {shown(t)} has no name");
            continue;
        }
        where = f"team '{called}'";
        strays(trec, ["name", "members"], where);
        if plan.find_team(called) is not None {
            problems.append(f"{where} is listed twice");
            continue;
        }
        group = plan.add_team(called);
        for m in list_in(trec, "members", where) {
            who = plan.find_person(name_in(m));
            if who is None {
                problems.append(f"{where}: member {shown(m)} is no person in the plan");
            } elif who in members_of(group) {
                problems.append(f"{where}: member '{who.name}' is listed twice");
            } else {
                group +>:Member:+> who;
            }
        }
    }
    for i in list_in(doc, "items", "the plan") {
        if not isinstance(i, dict) {
            problems.append(f"item {shown(i)} should be an object with a name and a kind");
            continue;
        }
        rec: dict[str, any] = i;
        called = name_in(rec.get("name"));
        if called.strip() == "" {
            problems.append(f"item {shown(i)} has no name");
            continue;
        }
        kind = name_in(rec.get("kind"));
        where = f"{kind or 'item'} '{called}'";
        if plan.find_item(called) is not None {
            problems.append(f"item '{called}' is listed twice");
            continue;
        }
        strays(rec, ["name", "kind", "estimate", "done", "lead", "helpers", "approver"], where);
        done = False;
        flag = rec.get("done");
        if isinstance(flag, bool) {
            done = flag;
        } elif flag is not None {
            problems.append(f"{where}: \"done\" should be true or false, not {shown(flag)}");
        }
        estimate = rec.get("estimate");
        people: list[str] = [];
        lead = rec.get("lead");
        if lead is not None {
            people.append("a lead");
        }
        helpers = list_in(rec, "helpers", where);
        if helpers {
            people.append("helpers");
        }
        approver = rec.get("approver");
        if approver is not None and kind != "approval" {
            people.append("an approver");
        }
        if kind == "task" {
            days = 0;
            if isinstance(estimate, int) and not isinstance(estimate, bool) and estimate >= 1 {
                days = estimate;
            } elif estimate is None {
                problems.append(f"{where} has no estimate");
            } else {
                problems.append(
                    f"{where}: the estimate should be a whole number of working days, at least 1, "
                    f"not {shown(estimate)}",
                );
            }
            if approver is not None {
                problems.append(f"{where} has an approver; only an approval has one");
            }
            made = plan.add_task(called, days);
            made.done = done;
            if lead is not None {
                boss = plan.find_person(name_in(lead));
                if boss is None {
                    problems.append(f"{where}: lead {shown(lead)} is no person in the plan");
                } else {
                    boss +>:Leads:+> made;
                }
            }
            for h in helpers {
                mate = plan.find_person(name_in(h));
                if mate is None {
                    problems.append(f"{where}: helper {shown(h)} is no person in the plan");
                } elif role_on(mate, made) != "" {
                    problems.append(
                        f"{where}: '{mate.name}' is on it twice, as {role_on(mate, made)} and as "
                        f"helper",
                    );
                } else {
                    mate +>:Helps:+> made;
                }
            }
        } elif kind == "approval" {
            if estimate is not None {
                problems.append(f"{where} has an estimate; an approval always takes 1 working day");
            }
            if people {
                problems.append(
                    f"{where} has {' and '.join(people)}; an approval has only an approver"
                );
            }
            signer: Person | None = None;
            if approver is None {
                problems.append(f"{where} has no approver");
            } else {
                signer = plan.find_person(name_in(approver));
                if signer is None {
                    problems.append(
                        f"{where}: approver {shown(approver)} is no person in the plan"
                    );
                }
            }
            signed = plan.add_approval(called, signer);
            signed.done = done;
        } elif kind == "milestone" {
            if estimate is not None {
                problems.append(f"{where} has an estimate; a milestone takes no time");
            }
            if people {
                problems.append(
                    f"{where} has {' and '.join(people)}; a milestone has nobody assigned"
                );
            }
            if done {
                problems.append(
                    f"{where} is marked done; a milestone is done when everything it waits for is "
                    f"done",
                );
            }
            plan.add_milestone(called);
        } else {
            problems.append(
                f"item '{called}': kind {shown(rec.get('kind'))} should be task, approval or "
                f"milestone",
            );
        }
    }
    known: dict[str, Item] = {it.name: it for it in plan.items()};
    for w in list_in(doc, "waits", "the plan") {
        if not isinstance(w, dict) {
            problems.append(
                f"wait {shown(w)} should be an object with an item and what it waits for"
            );
            continue;
        }
        wrec: dict[str, any] = w;
        where = f"wait {shown(w)}";
        strays(wrec, ["item", "waits_for", "gap", "reason"], where);
        waiter = known.get(name_in(wrec.get("item")));
        on = known.get(name_in(wrec.get("waits_for")));
        if waiter is None {
            problems.append(f"{where}: item {shown(wrec.get('item'))} is no item in the plan");
        }
        if on is None {
            problems.append(
                f"{where}: waits_for {shown(wrec.get('waits_for'))} is no item in the plan"
            );
        }
        gap = 0;
        g = wrec.get("gap");
        if isinstance(g, int) and not isinstance(g, bool) and g >= 0 {
            gap = g;
        } elif g is not None {
            problems.append(
                f"{where}: the gap should be a whole number of working days, 0 or more"
            );
        }
        reason = "";
        r = wrec.get("reason");
        if isinstance(r, str) {
            reason = r;
        } elif r is not None {
            problems.append(f"{where}: the reason should be text");
        }
        if waiter is None or on is None {
            continue;
        }
        if waiter is on {
            problems.append(f"loop: '{waiter.name}' waits for itself");
        } elif wait_edge(waiter, on) is not None {
            problems.append(f"'{waiter.name}' waits for '{on.name}' twice");
        } else {
            waiter +>:Waits(gap=gap, reason=reason):+> on;
        }
    }
    plan.problems = problems;
    return plan;
}

impl save_plan(plan: Plan) {
    text = json.dumps(plan.to_json(), indent=2) + "\n";
    fresh = plan.path + ".tmp";
    try {
        with open(fresh, "w") as f {
            f.write(text);
        }
        os.replace(fresh, plan.path);
    } except OSError as e {
        raise PlanError(f"cannot write {plan.path}: {e}");
    }
}

impl parse_date(text: str) -> date | None {
    parts = text.split("-");
    if len(parts) != 3 or len(parts[0]) != 4 or len(parts[1]) != 2 or len(parts[2]) != 2 {
        return None;
    }
    try {
        return date(int(parts[0]), int(parts[1]), int(parts[2]));
    } except ValueError {
        return None;
    }
}

impl is_done(it: Item) -> bool {
    return done_given(it, {});
}

impl done_given(it: Item, memo: dict[str, bool]) -> bool {
    if isinstance(it, Task) {
        return it.done;
    }
    if isinstance(it, Approval) {
        return it.done;
    }
    key = jid(it);
    if key in memo {
        return memo[key];
    }
    memo[key] = False;
    for prior in [it ->:Waits:->] {
        if not done_given(prior, memo) {
            return False;
        }
    }
    memo[key] = True;
    return True;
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

impl waits_for(it: Item) -> list[Item] {
    return by_name([it ->:Waits:->]);
}

impl waited_on_by(it: Item) -> list[Item] {
    return by_name([it <-:Waits:<-]);
}

impl wait_edge(waiter: Item, on: Item) -> Waits | None {
    found = [edge waiter ->:Waits:-> on];
    if found {
        return found[0];
    }
    return None;
}

impl teams_of(who: Person) -> list[Team] {
    return sorted([who <-:Member:<-], key=lambda (t: Team) -> str { t.name });
}

impl members_of(group: Team) -> list[Person] {
    return [group ->:Member:->];
}

impl role_on(who: Person, it: Item) -> str {
    if lead_of(it) is who {
        return "lead";
    }
    if who in helpers_of(it) {
        return "helper";
    }
    if approver_of(it) is who {
        return "approver";
    }
    return "";
}

impl by_name(items: list[Item]) -> list[Item] {
    return sorted(items, key=lambda (i: Item) -> str { i.name });
}

impl article(word: str) -> str {
    if word and word[0] in "aeiou" {
        return "an " + word;
    }
    return "a " + word;
}
