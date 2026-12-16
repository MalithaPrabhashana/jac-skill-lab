impl Findings.add(line: str) {
    if line not in self.problems {
        self.problems.append(line);
    }
}

impl is_text(v: any) -> bool {
    return isinstance(v, str) and len(v) > 0;
}

impl is_count(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool) and v >= 0;
}

impl is_day(v: any) -> bool {
    if not isinstance(v, str) {
        return False;
    }
    try {
        date.fromisoformat(v);
        return True;
    } except ValueError {
        return False;
    }
}

impl list_at(doc: dict[str, any], key: str, where: str, f: Findings) -> list[any] {
    v = doc.get(key);
    if v is None {
        return [];
    }
    if not isinstance(v, list) {
        f.add(f"{where}: '{key}' should be a list");
        return [];
    }
    xs: list[any] = v;
    return xs;
}

impl names_at(doc: dict[str, any], key: str, where: str, f: Findings) -> list[str] {
    found: list[str] = [];
    for v in list_at(doc, key, where, f) {
        if not is_text(v) {
            f.add(f"{where}: '{key}' holds {json_text(v)}, which is not a name");
        } else {
            s: str = v;
            if s in found {
                f.add(f"{where}: '{key}' names {s} twice");
            } else {
                found.append(s);
            }
        }
    }
    return found;
}

impl json_text(v: any) -> str {
    return repr(v);
}

impl check_plan(data: any) -> list[str] {
    f = Findings();
    if not isinstance(data, dict) {
        f.add("the plan is not a JSON object");
        return f.problems;
    }
    doc: dict[str, any] = data;
    if not is_text(doc.get("project")) {
        f.add("the plan has no project name");
    }
    if not is_day(doc.get("start")) {
        f.add(f"the plan's start date {json_text(doc.get('start'))} is not a date (YYYY-MM-DD)");
    }
    for v in list_at(doc, "holidays", "the plan", f) {
        if not is_day(v) {
            f.add(f"holiday {json_text(v)} is not a date (YYYY-MM-DD)");
        }
    }
    people = names_at(doc, "people", "the plan", f);
    check_teams(doc, people, f);
    waits = check_items(doc, people, f);
    for cycle in find_cycles(waits) {
        f.add("loop: " + " waits for ".join(cycle));
    }
    return f.problems;
}

impl check_teams(doc: dict[str, any], people: list[str], f: Findings) {
    seen: list[str] = [];
    for v in list_at(doc, "teams", "the plan", f) {
        if not isinstance(v, dict) {
            f.add(f"team {json_text(v)} should be an object with a name and members");
            continue;
        }
        rec: dict[str, any] = v;
        if not is_text(rec.get("name")) {
            f.add(f"a team has no name: {json_text(v)}");
            continue;
        }
        called: str = rec["name"];
        if called in seen {
            f.add(f"team {called}: there are two teams with this name");
        }
        seen.append(called);
        for who in names_at(rec, "members", f"team {called}", f) {
            if who not in people {
                f.add(f"team {called}: member '{who}' is not a person in the plan");
            }
        }
    }
}

impl check_items(doc: dict[str, any], people: list[str], f: Findings) -> dict[str, list[str]] {
    recs: list[dict[str, any]] = [];
    waits: dict[str, list[str]] = {};
    for v in list_at(doc, "items", "the plan", f) {
        if not isinstance(v, dict) {
            f.add(f"item {json_text(v)} should be an object");
            continue;
        }
        rec: dict[str, any] = v;
        if not is_text(rec.get("name")) {
            f.add(f"an item has no name: {json_text(v)}");
            continue;
        }
        called: str = rec["name"];
        if called in waits {
            f.add(f"item {called}: there are two items with this name");
            continue;
        }
        waits[called] = [];
        recs.append(rec);
    }
    for rec in recs {
        check_item(rec, people, waits, f);
    }
    return waits;
}

