impl is_date(text: str) -> bool {
    if len(text) != 10 {
        return False;
    }
    try {
        date.fromisoformat(text);
    } except ValueError {
        return False;
    }
    return True;
}

impl is_count(value: any, least: int) -> bool {
    return isinstance(value, int) and not isinstance(value, bool) and value >= least;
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

impl reset {
    for n in [root -->] {
        root del --> n;
    }
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("no plan is loaded");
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

impl find_person(called: str) -> Person | None {
    found = [root --> [?:Person, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl find_team(called: str) -> Team | None {
    found = [root --> [?:Team, name == called]];
    if found {
        return found[0];
    }
    return None;
}

impl item(called: str) -> Item {
    found = find_item(called);
    if found is None {
        raise PlanError(f"no item named '{called}'");
    }
    return found;
}

impl person(called: str) -> Person {
    found = find_person(called);
    if found is None {
        raise PlanError(f"no person named '{called}'");
    }
    return found;
}

impl team(called: str) -> Team {
    found = find_team(called);
    if found is None {
        raise PlanError(f"no team named '{called}'");
    }
    return found;
}

impl waits_of(it: Item) -> list[WaitsFor] {
    return [edge it ->:WaitsFor:->];
}

impl waiters_of(it: Item) -> list[WaitsFor] {
    return [edge it <-:WaitsFor:<-];
}

impl wait_target(e: WaitsFor) -> Item {
    return [e -->][0];
}

impl wait_source(e: WaitsFor) -> Item {
    return [e <--][0];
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

impl approvers_of(it: Item) -> list[Person] {
    return [it <-:Approves:<-];
}

impl owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        found = approvers_of(it);
        if found {
            return found[0];
        }
        return None;
    }
    return lead_of(it);
}

impl members_of(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl done_map -> dict[str, bool] {
    state: dict[str, bool] = {};
    milestones: list[Item] = [];
    for it in items() {
        if isinstance(it, Milestone) {
            state[it.name] = False;
            milestones.append(it);
        } else {
            state[it.name] = it.done;
        }
    }
    changed = True;
    while changed {
        changed = False;
        for m in milestones {
            if not state[m.name] and all(state[wait_target(e).name] for e in waits_of(m)) {
                state[m.name] = True;
                changed = True;
            }
        }
    }
    return state;
}

impl new_plan(name: str, start: str) {
    reset();
    root ++> Project(name=name, start=start, holidays=[]);
}

impl names_text(names: list[str]) -> str {
    return ", ".join(names) if names else "nobody";
}

impl loop_text(loop: list[str]) -> str {
    steps: list[str] = [];
    for (i, name) in enumerate(loop) {
        steps.append(f"{name} waits for {loop[(i + 1) % len(loop)]}");
    }
    return ", ".join(steps);
}

impl wait_graph -> dict[str, list[str]] {
    graph_of: dict[str, list[str]] = {};
    for it in items() {
        graph_of[it.name] = [wait_target(e).name for e in waits_of(it)];
    }
    return graph_of;
}

impl reach_from(start: str, graph_of: dict[str, list[str]]) -> dict[str, str] {
    parent: dict[str, str] = {};
    queue: list[str] = list(graph_of.get(start, []));
    for nxt in queue {
        if nxt not in parent {
            parent[nxt] = start;
        }
    }
    i = 0;
    while i < len(queue) {
        cur = queue[i];
        i += 1;
        for nxt in graph_of.get(cur, []) {
            if nxt not in parent {
                parent[nxt] = cur;
                queue.append(nxt);
            }
        }
    }
    return parent;
}

impl loops_in(graph_of: dict[str, list[str]]) -> list[list[str]] {
    reach: dict[str, dict[str, str]] = {};
    for name in graph_of {
        reach[name] = reach_from(name, graph_of);
    }
    placed: set[str] = set();
    seen: set[str] = set();
    loops: list[list[str]] = [];
    for name in sorted(graph_of) {
        if name in placed or name not in reach[name] {
            continue;
        }
        group = {n for n in graph_of if n in reach[name] and name in reach[n]};
        placed.update(group);
        inside = {n: [m for m in graph_of[n] if m in group] for n in group};
        for u in sorted(group) {
            for v in inside[u] {
                cycle = [u];
                if v != u {
                    parent = reach_from(v, inside);
                    back: list[str] = [];
                    cur = u;
                    while cur != v {
                        cur = parent[cur];
                        back.append(cur);
                    }
                    back.reverse();
                    cycle = [u] + back;
                }
                first = cycle.index(min(cycle));
                cycle = cycle[first:] + cycle[:first];
                key = "\n".join(cycle);
                if key not in seen {
                    seen.add(key);
                    loops.append(cycle);
                }
            }
        }
    }
    return loops;
}

impl wait_loops -> list[list[str]] {
    return loops_in(wait_graph());
}

impl rule_problems -> list[Problem] {
    found: list[Problem] = [];
    for it in items() {
        lead = lead_of(it);
        helpers = [p.name for p in helpers_of(it)];
        approvers = [p.name for p in approvers_of(it)];
        if isinstance(it, Approval) {
            if not approvers {
                found.append(Problem(f"approval '{it.name}' has no approver"));
            } elif len(approvers) > 1 {
                found.append(
                    Problem(
                        f"approval '{it.name}' has {len(approvers)} approvers "
                        f"({names_text(approvers)}); it needs exactly one",
                    ),
                );
            }
            if it.estimate is not None {
                found.append(
                    Problem(
                        f"approval '{it.name}' has an estimate; an approval always takes 1 working "
                        f"day",
                    ),
                );
            }
            if lead is not None or helpers {
                found.append(
                    Problem(
                        f"approval '{it.name}' has a lead or helpers; an approval has only its "
                        f"approver",
                    ),
                );
            }
        } elif isinstance(it, Milestone) {
            on_it: list[str] = [];
            if lead is not None {
                on_it.append(f"lead {lead.name}");
            }
            if helpers {
                on_it.append(f"helpers {names_text(helpers)}");
            }
            if approvers {
                on_it.append(f"approver {names_text(approvers)}");
            }
            if on_it {
                found.append(
                    Problem(
                        f"milestone '{it.name}' has people on it ({'; '.join(on_it)}); a milestone "
                        f"has nobody assigned",
                    ),
                );
            }
            if it.estimate is not None {
                found.append(
                    Problem(f"milestone '{it.name}' has an estimate; a milestone takes no time")
                );
            }
            if it.done {
                found.append(
                    Problem(
                        f"milestone '{it.name}' is marked done by hand; a milestone is done when "
                        f"everything it waits for is done",
                    ),
                );
            }
        } elif approvers {
            found.append(
                Problem(
                    f"task '{it.name}' has an approver ({names_text(approvers)}); only approvals "
                    f"have one",
                ),
            );
        }
    }
    for loop in wait_loops() {
        found.append(Problem(f"loop: {loop_text(loop)}"));
    }
    return found;
}

impl entry_name(value: any) -> str | None {
    if isinstance(value, str) and value.strip() {
        return value;
    }
    if isinstance(value, dict) {
        called = value.get("name");
        if isinstance(called, str) and called.strip() {
            return called;
        }
    }
    return None;
}

impl load_project(doc: dict[str, any], problems: list[Problem]) {
    pname = "";
    pstart = "";
    proj = doc.get("project");
    if isinstance(proj, dict) {
        n = proj.get("name");
        if isinstance(n, str) and n.strip() {
            pname = n;
        } else {
            problems.append(Problem("the project has no name", True));
        }
        s = proj.get("start");
        if isinstance(s, str) and is_date(s) {
            pstart = s;
        } else {
            problems.append(
                Problem(f"the project start date {json.dumps(s)} is not a date (YYYY-MM-DD)", True)
            );
        }
    } else {
        problems.append(Problem("the file has no project", True));
    }
    holidays: list[str] = [];
    hs = doc.get("holidays", []);
    if isinstance(hs, list) {
        for h in hs {
            if isinstance(h, str) and is_date(h) {
                if h not in holidays {
                    holidays.append(h);
                }
            } else {
                problems.append(
                    Problem(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)", True)
                );
            }
        }
    } else {
        problems.append(Problem("holidays must be a list of dates", True));
    }
    root ++> Project(name=pname, start=pstart or "2000-01-03", holidays=sorted(holidays));
}

impl load_people(doc: dict[str, any], problems: list[Problem]) {
    ps = doc.get("people", []);
    if not isinstance(ps, list) {
        problems.append(Problem("people must be a list of names", True));
        return;
    }
    for p in ps {
        called = entry_name(p);
        if called is None {
            problems.append(Problem(f"a person has no name: {json.dumps(p)}", True));
        } elif find_person(called) is not None {
            problems.append(Problem(f"person '{called}' is listed twice", True));
        } else {
            root ++> Person(name=called);
        }
    }
}

impl load_teams(doc: dict[str, any], problems: list[Problem]) {
    ts = doc.get("teams", []);
    if not isinstance(ts, list) {
        problems.append(Problem("teams must be a list", True));
        return;
    }
    for t in ts {
        called = entry_name(t);
        if called is None {
            problems.append(Problem(f"a team has no name: {json.dumps(t)}", True));
            continue;
        }
        if find_team(called) is not None {
            problems.append(Problem(f"team '{called}' is listed twice", True));
            continue;
        }
        tm = root ++> Team(name=called);
        members: any = t.get("members", []) if isinstance(t, dict) else [];
        if not isinstance(members, list) {
            problems.append(
                Problem(f"the members of team '{called}' must be a list of names", True)
            );
            continue;
        }
        for m in members {
            who = entry_name(m);
            if who is None {
                problems.append(
                    Problem(f"team '{called}' has a member with no name: {json.dumps(m)}", True)
                );
                continue;
            }
            p = find_person(who);
            if p is None {
                problems.append(
                    Problem(
                        f"team '{called}' has member '{who}', who is not a person in the plan", True
                    ),
                );
            } elif p not in members_of(tm) {
                tm +>:Member:+> p;
            }
        }
    }
}

impl load_item(raw: any, problems: list[Problem]) -> Item | None {
    if not isinstance(raw, dict) {
        problems.append(Problem(f"an item is not an object: {json.dumps(raw)}", True));
        return None;
    }
    called = entry_name(raw);
    if called is None {
        problems.append(Problem(f"an item has no name: {json.dumps(raw)}", True));
        return None;
    }
    if find_item(called) is not None {
        problems.append(Problem(f"item '{called}' is listed twice", True));
        return None;
    }
    kind = raw.get("kind");
    est = raw.get("estimate");
    estimate: int | None = None;
    if est is not None {
        if is_count(est, 1) {
            estimate = est;
        } else {
            problems.append(
                Problem(
                    f"item '{called}' has estimate {json.dumps(est)}; an estimate is a whole "
                    f"number of working days, 1 or more",
                    True,
                ),
            );
        }
    }
    finished = raw.get("done", False);
    if not isinstance(finished, bool) {
        problems.append(
            Problem(
                f"item '{called}' has done {json.dumps(finished)}; it must be true or false", True
            ),
        );
        finished = False;
    }
    if kind == "task" {
        if est is None {
            problems.append(Problem(f"task '{called}' has no estimate", True));
        }
        return root ++> Task(name=called, done=finished, estimate=estimate);
    }
    if kind == "approval" {
        return root ++> Approval(name=called, done=finished, estimate=estimate);
    }
    if kind == "milestone" {
        return root ++> Milestone(name=called, done=finished, estimate=estimate);
    }
    problems.append(
        Problem(
            f"item '{called}' has kind {json.dumps(kind)}; the kinds are task, approval and "
            f"milestone",
            True,
        ),
    );
    return None;
}

impl load_people_on(it: Item, raw: dict[str, any], problems: list[Problem]) {
    for (field, role) in [("lead", "lead"), ("approver", "approver")] {
        who = raw.get(field);
        if who is None {
            continue;
        }
        if not isinstance(who, str) {
            problems.append(
                Problem(f"item '{it.name}' has {role} {json.dumps(who)}; it must be a name", True)
            );
            continue;
        }
        p = find_person(who);
        if p is None {
            problems.append(
                Problem(
                    f"item '{it.name}' has {role} '{who}', who is not a person in the plan", True
                ),
            );
        } elif role == "lead" {
            p +>:Leads:+> it;
        } else {
            p +>:Approves:+> it;
        }
    }
    helpers = raw.get("helpers", []);
    if not isinstance(helpers, list) {
        problems.append(Problem(f"the helpers of item '{it.name}' must be a list of names", True));
        return;
    }
    for h in helpers {
        who = entry_name(h);
        p: Person | None = find_person(who) if who is not None else None;
        if p is None {
            problems.append(
                Problem(
                    f"item '{it.name}' has helper "
                    f"{repr(who) if who is not None else json.dumps(h)}, who is not a person in "
                    f"the plan",
                    True,
                ),
            );
        } elif p not in helpers_of(it) {
            p +>:Helps:+> it;
        }
    }
}

impl load_waits(it: Item, raw: dict[str, any], problems: list[Problem]) {
    waits = raw.get("waits_for", []);
    if not isinstance(waits, list) {
        problems.append(Problem(f"the waits_for of item '{it.name}' must be a list", True));
        return;
    }
    for w in waits {
        target = entry_name(w) if isinstance(w, str) else None;
        gap: any = 0;
        reason: any = "";
        if isinstance(w, dict) {
            other = w.get("item");
            target = other if isinstance(other, str) and other.strip() else None;
            gap = w.get("gap", 0);
            reason = w.get("reason", "");
        }
        if target is None {
            problems.append(
                Problem(f"item '{it.name}' waits for {json.dumps(w)}, which names no item", True)
            );
            continue;
        }
        other_item = find_item(target);
        if other_item is None {
            problems.append(
                Problem(
                    f"item '{it.name}' waits for '{target}', which is not an item in the plan", True
                ),
            );
            continue;
        }
        if not is_count(gap, 0) {
            problems.append(
                Problem(
                    f"the wait of '{it.name}' for '{target}' has gap {json.dumps(gap)}; a gap is a "
                    f"whole number of working days, 0 or more",
                    True,
                ),
            );
            gap = 0;
        }
        if reason is None {
            reason = "";
        }
        if not isinstance(reason, str) {
            problems.append(
                Problem(
                    f"the wait of '{it.name}' for '{target}' has reason {json.dumps(reason)}; it "
                    f"must be text",
                    True,
                ),
            );
            reason = "";
        }
        if other_item in [it ->:WaitsFor:->] {
            problems.append(
                Problem(f"item '{it.name}' waits for '{target}' twice; the first is kept")
            );
            continue;
        }
        it +>:WaitsFor(gap=gap, reason=reason):+> other_item;
    }
}

impl load_text(text: str) -> list[Problem] {
    reset();
    problems: list[Problem] = [];
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        problems.append(Problem(f"the file is not valid JSON: {e}", True));
        return problems;
    }
    if not isinstance(raw, dict) {
        problems.append(Problem("the file does not hold a plan (a JSON object)", True));
        return problems;
    }
    doc: dict[str, any] = raw;
    load_project(doc, problems);
    load_people(doc, problems);
    load_teams(doc, problems);
    raws = doc.get("items", []);
    if not isinstance(raws, list) {
        problems.append(Problem("items must be a list", True));
        return problems;
    }
    made: list[tuple[Item, dict[str, any]]] = [];
    for r in raws {
        it = load_item(r, problems);
        if it is not None and isinstance(r, dict) {
            made.append((it, r));
        }
    }
    for (it, r) in made {
        load_people_on(it, r, problems);
        load_waits(it, r, problems);
    }
    problems.extend(rule_problems());
    return problems;
}

impl read_text(path: str) -> str {
    try {
        with open(path, encoding="utf-8") as f {
            return f.read();
        }
    } except FileNotFoundError {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init NAME START`");
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
}

impl open_plan(path: str) {
    problems = load_text(read_text(path));
    fatal = [p for p in problems if p.fatal];
    if fatal {
        raise PlanError(
            f"{path} cannot be read as a plan ({len(fatal)} "
            f"problem{'s' if len(fatal) != 1 else ''}, the first: {fatal[0].text}); run `planboard "
            f"check` to see them all",
        );
    }
}

impl plan_doc -> dict[str, any] {
    proj = project();
    out_items: list[dict[str, any]] = [];
    for it in items() {
        row: dict[str, any] = {"name": it.name, "kind": kind_of(it)};
        if it.estimate is not None {
            row["estimate"] = it.estimate;
        }
        if it.done {
            row["done"] = True;
        }
        lead = lead_of(it);
        if lead is not None {
            row["lead"] = lead.name;
        }
        helpers = [p.name for p in helpers_of(it)];
        if helpers {
            row["helpers"] = helpers;
        }
        approvers = approvers_of(it);
        if approvers {
            row["approver"] = approvers[0].name;
        }
        waits: list[dict[str, any]] = [];
        for e in waits_of(it) {
            w: dict[str, any] = {"item": wait_target(e).name};
            if e.gap {
                w["gap"] = e.gap;
            }
            if e.reason {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
        if waits {
            row["waits_for"] = waits;
        }
        out_items.append(row);
    }
    return {
        "planboard": 1,
        "project": {"name": proj.name, "start": proj.start},
        "holidays": list(proj.holidays),
        "people": [p.name for p in people()],
        "teams": [{"name": t.name, "members": [p.name for p in members_of(t)]} for t in teams()],
        "items": out_items,
    };
}

impl save_plan(path: str) {
    text = json.dumps(plan_doc(), indent=2) + "\n";
    tmp = path + ".tmp";
    try {
        with open(tmp, "w", encoding="utf-8") as f {
            f.write(text);
        }
        os.replace(tmp, path);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl check_new_name(called: str, what: str) {
    if not called.strip() {
        raise PlanError(f"a {what} needs a name");
    }
}

impl add_person(called: str) -> Person {
    check_new_name(called, "person");
    if find_person(called) is not None {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return root ++> Person(name=called);
}

impl add_team(called: str) -> Team {
    check_new_name(called, "team");
    if find_team(called) is not None {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return root ++> Team(name=called);
}

impl join_team(who: str, called: str) -> bool {
    p = person(who);
    t = team(called);
    if p in members_of(t) {
        return False;
    }
    t +>:Member:+> p;
    return True;
}

impl leave_team(who: str, called: str) -> bool {
    p = person(who);
    t = team(called);
    if p not in members_of(t) {
        return False;
    }
    t del ->:Member:-> p;
    return True;
}

impl add_item(kind: str, called: str, estimate: int | None, approver: str | None) -> Item {
    check_new_name(called, "item");
    if find_item(called) is not None {
        raise PlanError(f"there is already an item named '{called}'");
    }
    if kind == "task" {
        if estimate is None or estimate < 1 {
            raise PlanError("a task needs an estimate of 1 working day or more");
        }
        return root ++> Task(name=called, estimate=estimate);
    }
    if kind == "approval" {
        if approver is None {
            raise PlanError("an approval needs exactly one approver");
        }
        p = person(approver);
        it = root ++> Approval(name=called);
        p +>:Approves:+> it;
        return it;
    }
    if kind == "milestone" {
        return root ++> Milestone(name=called);
    }
    raise PlanError(f"there is no kind of item called '{kind}'");
}

impl add_holiday(day: str) -> bool {
    proj = project();
    if day in proj.holidays {
        return False;
    }
    proj.holidays = sorted(proj.holidays + [day]);
    return True;
}

impl set_done(called: str, finished: bool) -> Item {
    it = item(called);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{called}' is a milestone; it is done as soon as everything it waits for is done"
        );
    }
    it.done = finished;
    return it;
}

impl assign(called: str, who: str, role: str) -> str {
    it = item(called);
    p = person(who);
    if isinstance(it, Milestone) {
        raise PlanError(f"'{called}' is a milestone; nobody is assigned to a milestone");
    }
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(
                f"'{called}' is an approval; it has one approver and no lead or helpers (use "
                f"--approver)",
            );
        }
        for old in approvers_of(it) {
            old del ->:Approves:-> it;
        }
        p +>:Approves:+> it;
        return f"{who} is now the approver of {called}";
    }
    if role == "approver" {
        raise PlanError(f"'{called}' is a task; only approvals have an approver");
    }
    if role == "lead" {
        lead = lead_of(it);
        if lead is not None and lead.name != who {
            raise PlanError(f"'{called}' already has a lead, {lead.name}; unassign them first");
        }
        if p in helpers_of(it) {
            p del ->:Helps:-> it;
        }
        if lead is None {
            p +>:Leads:+> it;
        }
        return f"{who} leads {called}";
    }
    lead = lead_of(it);
    if lead is not None and lead.name == who {
        raise PlanError(f"{who} already leads '{called}'; a lead is not also a helper");
    }
    if p not in helpers_of(it) {
        p +>:Helps:+> it;
    }
    return f"{who} helps on {called}";
}

impl unassign(called: str, who: str) -> bool {
    it = item(called);
    p = person(who);
    on = p in [it <-:Leads:<-] or p in helpers_of(it) or p in approvers_of(it);
    if not on {
        return False;
    }
    if isinstance(it, Approval) and p in approvers_of(it) {
        raise PlanError(
            f"'{called}' is an approval and needs its approver; give it another with `assign "
            f"{called} PERSON --approver`",
        );
    }
    p del --> it;
    return True;
}

impl loop_through(waiter: str, on: str) -> list[str] | None {
    if waiter == on {
        return [waiter];
    }
    parent = reach_from(on, wait_graph());
    if waiter not in parent {
        return None;
    }
    back: list[str] = [];
    cur = waiter;
    while cur != on {
        cur = parent[cur];
        back.append(cur);
    }
    back.reverse();
    return [waiter] + back;
}

impl add_wait(waiter: str, on: str, gap: int | None, reason: str | None) -> WaitsFor {
    it = item(waiter);
    other = item(on);
    if gap is not None and gap < 0 {
        raise PlanError("a gap is a whole number of working days, 0 or more");
    }
    for e in waits_of(it) {
        if wait_target(e) == other {
            if gap is not None {
                e.gap = gap;
            }
            if reason is not None {
                e.reason = reason;
            }
            return e;
        }
    }
    loop = loop_through(waiter, on);
    if loop is not None {
        if len(loop) == 1 {
            raise PlanError(f"'{waiter}' cannot wait for itself");
        }
        raise PlanError(
            f"'{waiter}' cannot wait for '{on}': that would make a loop: {loop_text(loop)}"
        );
    }
    it +>:WaitsFor(gap=gap or 0, reason=reason or ""):+> other;
    return waits_of(it)[-1];
}

impl remove_wait(waiter: str, on: str) -> bool {
    it = item(waiter);
    other = item(on);
    if other not in [it ->:WaitsFor:->] {
        return False;
    }
    it del ->:WaitsFor:-> other;
    return True;
}
