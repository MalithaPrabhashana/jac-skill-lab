impl parse_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl whole_number(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool);
}

impl clear_graph {
    for n in [root -->] {
        root del --> n;
    }
}

impl parse_text(text: str, path: str) -> Loaded {
    clear_graph();
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError(f"{path} does not hold a plan: it should be a JSON object");
    }
    data: dict[str, any] = raw;
    problems: list[str] = [];
    project_name = "";
    if isinstance(data.get("project"), str) and data["project"] {
        project_name = data["project"];
    } else {
        problems.append("the plan has no project name");
    }
    start = "";
    if isinstance(data.get("start"), str) {
        try {
            parse_date(data["start"]);
            start = data["start"];
        } except PlanError as e {
            problems.append(f"the start date is wrong: {e}");
        }
    } else {
        problems.append("the plan has no start date");
    }
    holidays: list[str] = [];
    raw_holidays: any = data.get("holidays", []);
    if isinstance(raw_holidays, list) {
        for h in raw_holidays {
            if not isinstance(h, str) {
                problems.append(f"holiday {json.dumps(h)} is not a date");
                continue;
            }
            try {
                parse_date(h);
                if h not in holidays {
                    holidays.append(h);
                }
            } except PlanError as e {
                problems.append(f"holiday {e}");
            }
        }
    } else {
        problems.append("holidays should be a list of dates");
    }
    project = root ++> Project(name=project_name, start=start, holidays=sorted(holidays));
    by_person: dict[str, Person] = {};
    raw_people: any = data.get("people", []);
    if isinstance(raw_people, list) {
        for p in raw_people {
            if not isinstance(p, str) or not p {
                problems.append(f"person {json.dumps(p)} has no name");
            } elif p in by_person {
                problems.append(f"person '{p}' is listed twice");
            } else {
                by_person[p] = root ++> Person(name=p);
            }
        }
    } else {
        problems.append("people should be a list of names");
    }
    raw_teams: any = data.get("teams", {});
    if isinstance(raw_teams, dict) {
        for (tname, members) in raw_teams.items() {
            team = root ++> Team(name=tname);
            if not isinstance(members, list) {
                problems.append(f"team '{tname}' should list its members");
                continue;
            }
            seen: set[str] = set();
            for m in members {
                if not isinstance(m, str) or m not in by_person {
                    problems.append(
                        f"team '{tname}' names {json.dumps(m)}, who is not a person in the plan"
                    );
                } elif m in seen {
                    problems.append(f"team '{tname}' lists '{m}' twice");
                } else {
                    seen.add(m);
                    team +>:Member:+> by_person[m];
                }
            }
        }
    } else {
        problems.append("teams should map each team's name to its members");
    }
    raw_items: any = data.get("items", []);
    records: list[dict[str, any]] = [];
    by_item: dict[str, Item] = {};
    if not isinstance(raw_items, list) {
        problems.append("items should be a list");
        raw_items = [];
    }
    for r in raw_items {
        if not isinstance(r, dict) {
            problems.append(f"item {json.dumps(r)} should be a JSON object");
            continue;
        }
        rec: dict[str, any] = r;
        iname: any = rec.get("name");
        if not isinstance(iname, str) or not iname {
            problems.append(f"an item has no name: {json.dumps(rec)}");
            continue;
        }
        if iname in by_item {
            problems.append(f"item '{iname}' is listed twice");
            continue;
        }
        kind: any = rec.get("kind");
        done_raw: any = rec.get("done", False);
        finished = False;
        if isinstance(done_raw, bool) {
            finished = done_raw;
        } else {
            problems.append(f"item '{iname}': done should be true or false");
        }
        if kind == "task" {
            estimate = 1;
            if "estimate" not in rec {
                problems.append(f"task '{iname}' has no estimate");
            } elif not whole_number(rec["estimate"]) or rec["estimate"] < 1 {
                problems.append(
                    f"task '{iname}' has estimate {json.dumps(rec['estimate'])}: it should be a "
                    f"whole number of working days, 1 or more",
                );
            } else {
                estimate = rec["estimate"];
            }
            if "approver" in rec {
                problems.append(f"task '{iname}' has an approver: only an approval has one");
            }
            by_item[iname] = root ++> Task(name=iname, done=finished, estimate=estimate);
        } elif kind == "approval" {
            if "estimate" in rec {
                problems.append(
                    f"approval '{iname}' has an estimate: an approval always takes 1 working day"
                );
            }
            if "lead" in rec or "helpers" in rec {
                problems.append(
                    f"approval '{iname}' has a lead or helpers: an approval has only its approver"
                );
            }
            by_item[iname] = root ++> Approval(name=iname, done=finished);
        } elif kind == "milestone" {
            if "estimate" in rec {
                problems.append(f"milestone '{iname}' has an estimate: a milestone takes no time");
            }
            for key in ["lead", "helpers", "approver"] {
                if key in rec {
                    problems.append(
                        f"milestone '{iname}' has people ({key}): a milestone has nobody assigned"
                    );
                }
            }
            if finished {
                problems.append(
                    f"milestone '{iname}' is marked done: a milestone is done when everything it "
                    f"waits for is done",
                );
            }
            by_item[iname] = root ++> Milestone(name=iname);
        } else {
            problems.append(
                f"item '{iname}' has kind {json.dumps(kind)}: it should be task, approval or "
                f"milestone",
            );
            continue;
        }
        records.append(rec);
    }
    for rec in records {
        owner_name: str = rec["name"];
        it = by_item[owner_name];
        if isinstance(it, Task) {
            lead: any = rec.get("lead");
            if lead is not None {
                if isinstance(lead, str) and lead in by_person {
                    by_person[lead] +>:Leads:+> it;
                } else {
                    problems.append(
                        f"task '{owner_name}' has lead {json.dumps(lead)}, who is not a person in "
                        f"the plan",
                    );
                }
            }
            helpers: any = rec.get("helpers", []);
            if isinstance(helpers, list) {
                for h in helpers {
                    if not isinstance(h, str) or h not in by_person {
                        problems.append(
                            f"task '{owner_name}' has helper {json.dumps(h)}, who is not a person "
                            f"in the plan",
                        );
                    } elif h == lead {
                        problems.append(f"task '{owner_name}' has '{h}' as both lead and helper");
                    } elif by_person[h] in helpers_of(it) {
                        problems.append(f"task '{owner_name}' lists helper '{h}' twice");
                    } else {
                        by_person[h] +>:Helps:+> it;
                    }
                }
            } else {
                problems.append(f"task '{owner_name}': helpers should be a list of names");
            }
        } elif isinstance(it, Approval) {
            approver: any = rec.get("approver");
            if approver is None {
                problems.append(f"approval '{owner_name}' has no approver");
            } elif isinstance(approver, str) and approver in by_person {
                by_person[approver] +>:Approves:+> it;
            } else {
                problems.append(
                    f"approval '{owner_name}' has approver {json.dumps(approver)}, who is not a "
                    f"person in the plan",
                );
            }
        }
        waits: any = rec.get("waits_for", []);
        if not isinstance(waits, list) {
            problems.append(f"item '{owner_name}': waits_for should be a list");
            continue;
        }
        targets: set[str] = set();
        for w in waits {
            if not isinstance(w, dict) {
                problems.append(
                    f"item '{owner_name}' has a wait {json.dumps(w)} that is not a JSON object"
                );
                continue;
            }
            wrec: dict[str, any] = w;
            on: any = wrec.get("item");
            if not isinstance(on, str) or on not in by_item {
                problems.append(
                    f"item '{owner_name}' waits for {json.dumps(on)}, which is not an item in the "
                    f"plan",
                );
                continue;
            }
            if on in targets {
                problems.append(f"item '{owner_name}' waits for '{on}' twice");
                continue;
            }
            gap: any = wrec.get("gap", 0);
            if not whole_number(gap) or gap < 0 {
                problems.append(
                    f"item '{owner_name}' waits for '{on}' with gap {json.dumps(gap)}: it should "
                    f"be a whole number of working days, 0 or more",
                );
                gap = 0;
            }
            reason: any = wrec.get("reason", "");
            if not isinstance(reason, str) {
                problems.append(
                    f"item '{owner_name}' waits for '{on}' with a reason that is not text"
                );
                reason = "";
            }
            targets.add(on);
            it +>:Waits(gap=gap, reason=reason):+> by_item[on];
        }
    }
    return Loaded(path=path, project=project, problems=problems);
}

