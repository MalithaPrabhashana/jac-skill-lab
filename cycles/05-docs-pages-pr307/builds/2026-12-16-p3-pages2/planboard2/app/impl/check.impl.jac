impl is_whole(v: any) -> bool {
    return isinstance(v, int) and not isinstance(v, bool) and int_of(v, -1) >= 0;
}

impl field_problems(data: dict[str, any]) -> list[str] {
    found: list[str] = [];
    if text_of(data.get("project")) == "" {
        found.append("the plan has no project name");
    }
    start = data.get("start");
    try {
        parse_date(text_of(start));
    } except PlanError {
        found.append(
            f"the plan's start date {json.dumps(start)} is not a date of the form YYYY-MM-DD"
        );
    }
    holidays = data.get("holidays", []);
    if not isinstance(holidays, list) {
        found.append("holidays is not a list of dates");
    }
    for h in list_of(holidays) {
        try {
            parse_date(text_of(h));
        } except PlanError {
            found.append(f"holiday {json.dumps(h)} is not a date of the form YYYY-MM-DD");
        }
    }
    return found;
}

impl people_problems(data: dict[str, any], people: set[str]) -> list[str] {
    found: list[str] = [];
    raw = data.get("people", []);
    if not isinstance(raw, list) {
        return ["people is not a list of names"];
    }
    for p in list_of(raw) {
        pname = text_of(p);
        if pname == "" {
            found.append(f"person {json.dumps(p)} is not a name");
        } elif pname in people {
            found.append(f"person '{pname}' is listed twice");
        } else {
            people.add(pname);
        }
    }
    return found;
}

impl team_problems(data: dict[str, any], people: set[str]) -> list[str] {
    found: list[str] = [];
    raw = data.get("teams", []);
    if not isinstance(raw, list) {
        return ["teams is not a list"];
    }
    teams: set[str] = set();
    for t in list_of(raw) {
        if not isinstance(t, dict) {
            found.append(f"team {json.dumps(t)} is not an object with a name and members");
            continue;
        }
        tdata: dict[str, any] = t;
        tname = text_of(tdata.get("name"));
        if tname == "" {
            found.append("a team has no name");
            continue;
        }
        if tname in teams {
            found.append(f"team '{tname}' is listed twice");
            continue;
        }
        teams.add(tname);
        for m in list_of(tdata.get("members", [])) {
            if text_of(m) not in people {
                found.append(
                    f"team '{tname}' has member {json.dumps(m)}, who is not a person in the plan"
                );
            }
        }
    }
    return found;
}

