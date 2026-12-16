impl Reader.fault(where: str, text: str) {
    self.problems.append(f"{where}: {text}");
}

impl Reader.record(value: any, where: str, known: list[str]) -> dict[str, any] | None {
    if not isinstance(value, dict) {
        self.fault(where, "is not an object { ... }");
        return None;
    }
    held: dict[str, any] = value;
    for key in held {
        if key not in known {
            self.fault(where, f"has '{key}', which means nothing here");
        }
    }
    return held;
}

impl Reader.listed(held: dict[str, any], key: str, where: str) -> list[any] {
    value = held.get(key);
    if value is None {
        return [];
    }
    if not isinstance(value, list) {
        self.fault(where, f"'{key}' is not a list [ ... ]");
        return [];
    }
    return value;
}

impl Reader.text(value: any, key: str, where: str) -> str | None {
    if value is None or isinstance(value, str) {
        return value;
    }
    self.fault(where, f"'{key}' is not one piece of text");
    return None;
}

impl Reader.count(value: any, key: str, where: str) -> int | None {
    if value is None or (isinstance(value, int) and not isinstance(value, bool)) {
        return value;
    }
    self.fault(where, f"'{key}' is not a whole number");
    return None;
}

impl Reader.fresh(value: any, where: str, taken: Iterable[str]) -> str | None {
    name = self.needed({"name": value}, "name", where);
    if name is None {
        return None;
    }
    try {
        check_name(name);
    } except PlanError as e {
        self.fault(where, str(e));
        return None;
    }
    if name in taken {
        self.fault(where, f"'{name}' is there twice");
        return None;
    }
    return name;
}

impl Reader.known_person(value: any, key: str, where: str) -> Person | None {
    name = self.needed({key: value}, key, where);
    if name is None {
        return None;
    }
    if name not in self.people {
        self.fault(where, f"{key} '{name}' is not a person of the plan");
        return None;
    }
    return self.people[name];
}

impl Reader.attempt(where: str, change: Callable[[], None]) {
    try {
        change();
    } except (PlanError, ValueError) as e {
        self.fault(where, str(e));
    }
}

impl Reader.read(doc: any) {
    held = self.record(doc, "plan", ["project", "start", "holidays", "people", "teams", "items"]);
    if held is None {
        return;
    }
    self.read_header(held);
    for (at, value) in enumerate(self.listed(held, "people", "plan")) {
        name = self.fresh(value, f"people[{at}]", self.people);
        if name is not None {
            self.people[name] = self.plan +>:Holds:+> Person(name=name);
        }
    }
    teams: set[str] = set();
    for (at, value) in enumerate(self.listed(held, "teams", "plan")) {
        self.read_team(value, f"teams[{at}]", teams);
    }
    for (at, value) in enumerate(self.listed(held, "items", "plan")) {
        self.read_item(value, f"items[{at}]");
    }
    for waited in self.waits {
        self.read_wait(waited);
    }
}

impl Reader.read_header(held: dict[str, any]) {
    project = self.needed(held, "project", "plan");
    if project is not None {
        self.attempt("plan", lambda { self.plan.project = check_name(project); });
    }
    start = self.needed(held, "start", "plan");
    if start is not None {
        self.attempt("start", lambda { self.plan.start = parse_day(start); });
    }
    for (at, value) in enumerate(self.listed(held, "holidays", "plan")) {
        where = f"holidays[{at}]";
        day = self.needed({"date": value}, "date", where);
        if day is not None {
            self.attempt(where, lambda { add_holiday(self.plan, parse_day(day)); });
        }
    }
}

impl Reader.read_team(value: any, place: str, taken: set[str]) {
    held = self.record(value, place, ["name", "members"]);
    if held is None {
        return;
    }
    name = self.fresh(held.get("name"), place, taken);
    where = f"team '{name}'" if name is not None else place;
    team = Team(name=name or place);
    if name is not None {
        taken.add(name);
        self.plan +>:Holds:+> team;
    }
    for member in self.listed(held, "members", where) {
        person = self.known_person(member, "member", where);
        if person is not None {
            self.attempt(where, lambda { join(person, team); });
        }
    }
}

