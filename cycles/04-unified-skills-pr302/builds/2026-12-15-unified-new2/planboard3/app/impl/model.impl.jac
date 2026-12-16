impl kind_of(item: Item) -> str {
    if isinstance(item, Task) {
        return "task";
    }
    if isinstance(item, Approval) {
        return "approval";
    }
    return "milestone";
}

impl duration_of(item: Item) -> int {
    if isinstance(item, Task) {
        return item.estimate;
    }
    if isinstance(item, Approval) {
        return 1;
    }
    return 0;
}

impl is_done(item: Item) -> bool {
    return settled(item, {}, set());
}

impl settled(item: Item, memo: dict[str, bool], visiting: set[str]) -> bool {
    if not isinstance(item, Milestone) {
        return item.done;
    }
    key = jid(item);
    if key in memo {
        return memo[key];
    }
    if key in visiting {
        return False;
    }
    visiting.add(key);
    result = True;
    for before in [item ->:WaitsFor:->] {
        if not settled(before, memo, visiting) {
            result = False;
            break;
        }
    }
    visiting.discard(key);
    memo[key] = result;
    return result;
}

impl is_open(item: Item) -> bool {
    return not is_done(item);
}

impl lead_of(item: Item) -> Person | None {
    found = [item <-:Leads:<-];
    if found {
        return found[0];
    }
    return None;
}

impl helpers_of(item: Item) -> list[Person] {
    return [item <-:Helps:<-];
}

impl approver_of(item: Item) -> Person | None {
    found = [item <-:Approves:<-];
    if found {
        return found[0];
    }
    return None;
}

impl project -> Project {
    found = [root --> [?:Project]];
    if not found {
        raise PlanError("the plan has no project");
    }
    return found[0];
}

impl items -> list[Item] {
    return [root --> [?:Item]];
}

impl people -> list[Person] {
    return [root --> [?:Person]];
}

impl teams -> list[Team] {
    return [root --> [?:Team]];
}

impl find_item(called: str) -> Item {
    found = [root --> [?:Item, name == called]];
    if not found {
        raise PlanError(f"no item named '{called}'");
    }
    return found[0];
}

impl find_person(called: str) -> Person {
    found = [root --> [?:Person, name == called]];
    if not found {
        raise PlanError(f"no person named '{called}'");
    }
    return found[0];
}

impl find_team(called: str) -> Team {
    found = [root --> [?:Team, name == called]];
    if not found {
        raise PlanError(f"no team named '{called}'");
    }
    return found[0];
}

impl waits_for(item: Item) -> list[WaitsFor] {
    return [edge item ->:WaitsFor:->];
}

impl waited_by(item: Item) -> list[WaitsFor] {
    return [edge item <-:WaitsFor:<-];
}

impl wait_source(link: WaitsFor) -> Item {
    for end in [link <--] {
        if isinstance(end, Item) {
            return end;
        }
    }
    raise PlanError("a wait that starts at no item");
}

impl wait_target(link: WaitsFor) -> Item {
    for end in [link -->] {
        if isinstance(end, Item) {
            return end;
        }
    }
    raise PlanError("a wait that leads to no item");
}

impl clear_plan {
    for held in [root -->] {
        root del --> held;
    }
}

impl new_project(name: str, start: str) -> Project {
    clear_plan();
    return root ++> Project(name=name, start=start);
}

impl count_of(value: any) -> int | None {
    if isinstance(value, bool) or not isinstance(value, int) {
        return None;
    }
    n: int = value;
    return n;
}

