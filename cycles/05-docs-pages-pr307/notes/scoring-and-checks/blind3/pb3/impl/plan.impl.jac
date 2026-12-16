impl clear_plan {
    for n in [root -->] {
        del n;
    }
}

impl new_plan(called: str, start: str) -> Project {
    clear_plan();
    return root ++> Project(name=called, start=start);
}

impl read_raw(path: str) -> any {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init NAME --start DATE`");
    }
    try {
        with open(path) as f {
            return json.load(f);
        }
    } except json.JSONDecodeError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
}

impl text_of(v: any) -> str {
    if isinstance(v, str) {
        s: str = v;
        return s;
    }
    return "";
}

impl int_of(v: any) -> int {
    if isinstance(v, int) and not isinstance(v, bool) {
        n: int = v;
        return n;
    }
    return 0;
}

impl texts_of(v: any) -> list[str] {
    found: list[str] = [];
    if isinstance(v, list) {
        xs: list[any] = v;
        for x in xs {
            s = text_of(x);
            if s and s not in found {
                found.append(s);
            }
        }
    }
    return found;
}

impl records_of(v: any) -> list[dict[str, any]] {
    found: list[dict[str, any]] = [];
    if isinstance(v, list) {
        xs: list[any] = v;
        for x in xs {
            if isinstance(x, dict) {
                d: dict[str, any] = x;
                found.append(d);
            }
        }
    }
    return found;
}

impl build_plan(data: any) -> Project {
    clear_plan();
    doc: dict[str, any] = {};
    if isinstance(data, dict) {
        doc = data;
    }
    proj = root ++> Project(
        name=text_of(doc.get("project")),
        start=text_of(doc.get("start")),
        holidays=texts_of(doc.get("holidays")),
    );
    people: dict[str, Person] = {};
    for called in texts_of(doc.get("people")) {
        people[called] = root ++> Person(name=called);
    }
    for rec in records_of(doc.get("teams")) {
        called = text_of(rec.get("name"));
        if not called or [root --> [?:Team, name == called]] {
            continue;
        }
        t = root ++> Team(name=called);
        for who in texts_of(rec.get("members")) {
            if who in people {
                t +>:Member:+> people[who];
            }
        }
    }
    items: dict[str, Item] = {};
    recs = records_of(doc.get("items"));
    for rec in recs {
        called = text_of(rec.get("name"));
        if not called or called in items {
            continue;
        }
        kind = text_of(rec.get("kind"));
        done = rec.get("done") == True;
        if kind == "approval" {
            a = root ++> Approval(name=called, done=done);
            items[called] = a;
            who = text_of(rec.get("approver"));
            if who in people {
                people[who] +>:Approves:+> a;
            }
        } elif kind == "milestone" {
            items[called] = root ++> Milestone(name=called);
        } elif kind == "task" {
            tk = root ++> Task(
                name=called, done=done, estimate=max(0, int_of(rec.get("estimate")))
            );
            items[called] = tk;
            lead = text_of(rec.get("lead"));
            if lead in people {
                people[lead] +>:Leads:+> tk;
            }
            for who in texts_of(rec.get("helpers")) {
                if who in people and who != lead {
                    people[who] +>:Helps:+> tk;
                }
            }
        }
    }
    for rec in recs {
        called = text_of(rec.get("name"));
        if called not in items {
            continue;
        }
        it = items[called];
        for w in records_of(rec.get("waits")) {
            on = text_of(w.get("on"));
            if on in items and not [edge it ->:WaitsFor:-> items[on]] {
                it +>:WaitsFor(
                    gap=max(0, int_of(w.get("gap"))), reason=text_of(w.get("reason"))
                ):+> items[on];
            }
        }
    }
    return proj;
}

impl plan_data -> dict[str, any] {
    proj = the_project();
    items: list[any] = [];
    for it in all_items() {
        rec: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if isinstance(it, Task) {
            rec["estimate"] = it.estimate;
            lead = lead_of(it);
            if lead is not None {
                rec["lead"] = lead.name;
            }
            rec["helpers"] = [p.name for p in helpers_of(it)];
        }
        if isinstance(it, Approval) {
            who = approver_of(it);
            if who is not None {
                rec["approver"] = who.name;
            }
        }
        if not isinstance(it, Milestone) {
            rec["done"] = it.done;
        }
        waits: list[any] = [];
        for (on, e) in waits_of(it) {
            waits.append({"on": on.name, "gap": e.gap, "reason": e.reason});
        }
        rec["waits"] = waits;
        items.append(rec);
    }
    teams: list[any] = [];
    for t in all_teams() {
        teams.append({"name": t.name, "members": [p.name for p in members_of(t)]});
    }
    return {
        "project": proj.name,
        "start": proj.start,
        "holidays": sorted(proj.holidays),
        "people": [p.name for p in all_people()],
        "teams": teams,
        "items": items,
    };
}

impl write_plan(path: str) {
    with open(path, "w") as f {
        f.write(json.dumps(plan_data(), indent=2) + "\n");
    }
}

impl the_project -> Project {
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

impl item_named(called: str) -> Item {
    found = [root --> [?:Item, name == called]];
    if not found {
        raise PlanError(f"no item named '{called}'");
    }
    return found[0];
}

impl person_named(called: str) -> Person {
    found = [root --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"no person named '{called}'");
    }
    return found[0];
}

impl team_named(called: str) -> Team {
    found = [root --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"no team named '{called}'");
    }
    return found[0];
}

impl kind_of(it: Item) -> str {
    if isinstance(it, Approval) {
        return "approval";
    }
    if isinstance(it, Milestone) {
        return "milestone";
    }
    return "task";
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

impl by_name(xs: list[Person]) -> list[Person] {
    return sorted(xs, key=lambda (p: Person) -> str { p.name });
}

impl lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(it: Item) -> list[Person] {
    return by_name([it <-:Helps:<-]);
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

impl teams_of(p: Person) -> list[Team] {
    return sorted([p <-:Member:<-], key=lambda (t: Team) -> str { t.name });
}

impl members_of(t: Team) -> list[Person] {
    return by_name([t ->:Member:->]);
}

impl waits_of(it: Item) -> list[tuple[Item, WaitsFor]] {
    found: list[tuple[Item, WaitsFor]] = [];
    for on in sorted([it ->:WaitsFor:->], key=lambda (i: Item) -> str { i.name }) {
        for e in [edge it ->:WaitsFor:-> on] {
            found.append((on, e));
        }
    }
    return found;
}

impl waiters_of(it: Item) -> list[tuple[Item, WaitsFor]] {
    found: list[tuple[Item, WaitsFor]] = [];
    for w in sorted([it <-:WaitsFor:<-], key=lambda (i: Item) -> str { i.name }) {
        for e in [edge w ->:WaitsFor:-> it] {
            found.append((w, e));
        }
    }
    return found;
}

impl done_within(it: Item, seen: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if jid(it) in seen {
        return False;
    }
    seen.add(jid(it));
    for on in [it ->:WaitsFor:->] {
        if not done_within(on, seen) {
            return False;
        }
    }
    return True;
}

impl is_done(it: Item) -> bool {
    return done_within(it, set());
}

impl add_person(called: str) -> Person {
    if [root --> [?:Person, name == called]] {
        raise PlanError(f"there is a person named '{called}' already");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    if [root --> [?:Team, name == called]] {
        raise PlanError(f"there is a team named '{called}' already");
    }
    return root ++> Team(name=called);
}

impl join_team(p: Person, t: Team) -> bool {
    if p in [t ->:Member:->] {
        return False;
    }
    t +>:Member:+> p;
    return True;
}

impl ensure_new_item(called: str) {
    if [root --> [?:Item, name == called]] {
        raise PlanError(f"there is an item named '{called}' already");
    }
}

impl add_task(called: str, days: int) -> Task {
    ensure_new_item(called);
    return root ++> Task(name=called, estimate=days);
}

impl add_approval(called: str, approver: Person) -> Approval {
    ensure_new_item(called);
    a = root ++> Approval(name=called);
    approver +>:Approves:+> a;
    return a;
}

impl add_milestone(called: str) -> Milestone {
    ensure_new_item(called);
    return root ++> Milestone(name=called);
}

impl mark_done(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done"
        );
    }
    it.done = True;
}

impl assign(it: Item, p: Person, as_lead: bool) {
    if not isinstance(it, Task) {
        raise PlanError(
            f"'{it.name}' is {article(kind_of(it))}: only a task takes a lead or helpers"
        );
    }
    t: Task = it;
    if as_lead {
        lead = lead_of(t);
        if lead is not None and lead is not p {
            raise PlanError(f"'{t.name}' has a lead already: {lead.name}");
        }
        p del ->:Helps:-> t;
        if lead is None {
            p +>:Leads:+> t;
        }
    } else {
        if lead_of(t) is p {
            raise PlanError(f"{p.name} leads '{t.name}' already");
        }
        if p not in [t <-:Helps:<-] {
            p +>:Helps:+> t;
        }
    }
}

impl article(word: str) -> str {
    if word[0] in "aeiou" {
        return f"an {word}";
    }
    return f"a {word}";
}

impl add_wait(it: Item, on: Item, gap: int, reason: str) {
    it del ->:WaitsFor:-> on;
    it +>:WaitsFor(gap=gap, reason=reason):+> on;
}

impl add_holiday(day: str) -> bool {
    proj = the_project();
    if day in proj.holidays {
        return False;
    }
    proj.holidays.append(day);
    return True;
}