impl Reader.read_item(value: any, place: str) {
    held = self.record(
        value,
        place,
        ["name", "kind", "estimate", "done", "lead", "helpers", "approver", "waits_for"],
    );
    if held is None {
        return;
    }
    name = self.fresh(held.get("name"), place, self.items);
    kind = held.get("kind");
    where = place if name is None else f"{kind if isinstance(kind, str) else 'item'} '{name}'";
    item = self.read_kind(kind, name or place, held, where);
    for value in self.listed(held, "waits_for", where) {
        self.waits.append(Waited(item=item, where=where, value=value));
    }
    if name is not None {
        self.items[name] = self.plan +>:Holds:+> item;
    }
}

impl Reader.read_kind(kind: any, name: str, held: dict[str, any], where: str) -> Item {
    if kind == "task" {
        return self.read_task(name, held, where);
    }
    if kind == "approval" {
        return self.read_approval(name, held, where);
    }
    if kind == "milestone" {
        return self.read_milestone(name, held, where);
    }
    self.fault(where, "its kind is not task, approval or milestone");
    return Milestone(name=name);
}

impl Reader.one_person(held: dict[str, any], key: str, where: str) -> Person | None {
    value = held.get(key);
    if not isinstance(value, list) {
        return self.known_person(value, key, where);
    }
    self.fault(where, f"'{key}' is a list, and there is room for one name only");
    for person in value as list[any] {
        self.known_person(person, key, where);
    }
    return None;
}

impl Reader.read_done(held: dict[str, any], where: str) -> bool {
    done = held.get("done", False);
    if isinstance(done, bool) {
        return done;
    }
    self.fault(where, "'done' is not true or false");
    return False;
}

impl Reader.read_task(name: str, held: dict[str, any], where: str) -> Task {
    task = Task(name=name, done=self.read_done(held, where));
    if held.get("estimate") is None {
        self.fault(where, "has no estimate");
    }
    estimate = self.count(held.get("estimate"), "estimate", where);
    if estimate is not None {
        self.attempt(where, lambda { task.estimate = check_estimate(estimate); });
    }
    if held.get("lead") is not None {
        lead = self.one_person(held, "lead", where);
        if lead is not None {
            self.attempt(where, lambda { assign(lead, task, True); });
        }
    }
    for value in self.listed(held, "helpers", where) {
        helper = self.known_person(value, "helper", where);
        if helper is not None {
            if [helper ->:OnItem:-> task] {
                self.fault(where, f"has '{helper.name}' on it twice");
            } else {
                self.attempt(where, lambda { assign(helper, task, False); });
            }
        }
    }
    self.misplaced(held, ["approver"], where, "only an approval has one");
    return task;
}

impl Reader.read_approval(name: str, held: dict[str, any], where: str) -> Approval {
    approval = Approval(name=name, done=self.read_done(held, where));
    approver = self.one_person(held, "approver", where);
    if approver is not None {
        approve(approver, approval);
    }
    if held.get("estimate") is not None {
        self.fault(where, "has an estimate, and an approval always takes 1 working day");
    }
    self.misplaced(held, ["lead", "helpers"], where, "an approval has an approver and nobody else");
    return approval;
}

impl Reader.read_milestone(name: str, held: dict[str, any], where: str) -> Milestone {
    if self.read_done(held, where) {
        self.fault(where, "is marked done by hand, and a milestone never is");
    }
    if held.get("estimate") is not None {
        self.fault(where, "has an estimate, and a milestone takes no time");
    }
    self.misplaced(held, ["lead", "helpers", "approver"], where, "a milestone has nobody assigned");
    return Milestone(name=name);
}

impl read_doc(path: str) -> any {
    try {
        with open(path, encoding="utf-8") as f {
            return json.loads(f.read());
        }
    } except FileNotFoundError {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e.strerror}");
    } except (ValueError, OverflowError, RecursionError) as e {
        raise PlanError(f"{path} is not a JSON file: {e}");
    }
}

