impl Findings.add(text: str) {
    self.problems.append(text);
}

impl is_text(v: any) -> bool {
    return isinstance(v, str);
}

impl is_count(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool);
}

impl good_date(v: any) -> bool {
    if not isinstance(v, str) {
        return False;
    }
    text: str = v;
    if re.match("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", text) is None {
        return False;
    }
    try {
        date.fromisoformat(text);
    } except ValueError {
        return False;
    }
    return True;
}

impl show(v: any) -> str {
    try {
        return json.dumps(v);
    } except Exception {
        return str(v);
    }
}

impl strong_parts(links: dict[str, list[str]]) -> list[list[str]] {
    index: dict[str, int] = {};
    low: dict[str, int] = {};
    on_stack: set[str] = set();
    stack: list[str] = [];
    parts: list[list[str]] = [];
    counter = 0;
    for first in sorted(links) {
        if first in index {
            continue;
        }
        work: list[tuple[str, int]] = [(first, 0)];
        index[first] = counter;
        low[first] = counter;
        counter += 1;
        stack.append(first);
        on_stack.add(first);
        while work {
            (at, pos) = work[-1];
            nexts = links.get(at, []);
            if pos < len(nexts) {
                work[-1] = (at, pos + 1);
                n = nexts[pos];
                if n not in links {
                    continue;
                }
                if n not in index {
                    index[n] = counter;
                    low[n] = counter;
                    counter += 1;
                    stack.append(n);
                    on_stack.add(n);
                    work.append((n, 0));
                } elif n in on_stack {
                    low[at] = min(low[at], index[n]);
                }
                continue;
            }
            work.pop();
            if work {
                (parent, _) = work[-1];
                low[parent] = min(low[parent], low[at]);
            }
            if low[at] == index[at] {
                part: list[str] = [];
                while True {
                    top = stack.pop();
                    on_stack.remove(top);
                    part.append(top);
                    if top == at {
                        break;
                    }
                }
                parts.append(sorted(part));
            }
        }
    }
    return parts;
}

impl find_loops(links: dict[str, list[str]]) -> list[list[str]] {
    loops: list[list[str]] = [];
    for part in strong_parts(links) {
        members = set(part);
        start = part[0];
        if len(part) == 1 and start not in links.get(start, []) {
            continue;
        }
        path: list[str] = [start];
        at = start;
        while True {
            choices = sorted([n for n in links.get(at, []) if n in members]);
            following = start if start in choices else choices[0];
            if following in path {
                path = path[path.index(following):];
                path.append(following);
                break;
            }
            path.append(following);
            at = following;
        }
        loops.append(path);
    }
    return sorted(loops, key=lambda (p: list[str]) -> str { p[0] });
}

