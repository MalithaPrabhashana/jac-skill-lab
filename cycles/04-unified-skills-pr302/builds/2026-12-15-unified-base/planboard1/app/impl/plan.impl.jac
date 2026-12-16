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

impl check_name(called: str, what: str) {
    if re.match(NAME_RE, called) is None {
        raise UsageError(
            f"'{called}' cannot name {what}: use letters, digits, '.', '_' and '-', starting with "
            f"a letter or digit",
        );
    }
}

impl parse_date(text: str) -> date {
    try {
        if re.match("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", text) is None {
            raise ValueError("not YYYY-MM-DD");
        }
        return date.fromisoformat(text);
    } except ValueError {
        raise UsageError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl parse_days(text: str, what: str) -> int {
    if re.match("^[0-9]+$", text) is None {
        raise UsageError(f"{what} must be a whole number of working days, not '{text}'");
    }
    n = int(text);
    if n > MAX_DAYS {
        raise UsageError(f"{what} of {n} working days is more than {MAX_DAYS}");
    }
    return n;
}

impl by_name(it: Item) -> str {
    return it.name;
}

impl sort_items(items: list[Item]) -> list[Item] {
    return sorted(items, key=by_name);
}

impl target_of(e: WaitsFor) -> Item {
    return [e -->][0];
}

impl source_of(e: WaitsFor) -> Item {
    return [e <--][0];
}

impl new_board(project: str, start: str) -> Board {
    return root ++> Board(project=project, start=start);
}

impl text_of(v: any, what: str) -> str {
    if not isinstance(v, str) {
        raise PlanError(f"{what} should be text");
    }
    s: str = v;
    return s;
}

impl list_of(v: any, what: str) -> list[any] {
    if v is None {
        return [];
    }
    if not isinstance(v, list) {
        raise PlanError(f"{what} should be a list");
    }
    xs: list[any] = v;
    return xs;
}

impl dict_of(v: any, what: str) -> dict[str, any] {
    if not isinstance(v, dict) {
        raise PlanError(f"{what} should be an object");
    }
    d: dict[str, any] = v;
    return d;
}

impl int_of(v: any, what: str) -> int {
    if isinstance(v, bool) or not isinstance(v, int) {
        raise PlanError(f"{what} should be a whole number");
    }
    n: int = v;
    return n;
}

impl board_from_json(data: any) -> Board {
    doc = dict_of(data, "the plan");
    b = new_board(
        text_of(doc.get("project", ""), "project"), text_of(doc.get("start", ""), "start")
    );
    for h in list_of(doc.get("holidays"), "holidays") {
        b.holidays.append(text_of(h, "a holiday"));
    }
    for p in list_of(doc.get("people"), "people") {
        called = text_of(p, "a person's name");
        if b.find_person(called) is not None {
            raise PlanError(f"two people are named '{called}'");
        }
        b.add_person(called);
    }
    for raw in list_of(doc.get("teams"), "teams") {
        t = dict_of(raw, "a team");
        called = text_of(t.get("name"), "a team's name");
        if b.find_team(called) is not None {
            raise PlanError(f"two teams are named '{called}'");
        }
        team = b.add_team(called);
        for m in list_of(t.get("members"), f"team {called}'s members") {
            who = b.find_person(text_of(m, "a member's name"));
            if who is None {
                b.dropped.append(f"team {called} has member '{m}', who is not a person");
            } else {
                who +>:MemberOf:+> team;
            }
        }
    }
    raws: list[dict[str, any]] = [];
    for raw in list_of(doc.get("items"), "items") {
        d = dict_of(raw, "an item");
        called = text_of(d.get("name"), "an item's name");
        kind = text_of(d.get("kind", "task"), f"{called}'s kind");
        if b.find_item(called) is not None {
            raise PlanError(f"two items are named '{called}'");
        }
        done = d.get("done", False);
        if not isinstance(done, bool) {
            raise PlanError(f"{called}'s done should be true or false");
        }
        it: Item | None = None;
        if kind == "task" {
            est = int_of(d.get("estimate", 1), f"{called}'s estimate");
            it = Task(name=called, estimate=max(0, min(est, MAX_DAYS)), done=done);
        } elif kind == "approval" {
            if d.get("estimate") is not None {
                b.dropped.append(f"approval {called} has an estimate");
            }
            it = Approval(name=called, done=done);
        } elif kind == "milestone" {
            it = Milestone(name=called);
        } else {
            raise PlanError(
                f"{called} is of kind '{kind}', which is not task, approval or milestone"
            );
        }
        if it is not None {
            b.add_item(it);
        }
        raws.append(d);
    }
    for d in raws {
        it = b.item(text_of(d.get("name"), "an item's name"));
        def person_for(v: any, role: str) -> Person | None {
            who = b.find_person(text_of(v, f"{it.name}'s {role}"));
            if who is None {
                b.dropped.append(f"{it.name} has {role} '{v}', who is not a person");
            }
            return who;
        }
        if d.get("lead") is not None {
            lead = person_for(d.get("lead"), "lead");
            if lead is not None {
                lead +>:Leads:+> it;
            }
        }
        for h in list_of(d.get("helpers"), f"{it.name}'s helpers") {
            helper = person_for(h, "helper");
            if helper is not None {
                helper +>:Helps:+> it;
            }
        }
        if d.get("approver") is not None {
            approver = person_for(d.get("approver"), "approver");
            if approver is not None {
                approver +>:Approves:+> it;
            }
        }
        for raw in list_of(d.get("waits"), f"{it.name}'s waits") {
            w = dict_of(raw, f"a wait of {it.name}");
            on = text_of(w.get("on"), f"what {it.name} waits for");
            gap = int_of(w.get("gap", 0), f"the gap of {it.name}'s wait for {on}");
            reason = text_of(w.get("reason", ""), f"the reason of {it.name}'s wait for {on}");
            before = b.find_item(on);
            if before is None {
                b.dropped.append(f"{it.name} waits for '{on}', which is not an item");
            } else {
                it +>:WaitsFor(gap=max(0, min(gap, MAX_DAYS)), reason=reason):+> before;
            }
        }
    }
    return b;
}

impl load_board(path: str) -> Board {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}: start one with 'planboard init'");
    }
    text = "";
    try {
        with open(path) as f {
            text = f.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    try {
        return board_from_json(data);
    } except PlanError as e {
        raise PlanError(f"{path}: {e}; 'planboard check' lists every problem");
    }
}

impl save_board(b: Board, path: str) {
    if b.dropped {
        raise PlanError(
            f"{path} names things that do not exist ({b.dropped[0]}), and saving would lose them: "
                + "'planboard check' lists every problem, fix them by hand first",
        );
    }
    text = json.dumps(b.to_json(), indent=2) + "\n";
    try {
        with open(path, "w") as f {
            f.write(text);
        }
    } except OSError as e {
        raise PlanError(f"cannot write {path}: {e}");
    }
}

impl Board.items -> list[Item] {
    return sort_items([self ->:HasItem:->]);
}

impl Board.people -> list[Person] {
    return sorted([self ->:HasPerson:->], key=lambda (p: Person) -> str { p.name });
}

impl Board.teams -> list[Team] {
    return sorted([self ->:HasTeam:->], key=lambda (t: Team) -> str { t.name });
}

impl Board.find_item(called: str) -> Item | None {
    return self.named.get(called);
}

impl Board.find_person(called: str) -> Person | None {
    found = [self ->:HasPerson:-> [?name == called]];
    return found[0] if found else None;
}

impl Board.find_team(called: str) -> Team | None {
    found = [self ->:HasTeam:-> [?name == called]];
    return found[0] if found else None;
}

impl Board.item(called: str) -> Item {
    it = self.find_item(called);
    if it is None {
        raise PlanError(f"no item named '{called}'");
    }
    return it;
}

impl Board.person(called: str) -> Person {
    p = self.find_person(called);
    if p is None {
        raise PlanError(f"no person named '{called}'");
    }
    return p;
}

impl Board.team(called: str) -> Team {
    t = self.find_team(called);
    if t is None {
        raise PlanError(f"no team named '{called}'");
    }
    return t;
}

impl Board.add_item(it: Item) -> Item {
    if self.find_item(it.name) is not None {
        raise PlanError(f"there is already an item named '{it.name}'");
    }
    self +>:HasItem:+> it;
    self.named[it.name] = it;
    return it;
}

impl Board.add_person(called: str) -> Person {
    if self.find_person(called) is not None {
        raise PlanError(f"there is already a person named '{called}'");
    }
    return self +>:HasPerson:+> Person(name=called);
}

impl Board.add_team(called: str) -> Team {
    if self.find_team(called) is not None {
        raise PlanError(f"there is already a team named '{called}'");
    }
    return self +>:HasTeam:+> Team(name=called);
}

impl Board.lead_of(it: Item) -> Person | None {
    found = [it <-:Leads:<-];
    return found[0] if found else None;
}

impl Board.helpers_of(it: Item) -> list[Person] {
    return sorted([it <-:Helps:<-], key=lambda (p: Person) -> str { p.name });
}

impl Board.approver_of(it: Item) -> Person | None {
    found = [it <-:Approves:<-];
    return found[0] if found else None;
}

impl Board.owner_of(it: Item) -> Person | None {
    if isinstance(it, Approval) {
        return self.approver_of(it);
    }
    return self.lead_of(it);
}

impl Board.role_of(p: Person, it: Item) -> str {
    if it in [p ->:Leads:->] {
        return "lead";
    }
    if it in [p ->:Approves:->] {
        return "approver";
    }
    if it in [p ->:Helps:->] {
        return "helper";
    }
    return "";
}

impl Board.waits_of(it: Item) -> list[WaitsFor] {
    return sorted([edge it ->:WaitsFor:->], key=lambda (e: WaitsFor) -> str { target_of(e).name });
}

impl Board.waited_by(it: Item) -> list[WaitsFor] {
    return sorted([edge it <-:WaitsFor:<-], key=lambda (e: WaitsFor) -> str { source_of(e).name });
}

impl Board.is_done(it: Item) -> bool {
    if not isinstance(it, Milestone) {
        return it.done;
    }
    known: dict[str, bool] = {};
    def settle(m: Item, path: set[str]) -> bool {
        if not isinstance(m, Milestone) {
            return m.done;
        }
        if m.name in known {
            return known[m.name];
        }
        if m.name in path {
            return False;
        }
        path.add(m.name);
        result = len([m ->:WaitsFor:->]) > 0;
        for before in [m ->:WaitsFor:->] {
            if not settle(before, path) {
                result = False;
                break;
            }
        }
        path.remove(m.name);
        known[m.name] = result;
        return result;
    }
    return settle(it, set());
}

impl Board.to_json -> dict[str, any] {
    items: list[any] = [];
    for it in self.items() {
        row: dict[str, any] = {"name": it.name, "kind": it.kind()};
        if isinstance(it, Task) {
            row["estimate"] = it.estimate;
        }
        if not isinstance(it, Milestone) {
            row["done"] = it.done;
        }
        lead = self.lead_of(it);
        if lead is not None {
            row["lead"] = lead.name;
        }
        helpers = [p.name for p in self.helpers_of(it)];
        if helpers {
            row["helpers"] = helpers;
        }
        approver = self.approver_of(it);
        if approver is not None {
            row["approver"] = approver.name;
        }
        waits: list[any] = [];
        for e in self.waits_of(it) {
            w: dict[str, any] = {"on": target_of(e).name};
            if e.gap {
                w["gap"] = e.gap;
            }
            if e.reason {
                w["reason"] = e.reason;
            }
            waits.append(w);
        }
        if waits {
            row["waits"] = waits;
        }
        items.append(row);
    }
    teams: list[any] = [];
    for t in self.teams() {
        members = sorted([p.name for p in [t <-:MemberOf:<-]]);
        teams.append({"name": t.name, "members": members});
    }
    return {
        "planboard": 1,
        "project": self.project,
        "start": self.start,
        "holidays": sorted(self.holidays),
        "people": [p.name for p in self.people()],
        "teams": teams,
        "items": items,
    };
}

impl Board.assign(it: Item, who: Person, role: str) -> str {
    if isinstance(it, Milestone) {
        raise PlanError(f"{it.name} is a milestone, and a milestone has nobody on it");
    }
    if isinstance(it, Approval) and role != "approver" {
        raise PlanError(f"{it.name} is an approval: it has one approver and no {role}s");
    }
    if isinstance(it, Task) and role == "approver" {
        raise PlanError(f"{it.name} is a task: it has a lead and helpers, not an approver");
    }
    now = self.role_of(who, it);
    if now == role {
        return f"{who.name} is {role} of {it.name} already.";
    }
    if role == "lead" or role == "approver" {
        holder = self.owner_of(it);
        if holder is not None and holder != who and role == "lead" {
            raise PlanError(
                f"{it.name} has lead {holder.name} already: a task has one lead at most ('unassign "
                f"{it.name} {holder.name}' first)",
            );
        }
        if holder is not None and role == "approver" {
            holder del ->:Approves:-> it;
        }
    }
    who del ->:Helps:-> it;
    who del ->:Leads:-> it;
    if role == "lead" {
        who +>:Leads:+> it;
    } elif role == "helper" {
        who +>:Helps:+> it;
    } else {
        who +>:Approves:+> it;
    }
    if now {
        return f"{who.name} is now {role} of {it.name}, no longer {now}.";
    }
    return f"{who.name} is now {role} of {it.name}.";
}

impl Board.unassign(it: Item, who: Person) -> str {
    now = self.role_of(who, it);
    if not now {
        raise PlanError(f"{who.name} is not on {it.name}");
    }
    if now == "approver" {
        raise PlanError(
            f"{who.name} is the approver of {it.name}, and an approval has exactly one: assign "
            f"another approver instead",
        );
    }
    who del ->:Leads:-> it;
    who del ->:Helps:-> it;
    return f"{who.name} is no longer {now} of {it.name}.";
}

impl Board.set_wait(it: Item, before: Item, gap: int, reason: str) -> bool {
    for e in [edge it ->:WaitsFor:->] {
        if target_of(e) == before {
            e.gap = gap;
            e.reason = reason;
            return False;
        }
    }
    it +>:WaitsFor(gap=gap, reason=reason):+> before;
    return True;
}

impl Board.drop_wait(it: Item, before: Item) -> bool {
    if before not in [it ->:WaitsFor:->] {
        return False;
    }
    it del ->:WaitsFor:-> before;
    return True;
}