impl load_items(raw: list[any], problems: list[str]) {
    for (i, record) in enumerate(raw) {
        if not isinstance(record, dict) {
            problems.append(f"item {i + 1} is not a JSON object");
            continue;
        }
        name_raw = record.get("name");
        if not isinstance(name_raw, str) or not name_raw {
            problems.append(f"item {i + 1} has no name");
            continue;
        }
        name: str = name_raw;
        if [root --> [?:Item, name == name_raw]] {
            problems.append(f"item '{name}' appears more than once");
            continue;
        }
        kind_raw = record.get("kind");
        done_raw = record.get("done", False);
        done = False;
        if isinstance(done_raw, bool) {
            done = done_raw;
        } else {
            problems.append(f"item '{name}' has a done that is not true or false");
        }
        has_estimate = "estimate" in record;
        lead_raw = record.get("lead");
        helpers_raw = record.get("helpers", []);
        approver_raw = record.get("approver");
        helper_names: list[str] = [];
        if isinstance(helpers_raw, list) {
            for h in helpers_raw {
                if isinstance(h, str) {
                    helper_names.append(h);
                } else {
                    problems.append(f"item '{name}' has a helper that is not a name");
                }
            }
        } else {
            problems.append(f"item '{name}' has helpers that are not a list");
        }
        if kind_raw == "task" {
            estimate = count_of(record.get("estimate"));
            task = root ++> Task(name=name, done=done);
            if estimate is None or estimate < 1 {
                problems.append(f"task '{name}' has no estimate of at least 1 working day");
            } else {
                task.estimate = estimate;
            }
            if approver_raw is not None {
                problems.append(f"task '{name}' has an approver: only approvals have one");
            }
            if lead_raw is not None {
                if isinstance(lead_raw, str) {
                    found = [root --> [?:Person, name == lead_raw]];
                    if found {
                        found[0] +>:Leads:+> task;
                    } else {
                        problems.append(
                            f"task '{name}' has lead '{lead_raw}', who is not a person"
                        );
                    }
                } else {
                    problems.append(f"task '{name}' has a lead that is not a name");
                }
            }
            for h in helper_names {
                found = [root --> [?:Person, name == h]];
                if found {
                    found[0] +>:Helps:+> task;
                } else {
                    problems.append(f"task '{name}' has helper '{h}', who is not a person");
                }
            }
        } elif kind_raw == "approval" {
            approval = root ++> Approval(name=name, done=done);
            if has_estimate {
                problems.append(
                    f"approval '{name}' has an estimate: an approval always takes 1 working day"
                );
            }
            if lead_raw is not None or helper_names {
                problems.append(
                    f"approval '{name}' has a lead or helpers: an approval has only its approver"
                );
            }
            if approver_raw is None {
                problems.append(f"approval '{name}' has no approver");
            } elif isinstance(approver_raw, str) {
                found = [root --> [?:Person, name == approver_raw]];
                if found {
                    found[0] +>:Approves:+> approval;
                } else {
                    problems.append(
                        f"approval '{name}' has approver '{approver_raw}', who is not a person"
                    );
                }
            } else {
                problems.append(f"approval '{name}' has an approver that is not a name");
            }
        } elif kind_raw == "milestone" {
            root ++> Milestone(name=name);
            if has_estimate {
                problems.append(f"milestone '{name}' has an estimate: a milestone takes no time");
            }
            if lead_raw is not None or helper_names or approver_raw is not None {
                problems.append(
                    f"milestone '{name}' has people on it: a milestone has nobody assigned"
                );
            }
            if done {
                problems.append(
                    f"milestone '{name}' is marked done: a milestone is done when what it waits "
                    f"for is",
                );
            }
        } else {
            problems.append(
                f"item '{name}' has kind {json.dumps(kind_raw)}: it must be task, approval or "
                f"milestone",
            );
        }
    }
}

impl load_waits(raw: list[any], problems: list[str]) {
    for record in raw {
        if not isinstance(record, dict) {
            continue;
        }
        name_raw = record.get("name");
        if not isinstance(name_raw, str) {
            continue;
        }
        owners = [root --> [?:Item, name == name_raw]];
        if not owners {
            continue;
        }
        item = owners[0];
        waits_raw = record.get("waits", []);
        if not isinstance(waits_raw, list) {
            problems.append(f"item '{item.name}' has waits that are not a list");
            continue;
        }
        for w in waits_raw {
            if not isinstance(w, dict) {
                problems.append(f"item '{item.name}' has a wait that is not a JSON object");
                continue;
            }
            target_raw = w.get("for");
            if not isinstance(target_raw, str) {
                problems.append(f"item '{item.name}' has a wait that names no item");
                continue;
            }
            targets = [root --> [?:Item, name == target_raw]];
            if not targets {
                problems.append(
                    f"item '{item.name}' waits for '{target_raw}', which is not an item"
                );
                continue;
            }
            target = targets[0];
            if target in [item ->:WaitsFor:->] {
                problems.append(f"item '{item.name}' waits for '{target.name}' more than once");
                continue;
            }
            gap_value = 0;
            if "gap" in w {
                gap = count_of(w["gap"]);
                if gap is None or gap < 0 {
                    problems.append(
                        f"item '{item.name}' waits for '{target.name}' with a gap that is not a "
                        f"whole number of days",
                    );
                } else {
                    gap_value = gap;
                }
            }
            reason_raw = w.get("reason", "");
            reason = "";
            if isinstance(reason_raw, str) {
                reason = reason_raw;
            } else {
                problems.append(
                    f"item '{item.name}' waits for '{target.name}' with a reason that is not text"
                );
            }
            item +>:WaitsFor(gap=gap_value, reason=reason):+> target;
        }
    }
}