impl load_plan(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    return parse_text(text, path);
}

impl new_plan(name: str, start: str, path: str) -> Loaded {
    if not name.strip() {
        raise PlanError("the project needs a name");
    }
    parse_date(start);
    clear_graph();
    project = root ++> Project(name=name, start=start);
    return Loaded(path=path, project=project);
}

impl plan_data(project: Project) -> dict[str, any] {
    out_items: list[dict[str, any]] = [];
    for i in items() {
        rec: dict[str, any] = {"name": i.name, "kind": kind_of(i)};
        if isinstance(i, Task) {
            rec["estimate"] = i.estimate;
            lead = lead_of(i);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            helpers = [h.name for h in helpers_of(i)];
            if helpers {
                rec["helpers"] = helpers;
            }
        }
        if isinstance(i, Approval) {
            approver = approver_of(i);
            if approver is not None {
                rec["approver"] = approver.name;
            }
        }
        if not isinstance(i, Milestone) {
            rec["done"] = i.done;
        }
        waits: list[dict[str, any]] = [];
        for w in waits_of(i) {
            wrec: dict[str, any] = {"item": wait_target(w).name};
            if w.gap {
                wrec["gap"] = w.gap;
            }
            if w.reason {
                wrec["reason"] = w.reason;
            }
            waits.append(wrec);
        }
        if waits {
            rec["waits_for"] = waits;
        }
        out_items.append(rec);
    }
    team_map: dict[str, any] = {};
    for t in teams() {
        team_map[t.name] = [p.name for p in members_of(t)];
    }
    return {
        "project": project.name,
        "start": project.start,
        "holidays": project.holidays,
        "people": [p.name for p in people()],
        "teams": team_map,
        "items": out_items,
    };
}

