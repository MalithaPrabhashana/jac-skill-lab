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
    if self.estimate is None {
        return 0;
    }
    return max(self.estimate, 0);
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

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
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

impl check_name(what: str, called: str) {
    if called.strip() == "" or called != called.strip() {
        raise PlanError(f"a {what} name cannot be empty or begin or end with a space: '{called}'");
    }
    if called.startswith("-") {
        raise PlanError(f"a {what} name cannot begin with '-': '{called}'");
    }
}

impl parse_day(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise PlanError(f"'{text}' is not a date; write it as YYYY-MM-DD");
    }
}

impl new_project(called: str, start: str) -> Project {
    check_name("project", called);
    parse_day(start);
    return root ++> Project(name=called, start=start);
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

impl join_team(who: Person, t: Team) {
    if who in [t ->:Member:->] {
        raise PlanError(f"{who.name} is already in team {t.name}");
    }
    t +>:Member:+> who;
}

impl leave_team(who: Person, t: Team) {
    if who not in [t ->:Member:->] {
        raise PlanError(f"{who.name} is not in team {t.name}");
    }
    t del ->:Member:-> who;
}

impl check_new_item(called: str) {
    check_name("item", called);
    if [root --> [?:Item, name == called]] {
        raise PlanError(f"there is already an item named '{called}'");
    }
}

impl add_task(called: str, days: int) -> Task {
    check_new_item(called);
    if days < 0 {
        raise PlanError(f"an estimate is a number of working days, 0 or more, not {days}");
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

impl add_holiday(day: str) {
    d = parse_day(day);
    p = project();
    text = d.isoformat();
    if text in p.holidays {
        raise PlanError(f"{text} is already a holiday");
    }
    p.holidays.append(text);
    p.holidays.sort();
}

impl is_finished(it: Item) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if jid(it) in finished_memo {
        return finished_memo[jid(it)];
    }
    on_path: set[str] = set();
    stack: list[tuple[Item, bool]] = [(it, False)];
    while stack {
        (at, expanded) = stack.pop();
        key = jid(at);
        if key in finished_memo {
            continue;
        }
        before = [at ->:Waits:->];
        if not expanded {
            on_path.add(key);
            stack.append((at, True));
            for b in before {
                if isinstance(b, Milestone)
                    and jid(b) not in finished_memo
                    and jid(b) not in on_path
                {
                    stack.append((b, False));
                }
            }
            continue;
        }
        result = True;
        for b in before {
            if isinstance(b, Milestone) {
                result = result and finished_memo.get(jid(b), False);
            } else {
                result = result and b.done;
            }
        }
        finished_memo[key] = result;
        on_path.discard(key);
    }
    return finished_memo[jid(it)];
}

impl forget_finished {
    finished_memo.clear();
}

impl mark_done(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is done as soon as everything it waits for is done, and "
            f"cannot be marked by hand",
        );
    }
    if it.done {
        raise PlanError(f"{it.name} is already done");
    }
    it.done = True;
    forget_finished();
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return approver_of(it);
    }
    return lead_of(it);
}

impl item_kinds -> list[str] {
    return ["task", "approval", "milestone"];
}

impl make_item(kind_name: str, called: str) -> Item {
    if kind_name == "task" {
        return Task(name=called);
    }
    if kind_name == "approval" {
        return Approval(name=called);
    }
    return Milestone(name=called);
}