impl load_data(raw: any) -> Loaded {
    problems: list[str] = [];
    if not isinstance(raw, dict) {
        problems.append("the plan is not a JSON object");
        return Loaded(project=new_project("", ""), problems=problems);
    }
    name_raw = raw.get("project");
    name = "";
    if isinstance(name_raw, str) and name_raw {
        name = name_raw;
    } else {
        problems.append("the plan has no project name");
    }
    start_raw = raw.get("start");
    start = "";
    if isinstance(start_raw, str) and is_date(start_raw) {
        start = start_raw;
    } else {
        problems.append(f"the plan's start {json.dumps(start_raw)} is not a date (YYYY-MM-DD)");
    }
    proj = new_project(name, start);
    holidays_raw = raw.get("holidays", []);
    if isinstance(holidays_raw, list) {
        for h in holidays_raw {
            if isinstance(h, str) and is_date(h) {
                proj.holidays.append(h);
            } else {
                problems.append(f"holiday {json.dumps(h)} is not a date (YYYY-MM-DD)");
            }
        }
    } else {
        problems.append("the plan's holidays are not a list");
    }
    people_raw = raw.get("people", []);
    if isinstance(people_raw, list) {
        for p in people_raw {
            if not isinstance(p, str) or not p {
                problems.append(f"person {json.dumps(p)} is not a name");
            } elif [root --> [?:Person, name == p]] {
                problems.append(f"person '{p}' appears more than once");
            } else {
                root ++> Person(name=p);
            }
        }
    } else {
        problems.append("the plan's people are not a list");
    }
    teams_raw = raw.get("teams", []);
    if isinstance(teams_raw, list) {
        for t in teams_raw {
            if not isinstance(t, dict) {
                problems.append("a team is not a JSON object");
                continue;
            }
            tname = t.get("name");
            if not isinstance(tname, str) or not tname {
                problems.append("a team has no name");
                continue;
            }
            if [root --> [?:Team, name == tname]] {
                problems.append(f"team '{tname}' appears more than once");
                continue;
            }
            team = root ++> Team(name=tname);
            members = t.get("members", []);
            if not isinstance(members, list) {
                problems.append(f"team '{tname}' has members that are not a list");
                continue;
            }
            for m in members {
                found = [root --> [?:Person, name == m]] if isinstance(m, str) else [];
                if found {
                    if team not in [found[0] ->:MemberOf:->] {
                        found[0] +>:MemberOf:+> team;
                    }
                } else {
                    problems.append(
                        f"team '{tname}' has member {json.dumps(m)}, who is not a person"
                    );
                }
            }
        }
    } else {
        problems.append("the plan's teams are not a list");
    }
    items_raw = raw.get("items", []);
    if isinstance(items_raw, list) {
        load_items(items_raw, problems);
        load_waits(items_raw, problems);
    } else {
        problems.append("the plan's items are not a list");
    }
    return Loaded(project=proj, problems=problems);
}

impl load_file(path: str) -> Loaded {
    if not os.path.exists(path) {
        raise PlanError(f"no plan at {path}: start one with `planboard init`");
    }
    with open(path, encoding="utf-8") as f {
        text = f.read();
    }
    raw: any = None;
    try {
        raw = json.loads(text);
    } except ValueError as e {
        raise PlanError(f"{path} is not valid JSON: {e}");
    }
    return load_data(raw);
}

impl to_data -> dict[str, any] {
    proj = project();
    out_items: list[any] = [];
    for item in items() {
        record: dict[str, any] = {"name": item.name, "kind": kind_of(item)};
        if isinstance(item, Task) {
            record["estimate"] = item.estimate;
            lead = lead_of(item);
            if lead is not None {
                record["lead"] = lead.name;
            }
            helpers = [h.name for h in helpers_of(item)];
            if helpers {
                record["helpers"] = helpers;
            }
        }
        if isinstance(item, Approval) {
            approver = approver_of(item);
            if approver is not None {
                record["approver"] = approver.name;
            }
        }
        if not isinstance(item, Milestone) {
            record["done"] = item.done;
        }
        waits: list[any] = [];
        for link in waits_for(item) {
            w: dict[str, any] = {"for": wait_target(link).name};
            if link.gap {
                w["gap"] = link.gap;
            }
            if link.reason {
                w["reason"] = link.reason;
            }
            waits.append(w);
        }
        if waits {
            record["waits"] = waits;
        }
        out_items.append(record);
    }
    out_teams: list[any] = [];
    for team in teams() {
        out_teams.append({"name": team.name, "members": [p.name for p in [team <-:MemberOf:<-]]});
    }
    return {
        "project": proj.name,
        "start": proj.start,
        "holidays": list(proj.holidays),
        "people": [p.name for p in people()],
        "teams": out_teams,
        "items": out_items,
    };
}

impl save_file(path: str) {
    text = json.dumps(to_data(), indent=2) + "\n";
    temp = path + ".tmp";
    with open(temp, "w", encoding="utf-8") as f {
        f.write(text);
    }
    os.replace(temp, path);
}