impl check_plan(data: any) -> Findings {
    f = Findings();
    if not isinstance(data, dict) {
        f.add("the plan is not a JSON object");
        return f;
    }
    doc: dict[str, any] = data;
    if not is_text(doc.get("project")) or not doc.get("project") {
        f.add("the plan has no project name (\"project\")");
    }
    if not good_date(doc.get("start")) {
        f.add(
            f"the plan's start date (\"start\") is {show(doc.get('start'))}, not a date of the "
            f"form YYYY-MM-DD",
        );
    }
    holidays = doc.get("holidays", []);
    if not isinstance(holidays, list) {
        f.add("\"holidays\" is not a list");
    } else {
        for h in holidays {
            if not good_date(h) {
                f.add(f"holiday {show(h)} is not a date of the form YYYY-MM-DD");
            }
        }
    }
    people: set[str] = set();
    raw_people = doc.get("people", []);
    if not isinstance(raw_people, list) {
        f.add("\"people\" is not a list");
    } else {
        for p in raw_people {
            if not is_text(p) or not p {
                f.add(f"a person's name is {show(p)}, not text");
            } elif p in people {
                f.add(f"two people are named '{p}'");
            } else {
                people.add(p);
            }
        }
    }
    f.people = len(people);
    def need_person(v: any, where: str) {
        if not is_text(v) {
            f.add(f"{where} is {show(v)}, not a person's name");
        } elif v not in people {
            f.add(f"{where} is '{v}', who is not a person in the plan");
        }
    }
    teams: set[str] = set();
    raw_teams = doc.get("teams", []);
    if not isinstance(raw_teams, list) {
        f.add("\"teams\" is not a list");
    } else {
        for t in raw_teams {
            if not isinstance(t, dict) {
                f.add(f"a team is {show(t)}, not an object");
                continue;
            }
            team: dict[str, any] = t;
            called = team.get("name");
            if not is_text(called) or not called {
                f.add(f"a team has no name: {show(t)}");
                continue;
            }
            if called in teams {
                f.add(f"two teams are named '{called}'");
            }
            teams.add(called);
            members = team.get("members", []);
            if not isinstance(members, list) {
                f.add(f"the members of team {called} are not a list");
                continue;
            }
            for m in members {
                need_person(m, f"a member of team {called}");
            }
        }
    }
    f.teams = len(teams);
    raw_items = doc.get("items", []);
    if not isinstance(raw_items, list) {
        f.add("\"items\" is not a list");
        return f;
    }
    names: set[str] = set();
    for r in raw_items {
        if isinstance(r, dict) {
            row: dict[str, any] = r;
            if is_text(row.get("name")) and row.get("name") {
                if row["name"] in names {
                    f.add(f"two items are named '{row['name']}'");
                }
                names.add(row["name"]);
            }
        }
    }
    f.items = len(names);
    links: dict[str, list[str]] = {n: [] for n in names};
    for r in raw_items {
        if not isinstance(r, dict) {
            f.add(f"an item is {show(r)}, not an object");
            continue;
        }
        row: dict[str, any] = r;
        called = row.get("name");
        if not is_text(called) or not called {
            f.add(f"an item has no name: {show(r)}");
            continue;
        }
        kind = row.get("kind", "task");
        label = f"{kind} {called}" if is_text(kind) else f"item {called}";
        if kind not in ["task", "approval", "milestone"] {
            f.add(f"item {called} is of kind {show(kind)}, not task, approval or milestone");
        }
        if "done" in row and not isinstance(row["done"], bool) {
            f.add(f"{label} has done {show(row['done'])}, not true or false");
        }
        has_lead = row.get("lead") is not None;
        helpers = row.get("helpers", []);
        if not isinstance(helpers, list) {
            f.add(f"the helpers of {label} are not a list");
            helpers = [];
        }
        has_approver = row.get("approver") is not None;
        has_estimate = row.get("estimate") is not None;
        if kind == "task" {
            if not has_estimate {
                f.add(f"{label} has no estimate");
            } elif not is_count(row["estimate"]) or row["estimate"] < 1 {
                f.add(
                    f"{label} has estimate {show(row['estimate'])}, not a whole number of working "
                    f"days, 1 or more",
                );
            }
            if has_approver {
                f.add(f"{label} has an approver: only an approval has one");
            }
        } elif kind == "approval" {
            if has_estimate {
                f.add(f"{label} has an estimate: an approval always takes 1 working day");
            }
            if not has_approver {
                f.add(f"{label} has no approver");
            }
            if has_lead or helpers {
                f.add(f"{label} has a lead or helpers: an approval has only its approver");
            }
        } elif kind == "milestone" {
            if has_lead or helpers or has_approver {
                f.add(f"{label} has people on it: a milestone has nobody assigned");
            }
            if has_estimate {
                f.add(f"{label} has an estimate: a milestone takes no time");
            }
            if row.get("done") == True {
                f.add(
                    f"{label} is marked done by hand: a milestone is done when everything it waits "
                    f"for is done",
                );
            }
        }
        if has_lead {
            need_person(row["lead"], f"the lead of {label}");
        }
        for h in helpers {
            need_person(h, f"a helper of {label}");
            if has_lead and h == row["lead"] {
                f.add(f"{h} is both lead and helper of {label}");
            }
        }
        if has_approver {
            need_person(row["approver"], f"the approver of {label}");
        }
        waits = row.get("waits", []);
        if not isinstance(waits, list) {
            f.add(f"the waits of {label} are not a list");
            continue;
        }
        seen: set[str] = set();
        for w in waits {
            if not isinstance(w, dict) {
                f.add(f"a wait of {label} is {show(w)}, not an object");
                continue;
            }
            rule: dict[str, any] = w;
            on = rule.get("on");
            if not is_text(on) {
                f.add(f"a wait of {label} names {show(on)}, not an item");
                continue;
            }
            if on not in names {
                f.add(f"{label} waits for '{on}', which is not an item in the plan");
            } elif on in seen {
                f.add(f"{label} waits for {on} twice");
            } else {
                links[called].append(on);
            }
            seen.add(on);
            if "gap" in rule and (not is_count(rule["gap"]) or rule["gap"] < 0) {
                f.add(
                    f"the wait of {label} for {on} has gap {show(rule['gap'])}, not a whole number "
                    f"of working days",
                );
            }
            if "reason" in rule and not is_text(rule["reason"]) {
                f.add(f"the wait of {label} for {on} has reason {show(rule['reason'])}, not text");
            }
        }
    }
    for path in find_loops(links) {
        f.add(f"loop: {loop_text(path)}");
    }
    return f;
}

impl check_file(path: str) -> Findings {
    if not os.path.exists(path) {
        raise PlanError(f"there is no plan at {path}");
    }
    text = "";
    try {
        with open(path) as fh {
            text = fh.read();
        }
    } except OSError as e {
        raise PlanError(f"cannot read {path}: {e}");
    }
    data: any = None;
    try {
        data = json.loads(text);
    } except ValueError as e {
        found = Findings();
        found.add(f"{path} is not valid JSON: {e}");
        return found;
    }
    return check_plan(data);
}
