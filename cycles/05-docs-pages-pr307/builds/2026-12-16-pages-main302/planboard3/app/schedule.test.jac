def site -> Schedule {
    start_plan("Site", as_date("2027-01-04"));
    add_holiday(as_date("2027-01-08"));
    bo = add_person("bo");
    spec = add_task("spec", 2);
    design = add_task("design", 3);
    api = add_task("api", 4);
    ui = add_task("ui", 2);
    review = add_approval("review", bo);
    launch = add_milestone("launch");
    docs = add_task("docs", 1);
    link_wait(design, spec);
    link_wait(api, design);
    link_wait(ui, design, 1, "settle");
    link_wait(review, api);
    link_wait(review, ui);
    link_wait(launch, review);
    link_wait(launch, docs);
    link_wait(docs, spec);
    return schedule();
}

def row(plan: Schedule, name: str) -> tuple[str, str, int, bool] {
    for s in plan.slots {
        if s.item.name == name {
            return (
                plan.start_date(s).isoformat(),
                plan.finish_date(s).isoformat(),
                s.slack(),
                s.critical(),
            );
        }
    }
    raise AssertionError(f"{name} is not scheduled");
}

test "earliest dates follow estimates, gaps, weekends and holidays" {
    plan = site();
    assert row(plan, "spec") == ("2027-01-04", "2027-01-05", 0, True);
    assert row(plan, "design") == ("2027-01-06", "2027-01-11", 0, True);
    assert row(plan, "api") == ("2027-01-12", "2027-01-15", 0, True);
    assert row(plan, "ui") == ("2027-01-13", "2027-01-14", 1, False);
    assert row(plan, "docs") == ("2027-01-06", "2027-01-06", 7, False);
    assert row(plan, "review") == ("2027-01-18", "2027-01-18", 0, True);
    assert row(plan, "launch") == ("2027-01-18", "2027-01-18", 0, True);
    assert plan.finish == 10;
    assert plan.end_date().isoformat() == "2027-01-18";
}

test "the longest chain is the items with no room to slip" {
    plan = site();
    assert [s.item.name for s in plan.slots if s.critical()] == [
        "spec",
        "design",
        "api",
        "review",
        "launch",
    ];
}

test "a slip on the longest chain moves the finish by as much" {
    site();
    (before, after) = what_if("api", 3);
    assert after.finish - before.finish == 3;
    assert after.end_date().isoformat() == "2027-01-21";
    assert row(after, "ui")[2] == 4;
}

test "a slip within an item's slack does not move the finish" {
    site();
    (before, after) = what_if("docs", 7);
    assert after.finish == before.finish;
    (before, after) = what_if("ui", 2);
    assert after.finish - before.finish == 1;
    assert [s.item.name for s in after.slots if s.critical()] == [
        "spec",
        "design",
        "ui",
        "review",
        "launch",
    ];
}

test "what-if refuses milestones, done items and unknown names" {
    site();
    mark_done(item("spec"));
    for name in ["launch", "spec", "nope"] {
        try {
            what_if(name, 1);
            assert False, f"what-if on {name}";
        } except PlanError {}
    }
}

test "done items count as finished before the start" {
    site();
    mark_done(item("spec"));
    plan = schedule();
    assert "spec" not in [s.item.name for s in plan.slots];
    assert row(plan, "design") == ("2027-01-04", "2027-01-06", 0, True);
    assert plan.finish == 8;
}

test "a start on a weekend begins on the Monday" {
    start_plan("Weekend", as_date("2027-01-02"));
    add_task("only", 3);
    plan = schedule();
    assert row(plan, "only") == ("2027-01-04", "2027-01-06", 0, True);
}

test "a gap counts working days only" {
    start_plan("Gap", as_date("2027-01-07"));
    first = add_task("pour", 1);
    then = add_task("paint", 1);
    link_wait(then, first, 2, "needs 2 days to cure");
    plan = schedule();
    assert row(plan, "pour")[0] == "2027-01-07";
    assert row(plan, "paint")[0] == "2027-01-12";
}

test "a plan with a loop has no schedule, and the loop is named" {
    start_plan("Loop", as_date("2027-01-04"));
    a = add_task("a", 1);
    b = add_task("b", 1);
    link_wait(a, b);
    link_wait(b, a);
    try {
        schedule();
        assert False, "scheduled a loop";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}

test "an empty plan finishes on its first working day" {
    start_plan("Empty", as_date("2027-01-04"));
    plan = schedule();
    assert plan.slots == [];
    assert plan.end_date().isoformat() == "2027-01-04";
}
