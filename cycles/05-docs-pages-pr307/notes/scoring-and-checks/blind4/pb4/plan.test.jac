test "a plan survives a round trip through its file" {
    plan = new_plan("Trip", "2027-01-04");
    add_person(plan, "ann");
    add_person(plan, "bo");
    add_team(plan, "eng");
    join_team(plan, "ann", "eng");
    add_task(plan, "a", 2);
    add_approval(plan, "ok", "bo");
    add_milestone(plan, "m");
    assign(plan, "a", "ann", "lead");
    assign(plan, "a", "bo", "helper");
    add_wait(plan, "ok", "a", 2, "needs 2 days to cure");
    add_wait(plan, "m", "ok", 0, "");
    add_holiday(plan, "2027-01-06");
    mark_done(plan, "a");
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "trip.json");
    save_plan(plan, path);
    again = build_plan(read_raw(path));
    assert plan_to_raw(again) == plan_to_raw(plan);
    ok = find_item(again, "ok");
    edges = [edge ok ->:Waits:->];
    assert len(edges) == 1 and edges[0].gap == 2 and edges[0].reason == "needs 2 days to cure";
    assert is_done(find_item(again, "a"));
}

test "an approval takes 1 day, a milestone none, and only tasks have an estimate" {
    plan = new_plan("Kinds", "2027-01-04");
    add_person(plan, "ann");
    assert duration(add_task(plan, "t", 4)) == 4;
    assert duration(add_approval(plan, "a", "ann")) == 1;
    assert duration(add_milestone(plan, "m")) == 0;
    try {
        add_task(plan, "zero", 0);
        assert False, "a task with no estimate was added";
    } except PlanError {}
    try {
        add_approval(plan, "b", "nobody");
        assert False, "an approval without a real approver was added";
    } except PlanError {}
}

test "a milestone cannot be marked done; it is done when its waits are" {
    plan = new_plan("Mile", "2027-01-04");
    add_task(plan, "t", 1);
    add_milestone(plan, "m");
    add_wait(plan, "m", "t", 0, "");
    try {
        mark_done(plan, "m");
        assert False, "a milestone was marked done";
    } except PlanError {}
    assert not is_done(find_item(plan, "m"));
    mark_done(plan, "t");
    assert is_done(find_item(plan, "m"));
}

test "a task has one lead at most and any number of helpers" {
    plan = new_plan("Leads", "2027-01-04");
    for p in ["ann", "bo", "cy"] {
        add_person(plan, p);
    }
    add_task(plan, "t", 1);
    add_milestone(plan, "m");
    add_approval(plan, "ok", "ann");
    assign(plan, "t", "ann", "lead");
    assign(plan, "t", "bo", "helper");
    assign(plan, "t", "cy", "helper");
    t = find_item(plan, "t");
    assert [h.name for h in helpers_of(t)] == ["bo", "cy"];
    for (item, who, role) in [
        ("t", "bo", "lead"),
        ("t", "ann", "helper"),
        ("m", "bo", "helper"),
        ("ok", "bo", "helper"),
    ] {
        try {
            assign(plan, item, who, role);
            assert False, f"{who} was put on {item} as {role}";
        } except PlanError {}
    }
    unassign(plan, "t", "ann");
    assert lead_of(t) is None;
    assign(plan, "t", "ann", "lead");
    leader = lead_of(t);
    assert leader is not None and leader.name == "ann";
}

test "names are unique and must exist" {
    plan = new_plan("Names", "2027-01-04");
    add_person(plan, "ann");
    add_task(plan, "t", 1);
    for f in [
        lambda { add_person(plan, "ann"); },
        lambda { add_task(plan, "t", 2); },
        lambda { add_task(plan, "has space", 2); },
        lambda { join_team(plan, "ann", "nowhere"); },
        lambda { find_item(plan, "nothing"); },
        lambda { add_wait(plan, "t", "ghost", 0, ""); },
    ] {
        try {
            f();
            assert False, "accepted";
        } except PlanError {}
    }
}