impl item_problems(
    idata: dict[str, any], label: str, people: set[str], items: set[str]
) -> list[str] {
    found: list[str] = [];
    kind = text_of(idata.get("kind"));
    lead = idata.get("lead");
    helpers = list_of(idata.get("helpers", []));
    has_lead = lead is not None and lead != "";
    if kind == "task" {
        if "estimate" not in idata {
            found.append(f"task {label} has no estimate");
        } elif not is_whole(idata.get("estimate")) {
            found.append(
                f"task {label} has estimate {json.dumps(idata.get('estimate'))}: it should be 0 or "
                f"more working days",
            );
        }
        if idata.get("approver") {
            found.append(f"task {label} has an approver: a task has a lead and helpers");
        }
    } elif kind == "approval" {
        approver = idata.get("approver");
        if approver is None or approver == "" {
            found.append(f"approval {label} has no approver");
        } elif text_of(approver) not in people {
            found.append(
                f"approval {label} has approver {json.dumps(approver)}, who is not a person in the "
                f"plan",
            );
        }
        if "estimate" in idata {
            found.append(
                f"approval {label} has an estimate: an approval always takes 1 working day"
            );
        }
        if has_lead or helpers {
            found.append(
                f"approval {label} has a lead or helpers: an approval has only its approver"
            );
        }
    } elif kind == "milestone" {
        named = [text_of(x) for x in [lead, idata.get("approver")] + helpers if x];
        if named {
            found.append(
                f"milestone {label} has people ({', '.join(named)}): nobody is assigned to a "
                f"milestone",
            );
        }
        if "estimate" in idata {
            found.append(f"milestone {label} has an estimate: a milestone takes no time");
        }
        if idata.get("done") == True {
            found.append(
                f"milestone {label} is marked done by hand: it is done when everything it waits "
                f"for is done",
            );
        }
    } else {
        found.append(
            f"item {label} has kind {json.dumps(idata.get('kind'))}: it should be task, approval "
            f"or milestone",
        );
    }
    if "done" in idata and not isinstance(idata.get("done"), bool) {
        found.append(
            f"item {label} has done {json.dumps(idata.get('done'))}: it should be true or false"
        );
    }
    if kind != "approval" and kind != "milestone" {
        if has_lead and text_of(lead) not in people {
            found.append(
                f"item {label} has lead {json.dumps(lead)}, who is not a person in the plan"
            );
        }
        for h in helpers {
            if text_of(h) not in people {
                found.append(
                    f"item {label} has helper {json.dumps(h)}, who is not a person in the plan"
                );
            }
        }
    }
    waited: set[str] = set();
    for w in list_of(idata.get("waits_for", [])) {
        if not isinstance(w, dict) {
            found.append(
                f"item {label} has a wait {json.dumps(w)} that is not an object with an item"
            );
            continue;
        }
        wdata: dict[str, any] = w;
        on = text_of(wdata.get("item"));
        if on not in items {
            found.append(
                f"item {label} waits for {json.dumps(wdata.get('item'))}, which is not an item in "
                f"the plan",
            );
        } elif on in waited {
            found.append(f"item {label} waits for '{on}' twice");
        }
        waited.add(on);
        if "gap" in wdata and not is_whole(wdata.get("gap")) {
            found.append(
                f"item {label} waits for '{on}' with gap {json.dumps(wdata.get('gap'))}: it should "
                f"be 0 or more working days",
            );
        }
        if "reason" in wdata and not isinstance(wdata.get("reason"), str) {
            found.append(f"item {label} waits for '{on}' with a reason that is not text");
        }
    }
    return found;
}

impl items_problems(data: dict[str, any], people: set[str]) -> list[str] {
    raw = data.get("items", []);
    if not isinstance(raw, list) {
        return ["items is not a list"];
    }
    found: list[str] = [];
    items: set[str] = set();
    for i in list_of(raw) {
        if isinstance(i, dict) {
            idata: dict[str, any] = i;
            iname = text_of(idata.get("name"));
            if iname != "" {
                items.add(iname);
            }
        }
    }
    seen: set[str] = set();
    for (n, i) in enumerate(list_of(raw)) {
        if not isinstance(i, dict) {
            found.append(f"item {n + 1} is not an object");
            continue;
        }
        idata: dict[str, any] = i;
        iname = text_of(idata.get("name"));
        if iname == "" {
            found.append(f"item {n + 1} has no name");
            continue;
        }
        if iname in seen {
            found.append(f"item '{iname}' is listed twice");
            continue;
        }
        seen.add(iname);
        found.extend(item_problems(idata, f"'{iname}'", people, items));
    }
    return found;
}

impl loop_problems(data: dict[str, any]) -> list[str] {
    usable = dict(data);
    try {
        parse_date(text_of(data.get("start")));
    } except PlanError {
        usable["start"] = "2000-01-03";
    }
    build_plan(usable);
    return [f"loop: {loop_text(loop)}" for loop in find_loops()];
}

impl plan_problems(data: dict[str, any]) -> list[str] {
    people: set[str] = set();
    found = field_problems(data);
    found.extend(people_problems(data, people));
    found.extend(team_problems(data, people));
    found.extend(items_problems(data, people));
    found.extend(loop_problems(data));
    return found;
}