impl check_item(rec: dict[str, any], people: list[str], waits: dict[str, list[str]], f: Findings) {
    called: str = rec["name"];
    where = f"item {called}";
    kind = rec.get("kind");
    if kind not in KINDS {
        f.add(f"{where}: kind {json_text(kind)} is not task, approval or milestone");
    }
    has_estimate = rec.get("estimate") is not None;
    lead = rec.get("lead");
    helpers = names_at(rec, "helpers", where, f);
    approver = rec.get("approver");
    if kind == "task" {
        if not is_count(rec.get("estimate")) {
            f.add(
                f"{where}: a task needs an estimate of 0 or more working days, and has "
                f"{json_text(rec.get('estimate'))}",
            );
        }
        if approver is not None {
            f.add(f"{where}: a task has no approver; use lead or helpers");
        }
    } elif kind == "approval" {
        if has_estimate {
            f.add(f"{where}: an approval has no estimate (it always takes 1 working day)");
        }
        if approver is None or approver == "" or approver == [] {
            f.add(f"{where}: an approval needs exactly one approver, and has none");
        } elif isinstance(approver, list) {
            f.add(
                f"{where}: an approval needs exactly one approver, and has {json_text(approver)}"
            );
        } elif not is_text(approver) {
            f.add(f"{where}: approver {json_text(approver)} is not a name");
        }
        if lead is not None or helpers {
            f.add(f"{where}: an approval has only its approver, no lead or helpers");
        }
    } elif kind == "milestone" {
        if lead is not None or helpers or approver is not None {
            f.add(f"{where}: a milestone has nobody assigned, and this one has people");
        }
        if has_estimate {
            f.add(f"{where}: a milestone takes no time and has no estimate");
        }
        if rec.get("done") == True {
            f.add(
                f"{where}: a milestone cannot be marked done by hand; it is done when what it "
                f"waits for is done",
            );
        }
    }
    done = rec.get("done");
    if done is not None and not isinstance(done, bool) {
        f.add(f"{where}: done should be true or false, and is {json_text(done)}");
    }
    if lead is not None {
        if not is_text(lead) {
            f.add(f"{where}: lead {json_text(lead)} is not a name; a task has one lead at most");
        } elif lead not in people {
            f.add(f"{where}: lead '{lead}' is not a person in the plan");
        } elif lead in helpers {
            f.add(f"{where}: '{lead}' is both lead and helper");
        }
    }
    for who in helpers {
        if who not in people {
            f.add(f"{where}: helper '{who}' is not a person in the plan");
        }
    }
    if is_text(approver) and approver not in people {
        f.add(f"{where}: approver '{approver}' is not a person in the plan");
    }
    for v in list_at(rec, "waits", where, f) {
        if not isinstance(v, dict) {
            f.add(
                f"{where}: wait {json_text(v)} should be an object with 'on', 'gap' and 'reason'"
            );
            continue;
        }
        w: dict[str, any] = v;
        on = w.get("on");
        if not is_text(on) {
            f.add(f"{where}: a wait has no item to wait for: {json_text(v)}");
            continue;
        }
        target: str = on;
        if target not in waits {
            f.add(f"{where}: waits for '{target}', which is not an item in the plan");
        } elif target in waits[called] {
            f.add(f"{where}: waits for '{target}' twice");
        } else {
            waits[called].append(target);
        }
        if w.get("gap") is not None and not is_count(w.get("gap")) {
            f.add(
                f"{where}: the gap after '{target}' should be 0 or more working days, and is "
                f"{json_text(w.get('gap'))}",
            );
        }
        reason = w.get("reason");
        if reason is not None and not isinstance(reason, str) {
            f.add(f"{where}: the reason for waiting for '{target}' should be text");
        }
    }
}

impl find_cycles(waits: dict[str, list[str]]) -> list[list[str]] {
    state: dict[str, int] = {};
    found: list[list[str]] = [];
    keys: set[str] = set();
    for root_name in waits {
        if state.get(root_name, 0) != 0 {
            continue;
        }
        path: list[str] = [root_name];
        next_at: list[int] = [0];
        state[root_name] = 1;
        while path {
            n = path[-1];
            i = next_at[-1];
            outs = waits.get(n, []);
            if i >= len(outs) {
                state[n] = 2;
                path.pop();
                next_at.pop();
                continue;
            }
            next_at[-1] = i + 1;
            m = outs[i];
            s = state.get(m, 0);
            if s == 1 {
                cycle = path[path.index(m):];
                first = cycle.index(min(cycle));
                turned = cycle[first:] + cycle[:first];
                key = " ".join(turned);
                if key not in keys {
                    keys.add(key);
                    found.append(turned + [turned[0]]);
                }
            } elif s == 0 {
                state[m] = 1;
                path.append(m);
                next_at.append(0);
            }
        }
    }
    return found;
}
