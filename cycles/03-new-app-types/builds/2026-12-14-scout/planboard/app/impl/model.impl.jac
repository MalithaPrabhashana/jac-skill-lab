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
    if self.estimate is None {
        return 0;
    }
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

impl Milestone.days -> int {
    return 0;
}

impl Plan.item(name: str) -> Item {
    if name not in self.items {
        raise PlanError(f"no item named '{name}'");
    }
    return self.items[name];
}

impl Plan.person(name: str) -> Person {
    if name not in self.people {
        raise PlanError(f"no person named '{name}'");
    }
    return self.people[name];
}

impl Plan.team(name: str) -> Team {
    if name not in self.teams {
        raise PlanError(f"no team named '{name}'");
    }
    return self.teams[name];
}

impl Plan.what_is(name: str) -> str {
    if name in self.items {
        return f"item ({self.items[name].kind()})";
    }
    if name in self.people {
        return "person";
    }
    if name in self.teams {
        return "team";
    }
    return "";
}

impl Plan.lead_of(it: Item) -> Person | None {
    leads = [it <-:Leads:<-];
    if leads {
        return leads[0];
    }
    return None;
}

impl Plan.helpers_of(it: Item) -> list[Person] {
    return [it <-:Helps:<-];
}

impl Plan.approver_of(it: Item) -> Person | None {
    approvers = [it <-:Approves:<-];
    if approvers {
        return approvers[0];
    }
    return None;
}

impl Plan.owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return self.approver_of(it);
    }
    return self.lead_of(it);
}

impl Plan.teams_of(who: Person) -> list[Team] {
    return [who <-:Member:<-];
}

impl Plan.members_of(group: Team) -> list[Person] {
    return [group ->:Member:->];
}

impl Plan.done_states -> dict[str, bool] {
    state: dict[str, bool] = {};
    visiting: set[str] = set();
    for it in self.items.values() {
        self.settle(it, state, visiting);
    }
    return state;
}

impl Plan.settle(it: Item, state: dict[str, bool], visiting: set[str]) -> bool {
    if it.name in state {
        return state[it.name];
    }
    if not isinstance(it, Milestone) {
        state[it.name] = it.done;
        return it.done;
    }
    if it.name in visiting {
        return False;
    }
    visiting.add(it.name);
    result = True;
    for before in [it ->:WaitsFor:->] {
        if not self.settle(before, state, visiting) {
            result = False;
        }
    }
    visiting.discard(it.name);
    state[it.name] = result;
    return result;
}

impl Plan.check_new_name(name: str) {
    if name == "" or name.strip() != name or name.startswith("-") {
        raise UsageError(f"'{name}' is not a usable name: no leading '-', no outer spaces");
    }
    taken = self.what_is(name);
    if taken != "" {
        raise PlanError(f"the name '{name}' is taken by {article(taken)}");
    }
}

impl Plan.add_person(name: str) -> Person {
    self.check_new_name(name);
    who = Person(name=name);
    self.people[name] = who;
    return who;
}

impl Plan.add_team(name: str) -> Team {
    self.check_new_name(name);
    group = Team(name=name);
    self.teams[name] = group;
    return group;
}

impl Plan.add_task(name: str, estimate: int) -> Task {
    self.check_new_name(name);
    if estimate < 1 {
        raise UsageError("a task's estimate is a whole number of working days, 1 or more");
    }
    it = Task(name=name, estimate=estimate);
    self.items[name] = it;
    return it;
}

impl Plan.add_approval(name: str, approver: str) -> Approval {
    self.check_new_name(name);
    who = self.person(approver);
    it = Approval(name=name);
    self.items[name] = it;
    who +>:Approves:+> it;
    return it;
}

impl Plan.add_milestone(name: str) -> Milestone {
    self.check_new_name(name);
    it = Milestone(name=name);
    self.items[name] = it;
    return it;
}

impl Plan.join(person_name: str, team_name: str) -> bool {
    who = self.person(person_name);
    group = self.team(team_name);
    if who in self.members_of(group) {
        return False;
    }
    group +>:Member:+> who;
    return True;
}

