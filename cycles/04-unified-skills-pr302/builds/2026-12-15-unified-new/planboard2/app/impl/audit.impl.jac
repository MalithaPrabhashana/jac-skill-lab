impl json_text(value: any) -> str {
    try {
        return json.dumps(value);
    } except Exception {
        return str(value);
    }
}

impl Audit.note(text: str, blocking: bool = False) {
    self.found.append(Problem(text=text, blocking=blocking));
}

impl Audit.is_count(value: any) -> bool {
    return isinstance(value, int) and not isinstance(value, bool);
}

impl Audit.names_in(value: any, what: str) -> list[str] {
    out: list[str] = [];
    if not isinstance(value, list) {
        self.note(f"{what} is not a list of names", True);
        return out;
    }
    for v in value {
        if isinstance(v, str) and v.strip() != "" {
            out.append(v);
        } else {
            self.note(f"{what} holds {json_text(v)}, which is not a name", True);
        }
    }
    return out;
}

impl Audit.top(raw: dict[str, any]) {
    called: any = raw.get("project", None);
    if not isinstance(called, str) or called.strip() == "" {
        self.note("the plan has no project name");
    }
    start: any = raw.get("start", None);
    if not isinstance(start, str) {
        self.note("the plan has no start date");
    } else {
        try {
            date.fromisoformat(start);
        } except ValueError {
            self.note(f"the start date '{start}' is not a date (YYYY-MM-DD)");
        }
    }
    for h in self.names_in(raw.get("holidays", []), "holidays") {
        try {
            date.fromisoformat(h);
        } except ValueError {
            self.note(f"the holiday '{h}' is not a date (YYYY-MM-DD)");
        }
    }
    for who in self.names_in(raw.get("people", []), "people") {
        if who in self.people {
            self.note(f"the person '{who}' is listed twice");
        }
        self.people.add(who);
    }
}

impl Audit.teams(raw: dict[str, any]) {
    value: any = raw.get("teams", []);
    if not isinstance(value, list) {
        self.note("teams is not a list", True);
        return;
    }
    seen: set[str] = set();
    for t in value {
        if not isinstance(t, dict) {
            self.note(f"teams holds {json_text(t)}, which is not a team", True);
            continue;
        }
        called: any = t.get("name", None);
        if not isinstance(called, str) or called.strip() == "" {
            self.note("a team has no name", True);
            continue;
        }
        if called in seen {
            self.note(f"the team '{called}' is listed twice", True);
        }
        seen.add(called);
        for m in self.names_in(t.get("members", []), f"the members of team '{called}'") {
            if m not in self.people {
                self.note(
                    f"team '{called}' has the member '{m}', and there is no person named '{m}'",
                    True,
                );
            }
        }
    }
}

impl Audit.item_entries(raw: dict[str, any]) -> list[dict[str, any]] {
    out: list[dict[str, any]] = [];
    value: any = raw.get("items", []);
    if not isinstance(value, list) {
        self.note("items is not a list", True);
        return out;
    }
    for v in value {
        if not isinstance(v, dict) {
            self.note(f"items holds {json_text(v)}, which is not an item", True);
            continue;
        }
        rec: dict[str, any] = v;
        called: any = rec.get("name", None);
        if not isinstance(called, str) or called.strip() == "" {
            self.note("an item has no name", True);
            continue;
        }
        if called in self.items {
            self.note(f"the item '{called}' is listed twice", True);
            continue;
        }
        self.items.add(called);
        out.append(rec);
    }
    return out;
}

impl Audit.person_ref(value: any, what: str) -> str | None {
    if value is None {
        return None;
    }
    if not isinstance(value, str) {
        self.note(f"{what} is {json_text(value)}, which is not a name", True);
        return None;
    }
    if value not in self.people {
        self.note(f"{what} is '{value}', and there is no person named '{value}'", True);
    }
    return value;
}

impl Audit.item(rec: dict[str, any]) {
    called: str = rec["name"];
    kind_name: any = rec.get("kind", None);
    if kind_name not in ["task", "approval", "milestone"] {
        self.note(
            f"item '{called}' has the kind {json_text(kind_name)}; an item is a task, an approval "
            f"or a milestone",
            True,
        );
        return;
    }
    done: any = rec.get("done", False);
    if not isinstance(done, bool) {
        self.note(f"item '{called}' has done = {json_text(done)}; it is true or false", True);
    }
    est: any = rec.get("estimate", None);
    if est is not None and not self.is_count(est) {
        self.note(
            f"item '{called}' has the estimate {json_text(est)}, which is not a whole number of "
            f"days",
            True,
        );
    }
    lead = self.person_ref(rec.get("lead", None), f"the lead of '{called}'");
    helpers = self.names_in(rec.get("helpers", []), f"the helpers of '{called}'");
    for h in helpers {
        if h not in self.people {
            self.note(f"'{called}' has the helper '{h}', and there is no person named '{h}'", True);
        }
    }
    approver = self.person_ref(rec.get("approver", None), f"the approver of '{called}'");
    if kind_name == "task" {
        if est is None {
            self.note(f"task '{called}' has no estimate");
        } elif self.is_count(est) and est < 0 {
            self.note(f"task '{called}' has a negative estimate, {est}");
        }
        if approver is not None {
            self.note(f"task '{called}' has an approver; only an approval has one");
        }
        if lead is not None and lead in helpers {
            self.note(f"'{lead}' is both the lead and a helper of '{called}'");
        }
    } elif kind_name == "approval" {
        if approver is None {
            self.note(f"approval '{called}' has no approver");
        }
        if est is not None {
            self.note(
                f"approval '{called}' has an estimate; an approval always takes 1 working day"
            );
        }
        if lead is not None or helpers {
            self.note(f"approval '{called}' has a lead or helpers; its one person is its approver");
        }
    } else {
        if lead is not None or helpers or approver is not None {
            self.note(f"milestone '{called}' has people on it; nobody is assigned to a milestone");
        }
        if est is not None {
            self.note(f"milestone '{called}' has an estimate; a milestone takes no time");
        }
        if done is True {
            self.note(
                f"milestone '{called}' is marked done; a milestone is done when everything it "
                f"waits for is, never by hand",
            );
        }
    }
    self.wait_list(called, rec.get("waits_for", []));
}