impl read_raw(path: str) -> dict[str, any] {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init`");
    }
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    try {
        data: any = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not JSON: {e}");
    }
    if not isinstance(data, dict) {
        raise PlanError(f"{path} is not a plan: it holds no JSON object");
    }
    raw: dict[str, any] = data;
    return raw;
}

impl text_list(value: any) -> list[str] {
    out: list[str] = [];
    if isinstance(value, list) {
        for v in value {
            if isinstance(v, str) {
                out.append(v);
            }
        }
    }
    return out;
}

impl build(raw: dict[str, any]) -> Project {
    forget_finished();
    p = root ++> Project(name=str(raw.get("project", "")), start=str(raw.get("start", "")));
    p.holidays = text_list(raw.get("holidays", []));
    people: dict[str, Person] = {};
    for called in text_list(raw.get("people", [])) {
        if called not in people {
            people[called] = root ++> Person(name=called);
        }
    }
    teams_raw: any = raw.get("teams", []);
    if isinstance(teams_raw, list) {
        for t in teams_raw {
            if isinstance(t, dict) {
                team = root ++> Team(name=str(t.get("name", "")));
                for m in text_list(t.get("members", [])) {
                    if m in people {
                        team +>:Member:+> people[m];
                    }
                }
            }
        }
    }
    items: dict[str, Item] = {};
    records: list[dict[str, any]] = [];
    items_raw: any = raw.get("items", []);
    if isinstance(items_raw, list) {
        for e in items_raw {
            if isinstance(e, dict) {
                rec: dict[str, any] = e;
                records.append(rec);
            }
        }
    }
    for rec in records {
        called = str(rec.get("name", ""));
        if called in items {
            continue;
        }
        kind_name = str(rec.get("kind", "task"));
        it = root ++> make_item(kind_name, called);
        it.done = rec.get("done", False) is True;
        est: any = rec.get("estimate", None);
        if isinstance(est, int) and not isinstance(est, bool) {
            it.estimate = est;
        }
        items[called] = it;
        lead: any = rec.get("lead", None);
        if isinstance(lead, str) and lead in people {
            people[lead] +>:Leads:+> it;
        }
        for h in text_list(rec.get("helpers", [])) {
            if h in people {
                people[h] +>:Helps:+> it;
            }
        }
        appr: any = rec.get("approver", None);
        if isinstance(appr, str) and appr in people {
            people[appr] +>:Approves:+> it;
        }
    }
    for rec in records {
        called = str(rec.get("name", ""));
        waits: any = rec.get("waits_for", []);
        if not isinstance(waits, list) {
            continue;
        }
        for w in waits {
            if not isinstance(w, dict) {
                continue;
            }
            target = str(w.get("item", ""));
            if target not in items {
                continue;
            }
            gap: any = w.get("gap", 0);
            gap_days = gap if isinstance(gap, int) and not isinstance(gap, bool) else 0;
            reason: any = w.get("reason", "");
            items[called] +>:Waits(
                gap=gap_days, reason=str(reason) if reason is not None else ""
            ):+> items[target];
        }
    }
    return p;
}

impl to_raw -> dict[str, any] {
    p = project();
    items_out: list[dict[str, any]] = [];
    for it in all_items() {
        lead = lead_of(it);
        appr = approver_of(it);
        waits_out: list[dict[str, any]] = [];
        for e in [edge it ->:Waits:->] {
            target: Item = [e -->][0];
            waits_out.append({"item": target.name, "gap": e.gap, "reason": e.reason});
        }
        items_out.append({
            "name": it.name,
            "kind": it.kind(),
            "estimate": it.estimate,
            "done": it.done,
            "lead": lead.name if lead is not None else None,
            "helpers": [h.name for h in helpers_of(it)],
            "approver": appr.name if appr is not None else None,
            "waits_for": waits_out,
        });
    }
    return {
        "project": p.name,
        "start": p.start,
        "holidays": p.holidays,
        "people": [x.name for x in all_people()],
        "teams": [
            {"name": t.name, "members": [m.name for m in [t ->:Member:->]]}
            for t in all_teams()
        ],
        "items": items_out,
    };
}

impl write_raw(path: str, raw: dict[str, any]) {
    tmp = path + ".tmp";
    try {
        with open(tmp, "w") as f {
            f.write(json.dumps(raw, indent=2) + "\n");
        }
        os.replace(tmp, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl clear_plan {
    forget_finished();
    for n in [root -->] {
        del n;
    }
}

impl assign(it: Item, who: Person, role: str) {
    if isinstance(it, Milestone) {
        raise PlanError(f"{it.name} is a milestone: nobody is assigned to a milestone");
    }
    if role == "approver" {
        if not isinstance(it, Approval) {
            raise PlanError(f"{it.name} is a {it.kind()}: only an approval has an approver");
        }
        old = approver_of(it);
        if old is not None {
            old del ->:Approves:-> it;
        }
        who +>:Approves:+> it;
        return;
    }
    if isinstance(it, Approval) {
        raise PlanError(
            f"{it.name} is an approval: its one person is its approver (assign with --as approver)"
        );
    }
    lead = lead_of(it);
    if role == "lead" {
        if lead is who {
            raise PlanError(f"{who.name} already leads {it.name}");
        }
        if lead is not None {
            raise PlanError(
                f"{it.name} already has a lead, {lead.name}; a task has one lead at most (unassign "
                f"{lead.name} first)",
            );
        }
        if who in helpers_of(it) {
            who del ->:Helps:-> it;
        }
        who +>:Leads:+> it;
        return;
    }
    if lead is who {
        raise PlanError(f"{who.name} leads {it.name}; a lead is not also a helper");
    }
    if who in helpers_of(it) {
        raise PlanError(f"{who.name} already helps on {it.name}");
    }
    who +>:Helps:+> it;
}

impl unassign(it: Item, who: Person) {
    if who in [it <-:Approves:<-] {
        raise PlanError(
            f"{who.name} is the approver of {it.name}; an approval always has one (assign another "
            f"with --as approver)",
        );
    }
    if who not in [it <-:Leads:<-] and who not in [it <-:Helps:<-] {
        raise PlanError(f"{who.name} is not on {it.name}");
    }
    who del ->:Leads:-> it;
    who del ->:Helps:-> it;
}

impl open_roles(who: Person) -> list[tuple[Item, str]] {
    out: list[tuple[Item, str]] = [];
    for it in all_items() {
        if is_finished(it) {
            continue;
        }
        if who in [it <-:Leads:<-] {
            out.append((it, "lead"));
        } elif who in [it <-:Helps:<-] {
            out.append((it, "helper"));
        } elif who in [it <-:Approves:<-] {
            out.append((it, "approver"));
        }
    }
    return out;
}