impl inspect(path: str) -> Reader {
    reader = Reader(plan=Plan(project="", start=parse_day("2000-01-03")));
    reader.read(read_doc(path));
    for around in loops(reader.plan) {
        reader.fault("loop", loop_text(around));
    }
    return reader;
}

impl load(path: str) -> Plan {
    reader = inspect(path);
    if reader.problems {
        raise PlanError("\n  ".join([f"{path} is not a sound plan:"] + reader.problems));
    }
    reader.plan spawn Settle();
    return reader.plan;
}

impl item_doc(item: Item) -> dict[str, any] {
    doc: dict[str, any] = {"name": item.name, "kind": item.kind()};
    if isinstance(item, Task) {
        doc["estimate"] = item.estimate;
        leads = [item <-:Leads:<-];
        doc["lead"] = leads[0].name if leads else None;
        doc["helpers"] = [p.name for p in [item <-:Helps:<-]];
    }
    if isinstance(item, Approval) {
        doc["approver"] = [item <-:Approves:<-][0].name;
    }
    if isinstance(item, Work) {
        doc["done"] = item.done;
    }
    waits: list[any] = [];
    for w in [edge item ->:Waits:->] {
        held: dict[str, any] = {"item": [w -->][0].name, "gap": w.gap, "reason": w.reason};
        waits.append(held);
    }
    doc["waits_for"] = waits;
    return doc;
}

impl plan_doc(plan: Plan) -> dict[str, any] {
    teams: list[any] = [];
    for t in plan.teams() {
        team: dict[str, any] = {"name": t.name, "members": [p.name for p in [t ->:Member:->]]};
        teams.append(team);
    }
    return {
        "project": plan.project,
        "start": plan.start.isoformat(),
        "holidays": [d.isoformat() for d in plan.holidays],
        "people": [p.name for p in plan.people()],
        "teams": teams,
        "items": [item_doc(i) for i in plan.items()],
    };
}

impl plan_text(plan: Plan) -> str {
    return json.dumps(plan_doc(plan), indent=2, ensure_ascii=False) + "\n";
}

impl create(plan: Plan, path: str) {
    try {
        with open(path, "x", encoding="utf-8") as f {
            f.write(plan_text(plan));
        }
    } except FileExistsError {
        raise PlanError(f"{path} is there already, and is left as it is");
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e.strerror}");
    }
}

impl save(plan: Plan, path: str) {
    target = os.path.realpath(path);
    draft = f"{target}.{os.getpid()}.tmp";
    try {
        with open(draft, "w", encoding="utf-8") as f {
            f.write(plan_text(plan));
        }
        os.replace(draft, target);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e.strerror}");
    }
}

impl Reader.read_wait(waited: Waited) {
    where = f"{waited.where}, waits_for";
    held = self.record(waited.value, where, ["item", "gap", "reason"]);
    if held is None {
        return;
    }
    gap = self.count(held.get("gap"), "gap", where) or 0;
    reason = self.text(held.get("reason"), "reason", where) or "";
    self.attempt(where, lambda { check_wait(gap, reason); });
    name = self.needed(held, "item", where);
    if name is None {
        return;
    }
    if name not in self.items {
        self.fault(where, f"'{name}' is not an item of the plan");
        return;
    }
    other = self.items[name];
    if [waited.item ->:Waits:-> other] {
        self.fault(where, f"'{name}' is there twice");
    } elif self.items.get(waited.item.name) is waited.item {
        link(waited.item, other, gap, reason);
    }
}

impl Reader.needed(held: dict[str, any], key: str, where: str) -> str | None {
    if held.get(key) is None {
        self.fault(where, f"has no {key}");
    }
    return self.text(held.get(key), key, where);
}

impl Reader.misplaced(held: dict[str, any], keys: list[str], where: str, why: str) {
    for key in keys {
        value = held.get(key);
        people: list[any] = value
            if isinstance(value, list)
            else ([] if value is None else [value]);
        if people {
            self.fault(where, f"has {key}, and {why}");
        }
        for person in people {
            self.known_person(person, key, where);
        }
    }
}
