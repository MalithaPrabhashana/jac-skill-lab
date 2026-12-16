impl read_day(text: str) -> date | None {
    try {
        day = date.fromisoformat(text);
        return day if day.isoformat() == text else None;
    } except ValueError {
        return None;
    }
}

impl Reader.note(where: str, what: str) {
    self.problems.append(f"{where}: {what}");
}

impl Reader.fields(record: dict[str, any], allowed: list[str], where: str) {
    for key in record {
        if key not in allowed {
            self.note(where, f'unknown field "{key}"');
        }
    }
}

impl Reader.entries(record: dict[str, any], key: str, where: str) -> list[any] {
    value = record.get(key);
    if value is None {
        return [];
    }
    if isinstance(value, list) {
        return [v for v in value];
    }
    self.note(where, f'"{key}" must be a list');
    return [];
}

impl Reader.name(value: any, where: str) -> str | None {
    if isinstance(value, str) and value.strip() == value and value and value.isprintable() {
        return value;
    }
    self.note(where, "needs a name: text with no space at its ends");
    return None;
}

impl Reader.number(value: any, least: int, what: str, where: str) -> int | None {
    if isinstance(value, int) and not isinstance(value, bool) {
        n: int = value;
        if least <= n <= most_days {
            return n;
        }
    }
    self.note(where, f"{what} must be a whole number of working days, {least} to {most_days}");
    return None;
}

impl Reader.who(value: any, role: str, where: str) -> Person | None {
    if isinstance(value, str) and value in self.people {
        return self.people[value];
    }
    self.note(where, f"{role} {json.dumps(value, ensure_ascii=False)} is not a person in the plan");
    return None;
}

impl Reader.header(record: dict[str, any]) {
    self.fields(record, ["name", "start", "holidays", "people", "teams", "items"], "plan");
    self.plan.name = self.name(record.get("name"), "plan") or "";
    start = read_day(str(record.get("start")));
    if start is None {
        self.note("plan", '"start" must be a date written YYYY-MM-DD');
    } else {
        self.plan.start = start;
    }
    for value in self.entries(record, "holidays", "plan") {
        day = read_day(str(value));
        if day is None {
            self.note(
                "plan",
                f"holiday {json.dumps(value, ensure_ascii=False)} is not a date written YYYY-MM-DD",
            );
        } elif day not in self.plan.holidays {
            self.plan.holidays.append(day);
        }
    }
    self.plan.holidays.sort();
}

impl Reader.read_people(record: dict[str, any]) {
    for (n, value) in enumerate(self.entries(record, "people", "plan")) {
        name = self.name(value, f"person {n + 1}");
        if name is None {
            continue;
        }
        if name in self.people {
            self.note(f'person "{name}"', "is in the plan twice");
            continue;
        }
        self.people[name] = self.plan +>:HasPerson:+> Person(name=name);
    }
}

impl Reader.read_teams(record: dict[str, any]) {
    seen: set[str] = set();
    for (n, value) in enumerate(self.entries(record, "teams", "plan")) {
        if not isinstance(value, dict) {
            self.note(f"team {n + 1}", "must be an object with a name and members");
            continue;
        }
        entry_: dict[str, any] = value;
        name = self.name(entry_.get("name"), f"team {n + 1}");
        if name is None {
            continue;
        }
        where = f'team "{name}"';
        if name in seen {
            self.note(where, "is in the plan twice");
            continue;
        }
        seen.add(name);
        self.fields(entry_, ["name", "members"], where);
        team = self.plan +>:HasTeam:+> Team(name=name);
        for member in self.entries(entry_, "members", where) {
            person = self.who(member, "member", where);
            if person is None {
                continue;
            }
            if [team ->:Member:-> person] {
                self.note(where, f'lists "{person.name}" twice');
            } else {
                team +>:Member:+> person;
            }
        }
    }
}

impl Reader.make_item(record: dict[str, any], name: str, where: str) -> Item | None {
    kind = record.get("kind");
    if kind == "task" {
        days = self.number(record.get("estimate"), 1, "the estimate of a task", where);
        return Task(name=name, estimate=days or 1);
    }
    if kind == "approval" {
        return Approval(name=name);
    }
    if kind == "milestone" {
        return Milestone(name=name);
    }
    self.note(where, '"kind" must be "task", "approval" or "milestone"');
    return None;
}