impl Audit.wait_list(called: str, value: any) {
    targets: list[str] = [];
    self.waits[called] = targets;
    if not isinstance(value, list) {
        self.note(f"what '{called}' waits for is not a list", True);
        return;
    }
    for w in value {
        if not isinstance(w, dict) {
            self.note(f"'{called}' waits for {json_text(w)}, which is not a wait", True);
            continue;
        }
        target: any = w.get("item", None);
        if not isinstance(target, str) {
            self.note(f"'{called}' has a wait that names no item", True);
            continue;
        }
        gap: any = w.get("gap", 0);
        if not self.is_count(gap) {
            self.note(
                f"the wait of '{called}' for '{target}' has the gap {json_text(gap)}, which is not "
                f"a whole number of days",
                True,
            );
        } elif gap < 0 {
            self.note(f"the wait of '{called}' for '{target}' has a negative gap, {gap}");
        }
        reason: any = w.get("reason", "");
        if reason is not None and not isinstance(reason, str) {
            self.note(f"the wait of '{called}' for '{target}' has a reason that is not text", True);
        }
        if target in targets {
            self.note(f"'{called}' waits for '{target}' twice");
        }
        targets.append(target);
    }
}

impl Audit.shortest_loop(start: str, within: set[str]) -> list[str] {
    came: dict[str, str] = {};
    frontier = [start];
    while frontier {
        nxt_frontier: list[str] = [];
        for at in frontier {
            for nxt in self.waits.get(at, []) {
                if nxt == start {
                    path = [at];
                    while path[-1] != start {
                        path.append(came[path[-1]]);
                    }
                    path.reverse();
                    return path + [start];
                }
                if nxt in within and nxt not in came {
                    came[nxt] = at;
                    nxt_frontier.append(nxt);
                }
            }
        }
        frontier = nxt_frontier;
    }
    return [];
}

impl Audit.groups -> list[set[str]] {
    index: dict[str, int] = {};
    low: dict[str, int] = {};
    on_stack: set[str] = set();
    stack: list[str] = [];
    out: list[set[str]] = [];
    counter = 0;
    for start in sorted(self.waits.keys()) {
        if start in index {
            continue;
        }
        work: list[tuple[str, int]] = [(start, 0)];
        index[start] = counter;
        low[start] = counter;
        counter += 1;
        stack.append(start);
        on_stack.add(start);
        while work {
            (at, i) = work[-1];
            nexts = [n for n in self.waits.get(at, []) if n in self.items];
            if i < len(nexts) {
                work[-1] = (at, i + 1);
                nxt = nexts[i];
                if nxt not in index {
                    index[nxt] = counter;
                    low[nxt] = counter;
                    counter += 1;
                    stack.append(nxt);
                    on_stack.add(nxt);
                    work.append((nxt, 0));
                } elif nxt in on_stack {
                    low[at] = min(low[at], index[nxt]);
                }
                continue;
            }
            work.pop();
            if work {
                parent = work[-1][0];
                low[parent] = min(low[parent], low[at]);
            }
            if low[at] == index[at] {
                group: set[str] = set();
                forever {
                    m = stack.pop();
                    on_stack.discard(m);
                    group.add(m);
                    if m == at {
                        break;
                    }
                }
                if len(group) > 1 or at in self.waits.get(at, []) {
                    out.append(group);
                }
            }
        }
    }
    return out;
}

impl Audit.loops {
    for group in sorted(self.groups(), key=lambda (g: set[str]) -> str { min(g) }) {
        first = min(group);
        cycle = self.shortest_loop(first, group);
        text = f"loop: {' -> '.join(cycle)} (each waits for the next)";
        caught = sorted([m for m in group if m not in cycle]);
        if caught {
            text += f"; also caught in it: {', '.join(caught)}";
        }
        self.note(text);
    }
}

impl audit_plan(raw: dict[str, any]) -> list[Problem] {
    a = Audit();
    a.top(raw);
    a.teams(raw);
    records = a.item_entries(raw);
    for rec in records {
        a.item(rec);
    }
    for (called, targets) in a.waits.items() {
        for target in targets {
            if target not in a.items {
                a.note(
                    f"'{called}' waits for '{target}', and there is no item named '{target}'", True
                );
            }
        }
    }
    a.loops();
    return a.found;
}

impl blocking_problems(raw: dict[str, any]) -> list[Problem] {
    return [x for x in audit_plan(raw) if x.blocking];
}
