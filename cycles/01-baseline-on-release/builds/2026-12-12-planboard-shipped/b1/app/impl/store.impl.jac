impl Reader.complain(problem: str) {
    self.problems.append(problem);
}

impl Reader.read(text: str) {
    try {
        data: any = json.loads(text);
    } except (ValueError, OverflowError, RecursionError) as e {
        self.complain(f"not valid JSON: {e}");
        return;
    }
    if not isinstance(data, dict) {
        self.complain("a plan file holds one JSON object");
        return;
    }
    row: dict[str, any] = data;
    self.known(row, "plan", "the plan");
    self.plan.project = self.name_in(row, "project", "the plan");
    start = self.date_of(row.get("start"), "the plan: 'start'");
    if start is not None {
        self.plan.start = start;
    }
    for value in self.list_in(row, "holidays", "the plan") {
        holiday = self.date_of(value, "the plan: a holiday");
        if holiday is not None {
            self.plan.holidays.add(holiday);
        }
    }
    for called in self.names_in(row, "teams", "the plan") {
        if called in self.teams {
            self.complain(f"team '{called}' is in the plan twice");
        } else {
            self.teams[called] = self.plan.add_team(called);
        }
    }
    for person in self.rows_in(row, "people", "the plan") {
        self.read_person(person);
    }
    for item in self.rows_in(row, "items", "the plan") {
        self.read_item(item);
    }
    for (waiter, its_row) in self.waiting {
        self.read_waits(waiter, its_row);
    }
    self.plan.settle();
}

impl Reader.read_person(row: dict[str, any]) {
    called = self.name_in(row, "name", "a person");
    if called == "" {
        return;
    }
    whose = f"person '{called}'";
    self.known(row, "person", whose);
    if called in self.people {
        self.complain(f"{whose} is in the plan twice");
        return;
    }
    person = self.plan.add_person(called);
    self.people[called] = person;
    for name in self.names_in(row, "teams", whose) {
        if name not in self.teams {
            self.complain(f"{whose} is in team '{name}', which does not exist");
        } else {
            try {
                join_team(person, self.teams[name]);
            } except PlanError as e {
                self.complain(str(e));
            }
        }
    }
}

impl Reader.read_item(row: dict[str, any]) {
    called = self.name_in(row, "name", "an item");
    if called == "" {
        return;
    }
    if called in self.items or called in self.unknown {
        self.complain(f"item '{called}' is in the plan twice");
        return;
    }
    item = self.make_item(row, called);
    if item is None {
        self.unknown.add(called);
        self.complain(f"item '{called}': 'kind' must be task, approval or milestone");
        return;
    }
    self.items[called] = item;
    self.plan.add_item(item);
    self.waiting.append((item, row));
    whose = f"{item.kind()} '{called}'";
    self.known(row, item.kind(), whose);
    if isinstance(item, Milestone) {
        return;
    }
    if isinstance(item, Task) {
        item.estimate = self.whole_in(row, "estimate", 1, whose);
        self.read_people(item, row, whose);
    }
    if isinstance(item, Approval) {
        approver = self.person_in(row, "approver", whose);
        if approver is not None {
            approver +>:Approves:+> item;
        } elif row.get("approver") is None {
            self.complain(f"{whose} has no approver");
        }
    }
    done: any = row.get("done", False);
    if isinstance(done, bool) {
        item.done = done;
    } else {
        self.complain(f"{whose}: 'done' must be true or false");
    }
}

impl Reader.make_item(row: dict[str, any], called: str) -> Item | None {
    kind: any = row.get("kind");
    if kind == "task" {
        return Task(name=called, estimate=1);
    }
    if kind == "approval" {
        return Approval(name=called);
    }
    if kind == "milestone" {
        return Milestone(name=called);
    }
    return None;
}

impl Reader.read_people(task: Task, row: dict[str, any], whose: str) {
    lead = self.person_in(row, "lead", whose);
    if lead is not None {
        task.assign(lead, Role.LEAD);
    }
    for called in self.names_in(row, "helpers", whose) {
        if called not in self.people {
            self.complain(f"{whose} has helper '{called}', who does not exist");
            continue;
        }
        try {
            task.assign(self.people[called], Role.HELPER);
        } except PlanError as e {
            self.complain(str(e));
        }
    }
}

impl Reader.read_waits(item: Item, row: dict[str, any]) {
    whose = f"{item.kind()} '{item.name}'";
    for wait_row in self.rows_in(row, "waits_for", whose) {
        self.read_wait(item, wait_row, whose);
    }
}

impl Reader.read_wait(item: Item, row: dict[str, any], whose: str) {
    called = self.name_in(row, "item", f"a wait of {whose}");
    if called == "" {
        return;
    }
    which = f"the wait of {whose} for '{called}'";
    self.known(row, "wait", which);
    gap = self.whole_in(row, "gap", 0, which) if row.get("gap") is not None else 0;
    reason: any = row.get("reason");
    if reason is None or reason == "" {
        reason = "";
    } elif not self.is_name(reason) {
        self.complain(f"{which}: 'reason' must be text on one line");
        reason = "";
    }
    if called in self.unknown {
        return;
    }
    if called not in self.items {
        self.complain(f"{whose} waits for '{called}', which does not exist");
        return;
    }
    other = self.items[called];
    if [item ->:Waits:-> other] {
        self.complain(f"{whose} waits for '{called}' twice");
        return;
    }
    item +>:Waits(gap=gap, reason=reason):+> other;
}