impl Plan.leave(person_name: str, team_name: str) -> bool {
    who = self.person(person_name);
    group = self.team(team_name);
    if who not in self.members_of(group) {
        return False;
    }
    group del ->:Member:-> who;
    return True;
}

impl Plan.assign(item_name: str, person_name: str, role: str) -> str {
    it = self.item(item_name);
    who = self.person(person_name);
    if isinstance(it, Milestone) {
        raise PlanError(f"'{it.name}' is a milestone: nobody is assigned to a milestone");
    }
    if isinstance(it, Approval) {
        if role != "approver" {
            raise PlanError(
                f"'{it.name}' is an approval: it has one approver and no lead or helpers; use "
                f"--approver",
            );
        }
        current = self.approver_of(it);
        if current is not None {
            current del ->:Approves:-> it;
        }
        who +>:Approves:+> it;
        return f"{who.name} approves {it.name}";
    }
    if role == "approver" {
        raise PlanError(f"'{it.name}' is a task: only an approval has an approver");
    }
    if role == "lead" {
        current_lead = self.lead_of(it);
        if current_lead is who {
            return f"{who.name} already leads {it.name}";
        }
        if current_lead is not None {
            raise PlanError(
                f"'{it.name}' is led by {current_lead.name} already; `planboard unassign {it.name} "
                f"{current_lead.name}` first",
            );
        }
        who del ->:Helps:-> it;
        who +>:Leads:+> it;
        return f"{who.name} leads {it.name}";
    }
    if who in self.helpers_of(it) {
        return f"{who.name} already helps on {it.name}";
    }
    if self.lead_of(it) is who {
        who del ->:Leads:-> it;
    }
    who +>:Helps:+> it;
    return f"{who.name} helps on {it.name}";
}

impl Plan.unassign(item_name: str, person_name: str) -> bool {
    it = self.item(item_name);
    who = self.person(person_name);
    if isinstance(it, Approval) and self.approver_of(it) is who {
        raise PlanError(
            f"'{it.name}' must keep exactly one approver; give it another with `planboard assign "
            f"{it.name} PERSON --approver`",
        );
    }
    on_it = self.lead_of(it) is who or who in self.helpers_of(it);
    who del ->:Leads:-> it;
    who del ->:Helps:-> it;
    return on_it;
}

impl Plan.wait_edge(it: Item, before: Item) -> WaitsFor | None {
    for link in [edge it ->:WaitsFor:->] {
        if [link -->][0] is before {
            return link;
        }
    }
    return None;
}