impl Reader.read_done(record: dict[str, any], item: Item, where: str) {
    value = record.get("done");
    if value is None {
        return;
    }
    if not isinstance(value, bool) {
        self.note(where, '"done" must be true or false');
        return;
    }
    if value and isinstance(item, Milestone) {
        self.note(where, "a milestone cannot be marked done by hand");
        return;
    }
    item.done = value;
}

impl Reader.read_roles(record: dict[str, any], item: Item, where: str) {
    lead = record.get("lead");
    helpers = self.entries(record, "helpers", where);
    approver = record.get("approver");
    if isinstance(item, Task) {
        if approver is not None {
            self.note(where, "a task has no approver: it has a lead and helpers");
        }
        person = None if lead is None else self.who(lead, "lead", where);
        if person is not None {
            person +>:Leads:+> item;
        }
        for value in helpers {
            helper = self.who(value, "helper", where);
            if helper is None {
                continue;
            }
            if [helper ->:Leads:-> item] or [helper ->:Helps:-> item] {
                self.note(where, f'has "{helper.name}" on it twice');
                continue;
            }
            helper +>:Helps:+> item;
        }
        return;
    }
    if isinstance(item, Milestone) {
        if lead is not None or helpers or approver is not None {
            self.note(where, "a milestone cannot have people");
        }
        if record.get("estimate") is not None {
            self.note(where, "a milestone cannot have an estimate: it takes no time");
        }
        return;
    }
    if lead is not None or helpers {
        self.note(where, "an approval has no lead or helpers: it has one approver");
    }
    if record.get("estimate") is not None {
        self.note(where, "an approval cannot have an estimate: it always takes 1 working day");
    }
    if approver is None {
        self.note(where, "an approval needs an approver");
        return;
    }
    person = self.who(approver, "approver", where);
    if person is not None and isinstance(item, Approval) {
        person +>:Approves:+> item;
    }
}

impl Reader.read_items(record: dict[str, any]) {
    for (n, value) in enumerate(self.entries(record, "items", "plan")) {
        if not isinstance(value, dict) {
            self.note(f"item {n + 1}", "must be an object with a name and a kind");
            continue;
        }
        entry_: dict[str, any] = value;
        name = self.name(entry_.get("name"), f"item {n + 1}");
        if name is None {
            continue;
        }
        where = f'item "{name}"';
        if name in self.named {
            self.note(where, "is in the plan twice");
            continue;
        }
        self.fields(
            entry_,
            ["name", "kind", "estimate", "lead", "helpers", "approver", "done", "waits_for"],
            where,
        );
        self.named.add(name);
        item = self.make_item(entry_, name, where);
        if item is None {
            continue;
        }
        self.items[name] = item;
        self.plan +>:HasItem:+> item;
        self.read_done(entry_, item, where);
        self.read_roles(entry_, item, where);
        for wanted in self.entries(entry_, "waits_for", where) {
            self.waits.append((item, wanted));
        }
    }
}

impl read_plan(text: str) -> Loaded {
    raw: any = None;
    try {
        raw = json.loads(text);
    } except json.JSONDecodeError as e {
        raise PlanError(f"not valid JSON: {e}");
    } except (OverflowError, RecursionError) as e {
        raise PlanError(f"not a plan: {e}");
    }
    if not isinstance(raw, dict) {
        raise PlanError("not a plan: the file must hold one JSON object");
    }
    record: dict[str, any] = raw;
    reader = Reader();
    reader.header(record);
    reader.read_people(record);
    reader.read_teams(record);
    reader.read_items(record);
    reader.read_waits();
    settle(reader.plan);
    loops = find_loops(reader.plan, most_loops + 1);
    for loop in loops[:most_loops] {
        reader.note("loop", loop_text(loop));
    }
    if len(loops) > most_loops {
        reader.note("loop", f"there are more than these {most_loops}: mend them and check again");
    }
    return Loaded(plan=reader.plan, problems=reader.problems);
}