impl save_plan(loaded: Loaded) {
    text = json.dumps(plan_data(loaded.project), indent=2) + "\n";
    spare = loaded.path + ".tmp";
    try {
        with open(spare, "w") as f {
            f.write(text);
        }
        os.replace(spare, loaded.path);
    } except OSError as e {
        raise PlanError(f"cannot write {loaded.path}: {e}");
    }
}

impl require_sound(loaded: Loaded) {
    n = len(loaded.problems);
    if n {
        word = "problem" if n == 1 else "problems";
        raise PlanError(
            f"{loaded.path} has {n} {word}, and is left as it is: `planboard check` lists them"
        );
    }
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

impl find_item(called: str) -> Item {
    found = [root --> [?:Item, name == called]];
    if not found {
        raise PlanError(f"there is no item named '{called}'");
    }
    return found[0];
}

impl find_person(called: str) -> Person {
    found = [root --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"there is no person named '{called}'");
    }
    return found[0];
}

impl find_team(called: str) -> Team {
    found = [root --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"there is no team named '{called}'");
    }
    return found[0];
}

impl kind_of(i: Item) -> str {
    if isinstance(i, Task) {
        return "task";
    }
    if isinstance(i, Approval) {
        return "approval";
    }
    return "milestone";
}

impl is_done(i: Item) -> bool {
    return done_memo(i, {});
}

impl done_memo(i: Item, memo: dict[str, bool]) -> bool {
    if not isinstance(i, Milestone) {
        return i.done;
    }
    key = jid(i);
    if key in memo {
        return memo[key];
    }
    memo[key] = False;
    result = True;
    for w in waits_of(i) {
        if not done_memo(wait_target(w), memo) {
            result = False;
            break;
        }
    }
    memo[key] = result;
    return result;
}