impl Plan.add_wait(item_name: str, before_name: str, gap: int, reason: str) -> bool {
    it = self.item(item_name);
    before = self.item(before_name);
    if gap < 0 {
        raise UsageError("a gap is a whole number of working days, 0 or more");
    }
    link = self.wait_edge(it, before);
    if link is not None {
        link.gap = gap;
        link.reason = reason;
        return False;
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> before;
    return True;
}

impl Plan.unwait(item_name: str, before_name: str) -> bool {
    it = self.item(item_name);
    before = self.item(before_name);
    if self.wait_edge(it, before) is None {
        return False;
    }
    it del ->:WaitsFor:-> before;
    return True;
}

impl Plan.mark_done(item_name: str, done: bool) {
    it = self.item(item_name);
    if isinstance(it, Milestone) {
        raise PlanError(
            f"'{it.name}' is a milestone: it is done when everything it waits for is done"
        );
    }
    it.done = done;
}

impl Plan.set_estimate(item_name: str, estimate: int) {
    it = self.item(item_name);
    if not isinstance(it, Task) {
        raise PlanError(f"'{it.name}' is {article(it.kind())}: only a task has an estimate");
    }
    if estimate < 1 {
        raise UsageError("a task's estimate is a whole number of working days, 1 or more");
    }
    it.estimate = estimate;
}

impl Plan.add_holiday(day: date) -> bool {
    if day in self.holidays {
        return False;
    }
    self.holidays.append(day);
    self.holidays.sort();
    return True;
}

impl Plan.to_data -> dict[str, any] {
    items: list[any] = [];
    waits: list[any] = [];
    for it in self.items.values() {
        entry_data: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if not isinstance(it, Milestone) or it.done {
            entry_data["done"] = it.done;
        }
        if it.estimate is not None {
            entry_data["estimate"] = it.estimate;
        }
        lead = self.lead_of(it);
        if lead is not None {
            entry_data["lead"] = lead.name;
        }
        helpers = [h.name for h in self.helpers_of(it)];
        if helpers {
            entry_data["helpers"] = helpers;
        }
        approver = self.approver_of(it);
        if approver is not None {
            entry_data["approver"] = approver.name;
        }
        items.append(entry_data);
        for link in [edge it ->:WaitsFor:->] {
            wait_data: dict[str, any] = {"item": it.name, "for": [link -->][0].name};
            if link.gap != 0 {
                wait_data["gap"] = link.gap;
            }
            if link.reason != "" {
                wait_data["reason"] = link.reason;
            }
            waits.append(wait_data);
        }
    }
    teams: list[any] = [];
    for group in self.teams.values() {
        teams.append({"name": group.name, "members": [m.name for m in self.members_of(group)]});
    }
    start_text = "";
    if self.start is not None {
        start_text = self.start.isoformat();
    }
    return {
        "project": self.project,
        "start": start_text,
        "holidays": [d.isoformat() for d in self.holidays],
        "people": [p for p in self.people.keys()],
        "teams": teams,
        "items": items,
        "waits": waits,
    };
}

impl article(word: str) -> str {
    if word[0] in "aeiou" {
        return f"an {word}";
    }
    return f"a {word}";
}

impl parse_date(text: str) -> date {
    try {
        return date.fromisoformat(text);
    } except ValueError {
        raise UsageError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl new_plan(path: str, project: str, start: date) -> Plan {
    return Plan(path=path, project=project, start=start);
}

impl save_plan(plan: Plan) {
    text = json.dumps(plan.to_data(), indent=2);
    temp = plan.path + ".tmp";
    with open(temp, "w") as out {
        out.write(text + "\n");
    }
    os.replace(temp, plan.path);
}

impl read_json(path: str) -> any {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}; start one with `planboard init`");
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as err {
        raise PlanError(f"cannot read {path}: {err}");
    }
    try {
        return json.loads(text);
    } except ValueError as bad {
        raise PlanError(f"{path} is not valid JSON: {bad}");
    }
}

impl load_plan(path: str) -> Plan {
    data = read_json(path);
    if not isinstance(data, dict) {
        raise PlanError(f"{path} does not hold a plan: its JSON is not an object");
    }
    plan = Plan(path=path);
    Loader(plan=plan).load(data);
    return plan;
}

impl Loader.problem(text: str) {
    self.plan.problems.append(text);
}

impl Loader.text_field(data: any, key: str, where: str) -> str | None {
    if key not in data or data[key] is None {
        return None;
    }
    value = data[key];
    if not isinstance(value, str) {
        self.problem(f"{where}: '{key}' should be text");
        return None;
    }
    return value;
}

impl Loader.names_field(data: any, key: str, where: str) -> list[str] {
    found: list[str] = [];
    if key not in data or data[key] is None {
        return found;
    }
    value = data[key];
    if not isinstance(value, list) {
        self.problem(f"{where}: '{key}' should be a list of names");
        return found;
    }
    for one in value {
        if isinstance(one, str) {
            found.append(one);
        } else {
            self.problem(f"{where}: '{key}' holds something that is not a name: {json.dumps(one)}");
        }
    }
    return found;
}

impl Loader.whole_field(data: any, key: str, where: str) -> int | None {
    if key not in data or data[key] is None {
        return None;
    }
    value = data[key];
    if isinstance(value, bool) or not isinstance(value, int) {
        self.problem(f"{where}: '{key}' should be a whole number");
        return None;
    }
    return int(value);
}

impl Loader.unknown_keys(data: any, known: list[str], where: str) {
    for key in data.keys() {
        if key not in known {
            self.problem(f"{where}: unknown field '{key}'");
        }
    }
}

impl Loader.objects(data: any, key: str) -> list[any] {
    found: list[any] = [];
    if key not in data or data[key] is None {
        return found;
    }
    value = data[key];
    if not isinstance(value, list) {
        self.problem(f"'{key}' should be a list");
        return found;
    }
    for (i, one) in enumerate(value) {
        if isinstance(one, dict) {
            found.append(one);
        } else {
            self.problem(f"{key} #{i + 1}: should be an object");
        }
    }
    return found;
}

impl Loader.claim(name: str | None, where: str) -> bool {
    if name is None or name == "" {
        self.problem(f"{where}: has no name");
        return False;
    }
    taken = self.plan.what_is(name);
    if taken != "" {
        self.problem(f"{where}: the name '{name}' is used twice (it is {article(taken)} already)");
        return False;
    }
    return True;
}

impl Loader.find_person(name: str, where: str) -> Person | None {
    if name not in self.plan.people {
        self.problem(f"{where}: no person named '{name}'");
        return None;
    }
    return self.plan.people[name];
}

impl Loader.load(data: any) {
    plan = self.plan;
    self.unknown_keys(
        data, ["project", "start", "holidays", "people", "teams", "items", "waits"], "plan"
    );
    project = self.text_field(data, "project", "plan");
    if project is None or project == "" {
        self.problem("plan: has no project name");
    } else {
        plan.project = project;
    }
    start = self.text_field(data, "start", "plan");
    if start is None or start == "" {
        self.problem("plan: has no start date");
    } else {
        try {
            plan.start = date.fromisoformat(start);
        } except ValueError {
            self.problem(f"plan: start '{start}' is not a date (YYYY-MM-DD)");
        }
    }
    for day in self.names_field(data, "holidays", "plan") {
        try {
            plan.add_holiday(date.fromisoformat(day));
        } except ValueError {
            self.problem(f"holiday '{day}' is not a date (YYYY-MM-DD)");
        }
    }
    for name in self.names_field(data, "people", "plan") {
        if self.claim(name, "person") {
            plan.people[name] = Person(name=name);
        }
    }
    team_data = self.objects(data, "teams");
    for (i, raw) in enumerate(team_data) {
        name = self.text_field(raw, "name", f"teams #{i + 1}");
        if self.claim(name, f"teams #{i + 1}") and name is not None {
            plan.teams[name] = Team(name=name);
        }
    }
    for (i, raw) in enumerate(team_data) {
        name = self.text_field(raw, "name", f"teams #{i + 1}");
        where = f"team {name}";
        self.unknown_keys(raw, ["name", "members"], where);
        if name is None or name not in plan.teams {
            continue;
        }
        group = plan.teams[name];
        for member in self.names_field(raw, "members", where) {
            who = self.find_person(member, where);
            if who is not None and who not in plan.members_of(group) {
                group +>:Member:+> who;
            }
        }
    }
    item_data = self.objects(data, "items");
    for (i, raw) in enumerate(item_data) {
        self.load_item(raw, f"items #{i + 1}");
    }
    for (i, raw) in enumerate(self.objects(data, "waits")) {
        self.load_wait(raw, f"waits #{i + 1}");
    }
}

impl Loader.load_item(raw: any, where: str) {
    plan = self.plan;
    name = self.text_field(raw, "name", where);
    if not self.claim(name, where) or name is None {
        return;
    }
    where = f"item {name}";
    self.unknown_keys(
        raw, ["name", "kind", "done", "estimate", "lead", "helpers", "approver"], where
    );
    kind = self.text_field(raw, "kind", where);
    it: Item | None = None;
    if kind == "task" {
        it = Task(name=name);
    } elif kind == "approval" {
        it = Approval(name=name);
    } elif kind == "milestone" {
        it = Milestone(name=name);
    } else {
        self.problem(
            f"{where}: kind should be task, approval or milestone, not {json.dumps(kind)}"
        );
        return;
    }
    if it is None {
        return;
    }
    if "done" in raw and raw["done"] is not None {
        if isinstance(raw["done"], bool) {
            it.done = bool(raw["done"]);
        } else {
            self.problem(f"{where}: 'done' should be true or false");
        }
    }
    it.estimate = self.whole_field(raw, "estimate", where);
    plan.items[name] = it;
    lead = self.text_field(raw, "lead", where);
    if lead is not None {
        who = self.find_person(lead, where);
        if who is not None {
            who +>:Leads:+> it;
        }
    }
    for helper in self.names_field(raw, "helpers", where) {
        who = self.find_person(helper, where);
        if who is not None and who not in plan.helpers_of(it) {
            who +>:Helps:+> it;
        }
    }
    approver = self.text_field(raw, "approver", where);
    if approver is not None {
        who = self.find_person(approver, where);
        if who is not None {
            who +>:Approves:+> it;
        }
    }
}

impl Loader.load_wait(raw: any, where: str) {
    plan = self.plan;
    self.unknown_keys(raw, ["item", "for", "gap", "reason"], where);
    name = self.text_field(raw, "item", where);
    before = self.text_field(raw, "for", where);
    if name is None or before is None {
        self.problem(f"{where}: needs both 'item' and 'for'");
        return;
    }
    where = f"wait {name} -> {before}";
    ok = True;
    for one in [name, before] {
        if one not in plan.items {
            self.problem(f"{where}: no item named '{one}'");
            ok = False;
        }
    }
    gap = self.whole_field(raw, "gap", where);
    if gap is not None and gap < 0 {
        self.problem(f"{where}: gap should not be negative");
        gap = None;
    }
    reason = self.text_field(raw, "reason", where);
    if not ok {
        return;
    }
    it = plan.items[name];
    if plan.wait_edge(it, plan.items[before]) is not None {
        self.problem(f"{where}: listed twice");
        return;
    }
    it +>:WaitsFor(gap=gap or 0, reason=reason or ""):+> plan.items[before];
}

impl Plan.shape_problems -> list[str] {
    found: list[str] = [];
    for it in self.items.values() {
        lead = self.lead_of(it);
        helpers = [h.name for h in self.helpers_of(it)];
        approver = self.approver_of(it);
        if isinstance(it, Approval) {
            if approver is None {
                found.append(f"approval {it.name} has no approver");
            }
            if it.estimate is not None {
                found.append(
                    f"approval {it.name} has an estimate ({it.estimate}); an approval always takes "
                    f"1 working day",
                );
            }
            if lead is not None or helpers {
                found.append(
                    f"approval {it.name} has a lead or helpers; it should have only its approver"
                );
            }
        } elif isinstance(it, Milestone) {
            people: list[str] = [];
            if lead is not None {
                people.append(f"lead {lead.name}");
            }
            if helpers {
                people.append("helpers " + ", ".join(helpers));
            }
            if approver is not None {
                people.append(f"approver {approver.name}");
            }
            if people {
                found.append(
                    f"milestone {it.name} has people ({'; '.join(people)}); nobody is assigned to "
                    f"a milestone",
                );
            }
            if it.estimate is not None {
                found.append(
                    f"milestone {it.name} has an estimate ({it.estimate}); a milestone takes no "
                    f"time",
                );
            }
            if it.done {
                found.append(
                    f"milestone {it.name} is marked done by hand; it is done when everything it "
                    f"waits for is done",
                );
            }
        } else {
            if it.estimate is None {
                found.append(f"task {it.name} has no estimate");
            } elif it.estimate < 1 {
                found.append(
                    f"task {it.name} has an estimate of {it.estimate}; it should be 1 or more "
                    f"working days",
                );
            }
            if approver is not None {
                found.append(f"task {it.name} has an approver; only an approval has one");
            }
        }
    }
    return found;
}