impl load_plan(path: str) -> Loaded {
    try {
        with open(path, encoding="utf-8") as f {
            return read_plan(f.read());
        }
    } except FileNotFoundError {
        raise PlanError(f"there is no plan at {path}: start one with `planboard init`");
    } except UnicodeDecodeError {
        raise PlanError(f"{path} is not a text file in UTF-8");
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e.strerror}");
    } except PlanError as e {
        raise PlanError(f"{path} is {e}");
    }
}

impl Writer.open_plan with Plan entry {
    visit [->:HasPerson:->];
    visit [->:HasTeam:->];
    visit [->:HasItem:->];
}

impl Writer.person with Person entry {
    self.people.append(here.name);
}

impl Writer.team with Team entry {
    self.teams.append({"name": here.name, "members": [p.name for p in [->:Member:->]]});
}

impl Writer.task with Task entry {
    record: dict[str, any] = {
        "name": here.name,
        "kind": here.kind(),
        "estimate": here.estimate,
        "done": here.done,
    };
    for lead in [<-:Leads:<-] {
        record["lead"] = lead.name;
    }
    record["helpers"] = [p.name for p in [<-:Helps:<-]];
    self.write(here, record);
}

impl Writer.approval with Approval entry {
    self.write(
        here,
        {
            "name": here.name,
            "kind": here.kind(),
            "approver": [<-:Approves:<-][0].name,
            "done": here.done,
        },
    );
}

impl Writer.milestone with Milestone entry {
    self.write(here, {"name": here.name, "kind": here.kind()});
}

impl Writer.write(item: Item, record: dict[str, any]) {
    waits: list[dict[str, any]] = [];
    for e in [edge item ->:Waits:->] {
        entry_: dict[str, any] = {"item": e.needed().name, "gap": e.gap};
        if e.reason {
            entry_["reason"] = e.reason;
        }
        waits.append(entry_);
    }
    record["waits_for"] = waits;
    self.items.append(record);
}

impl write_plan(plan: Plan) -> str {
    w = plan spawn Writer();
    record: dict[str, any] = {
        "name": plan.name,
        "start": plan.start.isoformat(),
        "holidays": [d.isoformat() for d in plan.holidays],
        "people": w.people,
        "teams": w.teams,
        "items": w.items,
    };
    return json.dumps(record, indent=2, ensure_ascii=False) + "\n";
}

impl save_plan(plan: Plan, path: str) {
    target = os.path.realpath(path);
    draft = f"{target}.{os.getpid()}.tmp";
    try {
        with open(draft, "w", encoding="utf-8") as f {
            f.write(write_plan(plan));
        }
        if os.path.exists(target) {
            shutil.copymode(target, draft);
        }
        os.replace(draft, target);
    } except OSError as e {
        if os.path.exists(draft) {
            os.remove(draft);
        }
        raise PlanError(f"cannot write {path}: {e.strerror}");
    }
}

impl Reader.read_waits {
    for (item, value) in self.waits {
        where = f'item "{item.name}"';
        if not isinstance(value, dict) {
            self.note(where, 'each of "waits_for" must be an object that names an item');
            continue;
        }
        wait_: dict[str, any] = value;
        self.fields(wait_, ["item", "gap", "reason"], where);
        called = wait_.get("item");
        if not isinstance(called, str) or called not in self.items {
            if not isinstance(called, str) or called not in self.named {
                self.note(
                    where,
                    f"waits for {json.dumps(called, ensure_ascii=False)}, which is not an item in "
                    f"the plan",
                );
            }
            continue;
        }
        needed = self.items[called];
        gap = 0;
        if wait_.get("gap") is not None {
            gap = self.number(wait_["gap"], 0, f'the gap after "{needed.name}"', where) or 0;
        }
        reason = "" if wait_.get("reason") is None else wait_["reason"];
        if not isinstance(reason, str) {
            self.note(where, f'the reason to wait for "{needed.name}" must be text');
            continue;
        }
        if [item ->:Waits:-> needed] {
            self.note(where, f'waits for "{needed.name}" twice');
            continue;
        }
        item +>:Waits(gap=gap, reason=" ".join(reason.split())):+> needed;
    }
}