impl lead_of(i: Item) -> Person | None {
    if isinstance(i, Task) {
        found = [i <-:Leads:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl helpers_of(i: Item) -> list[Person] {
    if isinstance(i, Task) {
        return [i <-:Helps:<-];
    }
    return [];
}

impl approver_of(i: Item) -> Person | None {
    if isinstance(i, Approval) {
        found = [i <-:Approves:<-];
        if found {
            return found[0];
        }
    }
    return None;
}

impl owner_of(i: Item) -> Person | None {
    if isinstance(i, Approval) {
        return approver_of(i);
    }
    return lead_of(i);
}

impl waits_of(i: Item) -> list[Waits] {
    return [edge i ->:Waits:->];
}

impl waiters_of(i: Item) -> list[Waits] {
    return [edge i <-:Waits:<-];
}

impl wait_target(w: Waits) -> Item {
    return [w -->][0];
}

impl wait_source(w: Waits) -> Item {
    return [w <--][0];
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl check_name(kind: str, called: str) {
    if not called or called != called.strip() {
        raise PlanError(f"a {kind}'s name cannot be empty or start or end with a space");
    }
    if called.startswith("-") {
        raise PlanError(f"a {kind}'s name cannot start with '-'");
    }
}

impl add_person(called: str) -> Person {
    check_name("person", called);
    if [root --> [?:Person, name == called]] {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_name("team", called);
    if [root --> [?:Team, name == called]] {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return root ++> Team(name=called);
}

impl join_team(who: str, team_name: str) {
    p = find_person(who);
    t = find_team(team_name);
    if p in members_of(t) {
        raise PlanError(f"'{who}' is already in team '{team_name}'");
    }
    t +>:Member:+> p;
}

impl add_task(called: str, estimate: int) -> Task {
    check_name("item", called);
    if [root --> [?:Item, name == called]] {
        raise PlanError(f"there is already an item named '{called}'");
    }
    if estimate < 1 {
        raise PlanError(
            f"a task's estimate is a whole number of working days, 1 or more, not {estimate}"
        );
    }
    return root ++> Task(name=called, estimate=estimate);
}

impl add_approval(called: str, approver: str) -> Approval {
    check_name("item", called);
    if [root --> [?:Item, name == called]] {
        raise PlanError(f"there is already an item named '{called}'");
    }
    p = find_person(approver);
    a = root ++> Approval(name=called);
    p +>:Approves:+> a;
    return a;
}

impl add_milestone(called: str) -> Milestone {
    check_name("item", called);
    if [root --> [?:Item, name == called]] {
        raise PlanError(f"there is already an item named '{called}'");
    }
    return root ++> Milestone(name=called);
}

impl add_holiday(project: Project, day: str) {
    d = parse_date(day).isoformat();
    if d in project.holidays {
        raise PlanError(f"{d} is already a holiday");
    }
    project.holidays = sorted(project.holidays + [d]);
}

impl set_done(called: str, finished: bool) -> Item {
    i = find_item(called);
    if isinstance(i, Milestone) {
        raise PlanError(
            f"'{called}' is a milestone: it is done as soon as everything it waits for is done, "
            f"and cannot be marked by hand",
        );
    }
    i.done = finished;
    return i;
}

impl assign(who: str, item_name: str, role: str) {
    p = find_person(who);
    i = find_item(item_name);
    if isinstance(i, Approval) {
        raise PlanError(
            f"'{item_name}' is an approval: it has one approver and no lead or helpers"
        );
    }
    if isinstance(i, Milestone) {
        raise PlanError(f"'{item_name}' is a milestone: nobody is assigned to a milestone");
    }
    if not isinstance(i, Task) {
        raise PlanError(f"'{item_name}' cannot be assigned");
    }
    lead = lead_of(i);
    if role == "lead" {
        if lead is p {
            raise PlanError(f"'{who}' already leads '{item_name}'");
        }
        if lead is not None {
            raise PlanError(
                f"'{item_name}' already has a lead, '{lead.name}': unassign them first"
            );
        }
        p del ->:Helps:-> i;
        p +>:Leads:+> i;
    } else {
        if lead is p {
            raise PlanError(
                f"'{who}' leads '{item_name}': unassign them first to make them a helper"
            );
        }
        if p in helpers_of(i) {
            raise PlanError(f"'{who}' already helps on '{item_name}'");
        }
        p +>:Helps:+> i;
    }
}

impl unassign(who: str, item_name: str) {
    p = find_person(who);
    i = find_item(item_name);
    if not isinstance(i, Task) {
        raise PlanError(f"'{item_name}' is a {kind_of(i)}: only a task has a lead and helpers");
    }
    if lead_of(i) is not p and p not in helpers_of(i) {
        raise PlanError(f"'{who}' is not on '{item_name}'");
    }
    p del ->:Leads:-> i;
    p del ->:Helps:-> i;
}
