impl Item.kind -> str {
    return "item";
}

impl Item.days -> int {
    return 0;
}

impl Task.kind -> str {
    return "task";
}

impl Task.days -> int {
    return self.estimate;
}

impl Approval.kind -> str {
    return "approval";
}

impl Approval.days -> int {
    return 1;
}

impl Milestone.kind -> str {
    return "milestone";
}

impl is_date(text: str) -> bool {
    try {
        date.fromisoformat(text);
        return len(text) == 10;
    } except ValueError {
        return False;
    }
}

impl Plan.fresh(name: str, start: str, path: str) -> Plan {
    return Plan(proj=Project(name=name, start=start), path=path);
}

impl Plan.read(path: str) -> Plan {
    if not os.path.exists(path) {
        raise PlanError(
            f"no plan at {path}: start one with `planboard init NAME --start YYYY-MM-DD`"
        );
    }
    text = "";
    with open(path) as fh {
        text = fh.read();
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    if not isinstance(data, dict) {
        raise PlanError(f"{path} does not hold a plan: expected a JSON object");
    }
    plan = Plan.from_data(data);
    plan.path = path;
    return plan;
}

impl Plan.from_data(data: dict[str, any]) -> Plan {
    problems: list[str] = [];
    name = "";
    if isinstance(data.get("project"), str) and data["project"] {
        name = data["project"];
    } else {
        problems.append("the plan has no project name");
    }
    start = "";
    if isinstance(data.get("start"), str) and is_date(data["start"]) {
        start = data["start"];
    } else {
        problems.append(f"the start date {data.get('start')!r} is not a date like 2027-01-04");
    }
    plan = Plan(proj=Project(name=name, start=start), problems=problems);
    for h in as_list(data.get("holidays"), "holidays", problems) {
        if isinstance(h, str) and is_date(h) {
            plan.proj.holidays.append(h);
        } else {
            problems.append(f"the holiday {h!r} is not a date like 2027-01-04");
        }
    }
    for p in as_list(data.get("people"), "people", problems) {
        if not isinstance(p, str) or not p {
            problems.append(f"the person {p!r} has no name");
        } elif plan.person(p) is not None {
            problems.append(f"the person {p} is listed twice");
        } else {
            plan.proj +>:Holds:+> Person(name=p);
        }
    }
    teams: any = data.get("teams", {});
    if not isinstance(teams, dict) {
        problems.append("teams is not an object of team names to members");
        teams = {};
    }
    for (tname, members) in (teams as dict[str, any]).items() {
        if not tname {
            problems.append("a team has no name");
            continue;
        }
        team = plan.proj +>:Holds:+> Team(name=tname);
        for m in as_list(members, f"the members of team {tname}", problems) {
            who = plan.person(str(m));
            if who is None {
                problems.append(f"team {tname} has member {m!r}, who is not a person in the plan");
            } elif plan.has_node(plan.members(team), who) {
                problems.append(f"team {tname} lists {m} twice");
            } else {
                team +>:Member:+> who;
            }
        }
    }
    raw_items: list[dict[str, any]] = [];
    for r in as_list(data.get("items"), "items", problems) {
        if not isinstance(r, dict) {
            problems.append(f"the item {r!r} is not an object");
            continue;
        }
        rd: dict[str, any] = r;
        iname = rd.get("name");
        if not isinstance(iname, str) or not iname {
            problems.append(f"an item has no name: {json.dumps(r)}");
            continue;
        }
        if plan.item(iname) is not None {
            problems.append(f"the item {iname} is listed twice");
            continue;
        }
        kind = rd.get("kind");
        done = rd.get("done", False) == True;
        it: Item | None = None;
        if kind == "task" {
            est = rd.get("estimate");
            if not isinstance(est, int) or isinstance(est, bool) or est < 1 {
                problems.append(
                    f"task {iname} needs an estimate of 1 working day or more, and has {est!r}"
                );
                est = 1;
            }
            if "approver" in rd {
                problems.append(f"task {iname} has an approver: only approvals have one");
            }
            it = Task(name=iname, done=done, estimate=est);
        } elif kind == "approval" {
            if "estimate" in rd {
                problems.append(
                    f"approval {iname} has an estimate: an approval always takes 1 working day"
                );
            }
            if not rd.get("approver") {
                problems.append(f"approval {iname} has no approver");
            }
            for role in ["lead", "helpers"] {
                if rd.get(role) {
                    problems.append(
                        f"approval {iname} has a {role.rstrip('s')}: an approval has only its "
                        f"approver",
                    );
                }
            }
            it = Approval(name=iname, done=done);
        } elif kind == "milestone" {
            if "estimate" in rd {
                problems.append(f"milestone {iname} has an estimate: a milestone takes no time");
            }
            for role in ["lead", "helpers", "approver"] {
                if rd.get(role) {
                    problems.append(
                        f"milestone {iname} has people ({role}): a milestone has nobody assigned"
                    );
                }
            }
            if "done" in rd {
                problems.append(
                    f"milestone {iname} is marked done by hand: a milestone is done when what it "
                    f"waits for is",
                );
            }
            it = Milestone(name=iname);
        } else {
            problems.append(
                f"item {iname} has kind {kind!r}: it must be task, approval or milestone"
            );
            continue;
        }
        if it is not None {
            plan.proj +>:Holds:+> it;
            raw_items.append(rd);
        }
    }
    for rd in raw_items {
        nm: str = rd["name"];
        it = plan.item(nm);
        if it is None {
            continue;
        }
        if isinstance(it, Milestone) {
            continue;
        }
        people: list[tuple[str, any]] = [];
        if isinstance(it, Approval) {
            people.append(("approver", rd.get("approver")));
        } else {
            people.append(("lead", rd.get("lead")));
            for h in as_list(rd.get("helpers", []), f"the helpers of {nm}", problems) {
                people.append(("helper", h));
            }
        }
        for (role, named) in people {
            if named is None {
                continue;
            }
            pp = plan.person(str(named));
            if pp is None {
                problems.append(
                    f"{it.kind()} {nm} names {named!r} as {role}, who is not a person in the plan"
                );
            } elif plan.role_of(pp, it) is not None {
                problems.append(f"{it.kind()} {nm} names {named} twice");
            } else {
                pp +>:Works(role=role):+> it;
            }
        }
    }
    for rd in raw_items {
        nm: str = rd["name"];
        it = plan.item(nm);
        if it is None {
            continue;
        }
        for wraw in as_list(rd.get("waits", []), f"the waits of {nm}", problems) {
            if not isinstance(wraw, dict) {
                problems.append(f"item {nm} has a wait that is not an object: {wraw!r}");
                continue;
            }
            wd: dict[str, any] = wraw;
            on = wd.get("on");
            target = plan.item(str(on)) if isinstance(on, str) else None;
            if target is None {
                problems.append(f"item {nm} waits for {on!r}, which is not an item in the plan");
                continue;
            }
            gap = wd.get("gap", 0);
            if not isinstance(gap, int) or isinstance(gap, bool) or gap < 0 {
                problems.append(
                    f"the wait of {nm} for {on} has gap {gap!r}: it must be 0 or more working days"
                );
                gap = 0;
            }
            reason = wd.get("reason", "");
            if plan.has_node(plan.prereqs(it), target) {
                problems.append(f"item {nm} waits for {on} twice");
                continue;
            }
            it +>:Waits(gap=gap, reason=str(reason or "")):+> target;
        }
    }
    return plan;
}

impl Plan.to_data -> dict[str, any] {
    items: list[any] = [];
    for it in self.items() {
        d: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            d["estimate"] = it.estimate;
            lead = self.lead(it);
            if lead is not None {
                d["lead"] = lead.name;
            }
            helpers = [p.name for p in self.helpers(it)];
            if helpers {
                d["helpers"] = helpers;
            }
        }
        if isinstance(it, Approval) {
            ap = self.lead(it);
            if ap is not None {
                d["approver"] = ap.name;
            }
        }
        if not isinstance(it, Milestone) {
            d["done"] = it.done;
        }
        waits: list[any] = [];
        for e in [edge it ->:Waits:->] {
            w: dict[str, any] = {"on": self.target(e).name};
            if e.gap {
                w["gap"] = e.gap;
            }
            if e.reason {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
        d["waits"] = waits;
        items.append(d);
    }
    teams: dict[str, any] = {};
    for t in self.teams() {
        teams[t.name] = [p.name for p in self.members(t)];
    }
    return {
        "project": self.proj.name,
        "start": self.proj.start,
        "holidays": self.proj.holidays,
        "people": [p.name for p in self.people()],
        "teams": teams,
        "items": items,
    };
}

impl Plan.save {
    with open(self.path, "w") as fh {
        fh.write(json.dumps(self.to_data(), indent=2) + "\n");
    }
}

impl Plan.strict -> Plan {
    if self.problems {
        shown = "\n".join([f"  {p}" for p in self.problems[:5]]);
        more = f"\n  ... and {len(self.problems) - 5} more" if len(self.problems) > 5 else "";
        raise PlanError(
            f"{self.path} has problems; run `planboard check` for the whole list:\n{shown}{more}"
        );
    }
    return self;
}

impl Plan.has_node(among: list[any], one: any) -> bool {
    return jid(one) in [jid(n) for n in among];
}

impl Plan.items -> list[Item] {
    return [self.proj ->:Holds:-> [?:Item]];
}

impl Plan.people -> list[Person] {
    return [self.proj ->:Holds:-> [?:Person]];
}

impl Plan.teams -> list[Team] {
    return [self.proj ->:Holds:-> [?:Team]];
}

impl Plan.item(called: str) -> Item | None {
    found = [self.proj ->:Holds:-> [?:Item, name == called]];
    return found[0] if found else None;
}

impl Plan.person(called: str) -> Person | None {
    found = [self.proj ->:Holds:-> [?:Person, name == called]];
    return found[0] if found else None;
}

impl Plan.team(called: str) -> Team | None {
    found = [self.proj ->:Holds:-> [?:Team, name == called]];
    return found[0] if found else None;
}

impl Plan.need_item(called: str) -> Item {
    it = self.item(called);
    if it is None {
        raise PlanError(f"there is no item called {called!r}");
    }
    return it;
}

impl Plan.need_person(called: str) -> Person {
    p = self.person(called);
    if p is None {
        raise PlanError(f"there is no person called {called!r}");
    }
    return p;
}

impl Plan.need_team(called: str) -> Team {
    t = self.team(called);
    if t is None {
        raise PlanError(f"there is no team called {called!r}");
    }
    return t;
}

impl Plan.members(t: Team) -> list[Person] {
    return [t ->:Member:->];
}

impl Plan.teams_of(p: Person) -> list[Team] {
    return [p <-:Member:<-];
}

impl Plan.lead(it: Item) -> Person | None {
    found = [it <-:Works:role != "helper":<-];
    return found[0] if found else None;
}

impl Plan.helpers(it: Item) -> list[Person] {
    return [it <-:Works:role == "helper":<-];
}

impl Plan.role_of(p: Person, it: Item) -> str | None {
    for e in [edge p ->:Works:-> it] {
        return e.role;
    }
    return None;
}

impl Plan.work_of(p: Person) -> list[Item] {
    return [p ->:Works:->];
}

impl Plan.target(e: Waits) -> Item {
    return [e --> [?:Item]][0];
}

impl Plan.source(e: Waits) -> Item {
    return [e <-- [?:Item]][0];
}

impl Plan.prereqs(it: Item) -> list[Item] {
    return [it ->:Waits:->];
}

impl Plan.dependents(it: Item) -> list[Item] {
    return [it <-:Waits:<-];
}

impl Plan.is_done(it: Item) -> bool {
    return self.done_guarded(it, set());
}

impl Plan.done_guarded(it: Item, seen: set[str]) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    if jid(it) in seen {
        return False;
    }
    seen.add(jid(it));
    for p in self.prereqs(it) {
        if not self.done_guarded(p, seen) {
            return False;
        }
    }
    return True;
}

impl Plan.add_item(it: Item) -> Item {
    if self.item(it.name) is not None {
        raise PlanError(f"there is already an item called {it.name!r}");
    }
    self.proj +>:Holds:+> it;
    return it;
}

impl Plan.add_person(called: str) -> Person {
    if self.person(called) is not None {
        raise PlanError(f"there is already a person called {called!r}");
    }
    return self.proj +>:Holds:+> Person(name=called);
}

impl Plan.add_team(called: str) -> Team {
    if self.team(called) is not None {
        raise PlanError(f"there is already a team called {called!r}");
    }
    return self.proj +>:Holds:+> Team(name=called);
}

impl Plan.join(p: Person, t: Team) {
    if self.has_node(self.members(t), p) {
        raise PlanError(f"{p.name} is in team {t.name} already");
    }
    t +>:Member:+> p;
}

impl Plan.assign(p: Person, it: Item, role: str) {
    if not isinstance(it, Task) {
        raise PlanError(
            f"{it.name} is {'an' if isinstance(it, Approval) else 'a'} {it.kind()}: only tasks "
            f"take a lead or helpers",
        );
    }
    now = self.role_of(p, it);
    if now is not None {
        raise PlanError(f"{p.name} is on {it.name} already, as {now}");
    }
    if role == "lead" {
        lead = self.lead(it);
        if lead is not None {
            raise PlanError(f"{it.name} has a lead already: {lead.name}");
        }
    }
    p +>:Works(role=role):+> it;
}

impl Plan.unassign(p: Person, it: Item) {
    if self.role_of(p, it) is None {
        raise PlanError(f"{p.name} is not on {it.name}");
    }
    if isinstance(it, Approval) {
        raise PlanError(
            f"{p.name} is the approver of {it.name}, and an approval keeps exactly one"
        );
    }
    p del ->:Works:-> it;
}

impl Plan.mark_done(it: Item) {
    if isinstance(it, Milestone) {
        raise PlanError(
            f"{it.name} is a milestone: it is done when everything it waits for is done"
        );
    }
    if it.done {
        raise PlanError(f"{it.name} is done already");
    }
    it.done = True;
}

impl as_list(value: any, what: str, problems: list[str]) -> list[any] {
    if value is None {
        return [];
    }
    if not isinstance(value, list) {
        problems.append(f"{what} is not a list");
        return [];
    }
    return value;
}

impl Plan.add_wait(it: Item, before: Item, gap: int, reason: str) -> Waits {
    if jid(it) == jid(before) {
        raise PlanError(
            f"{it.name} cannot wait for itself: that is a loop ({it.name} -> {it.name})"
        );
    }
    if self.has_node(self.prereqs(it), before) {
        raise PlanError(f"{it.name} waits for {before.name} already");
    }
    it +>:Waits(gap=gap, reason=reason):+> before;
    return [edge it ->:Waits:-> before][0];
}

impl Plan.remove_wait(it: Item, before: Item) {
    if not self.has_node(self.prereqs(it), before) {
        raise PlanError(f"{it.name} does not wait for {before.name}");
    }
    it del ->:Waits:-> before;
}