impl Reader.person_in(row: dict[str, any], key: str, whose: str) -> Person | None {
    called: any = row.get(key);
    if called is None {
        return None;
    }
    if not self.is_name(called) {
        self.complain(f"{whose}: '{key}' must be the name of one person");
        return None;
    }
    if called not in self.people {
        self.complain(f"{whose} has {key} '{called}', who does not exist");
        return None;
    }
    return self.people[called];
}

impl Reader.whole_in(row: dict[str, any], key: str, least: int, whose: str) -> int {
    value: any = row.get(key);
    if value is None {
        self.complain(f"{whose} has no {key}");
    } elif not isinstance(value, int) or isinstance(value, bool) or value < least {
        self.complain(f"{whose}: '{key}' must be a whole number of working days, {least} or more");
    } else {
        return value;
    }
    return least;
}

impl Reader.known(row: dict[str, any], kind: str, whose: str) {
    for key in row {
        if key not in ALLOWED[kind] and row[key] is not None and row[key] != [] {
            self.complain(f"{whose} has '{key}': {HOLDS[kind]} {', '.join(ALLOWED[kind])}");
        }
    }
}

impl Reader.is_name(value: any) -> bool {
    return isinstance(value, str)
        and value != ""
        and value == value.strip()
        and value.isprintable();
}

impl Reader.name_in(row: dict[str, any], key: str, whose: str) -> str {
    value: any = row.get(key);
    if not self.is_name(value) {
        self.complain(f"{whose}: '{key}' must be a name on one line, with no space around it");
        return "";
    }
    return value;
}

impl Reader.list_in(row: dict[str, any], key: str, whose: str) -> list[any] {
    value: any = row.get(key);
    if value is None {
        return [];
    }
    if not isinstance(value, list) {
        self.complain(f"{whose}: '{key}' must be a list");
        return [];
    }
    return value;
}

impl Reader.names_in(row: dict[str, any], key: str, whose: str) -> list[str] {
    names: list[str] = [];
    for value in self.list_in(row, key, whose) {
        if self.is_name(value) {
            names.append(value);
        } else {
            self.complain(f"{whose}: '{key}' must hold names only");
        }
    }
    return names;
}

impl Reader.rows_in(row: dict[str, any], key: str, whose: str) -> list[dict[str, any]] {
    rows: list[dict[str, any]] = [];
    for value in self.list_in(row, key, whose) {
        if isinstance(value, dict) {
            rows.append(value);
        } else {
            self.complain(f"{whose}: '{key}' must hold objects only");
        }
    }
    return rows;
}

impl Reader.date_of(value: any, whose: str) -> date | None {
    if isinstance(value, str) {
        try {
            return date.fromisoformat(value);
        } except ValueError {}
    }
    self.complain(f"{whose} must be a date, as \"2026-01-31\"");
    return None;
}

impl read_plan(path: str) -> Reader {
    reader = Reader();
    try {
        with open(path, encoding="utf-8") as f {
            reader.read(f.read());
        }
    } except FileNotFoundError {
        raise PlanError(f"there is no plan at {path}: `planboard init` starts one");
    } except UnicodeDecodeError {
        reader.complain("not a text file in UTF-8");
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e.strerror}");
    }
    return reader;
}

impl load_plan(path: str) -> Plan {
    reader = read_plan(path);
    if reader.problems {
        raise PlanError("\n  ".join([f"{path} has problems:"] + reader.problems));
    }
    return reader.plan;
}

impl row_of(item: Item) -> dict[str, any] {
    row: dict[str, any] = {"name": item.name, "kind": item.kind()};
    if isinstance(item, Task) {
        lead = item.lead();
        row["estimate"] = item.estimate;
        row["lead"] = lead.name if lead is not None else None;
        row["helpers"] = [p.name for p in item.helpers()];
    }
    if isinstance(item, Approval) {
        row["approver"] = item.approver().name;
    }
    if not isinstance(item, Milestone) {
        row["done"] = item.done;
    }
    row["waits_for"] = [row_of_wait(w) for w in [edge item ->:Waits:->]];
    return row;
}

impl row_of_wait(wait_edge: Waits) -> dict[str, any] {
    return {"item": [wait_edge -->][0].name, "gap": wait_edge.gap, "reason": wait_edge.reason};
}

impl save_plan(plan: Plan, path: str) {
    data: dict[str, any] = {
        "project": plan.project,
        "start": plan.start.isoformat(),
        "holidays": [day.isoformat() for day in sorted(plan.holidays)],
        "teams": [team.name for team in plan.teams()],
        "people": [{"name": p.name, "teams": [t.name for t in p.teams()]} for p in plan.people()],
        "items": [row_of(item) for item in plan.items()],
    };
    target = os.path.realpath(path);
    draft = f"{target}.{os.getpid()}.tmp";
    try {
        with open(draft, "w", encoding="utf-8") as f {
            f.write(json.dumps(data, indent=2, ensure_ascii=False) + "\n");
        }
        os.replace(draft, target);
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e.strerror}");
    }
}

impl problems_in(path: str) -> list[str] {
    reader = read_plan(path);
    return reader.problems + [f"loop: {loop.tell()}" for loop in loops_in(reader.plan)];
}
