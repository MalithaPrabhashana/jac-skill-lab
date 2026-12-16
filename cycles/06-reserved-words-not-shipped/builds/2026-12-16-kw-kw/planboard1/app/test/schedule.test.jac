test "working days skip weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={"2027-01-06"});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7);
    assert cal.day(4) == date(2027, 1, 11);
    assert cal.day(9) == date(2027, 1, 18);
    assert not cal.is_working(date(2027, 1, 9));
    assert cal.is_working(date(2027, 1, 8));
}

test "a chain of tasks with a gap and a holiday" {
    plan = root ++> Plan(project="t", start="2027-01-04", holidays=["2027-01-06"]);
    plan.add_person("cy");
    plan.add_task("research", 2);
    plan.add_task("design", 3);
    plan.add_task("pour", 1);
    plan.add_task("build", 5);
    plan.add_task("docs", 2);
    plan.add_approval("signoff", "cy");
    plan.add_milestone("launch");
    add_wait(plan.item("design"), plan.item("research"), 0, "");
    add_wait(plan.item("pour"), plan.item("design"), 0, "");
    add_wait(plan.item("build"), plan.item("pour"), 2, "cure");
    add_wait(plan.item("build"), plan.item("design"), 0, "");
    add_wait(plan.item("docs"), plan.item("design"), 0, "");
    add_wait(plan.item("signoff"), plan.item("build"), 0, "");
    add_wait(plan.item("launch"), plan.item("signoff"), 0, "");
    add_wait(plan.item("launch"), plan.item("docs"), 0, "");
    s = make_schedule(plan);
    by_name: dict[str, Slot] = {};
    for slot in s.slots {
        by_name[slot.it.name] = slot;
    }
    assert s.finish == 14;
    assert s.project_finish() == date(2027, 1, 22);
    assert s.start_date(by_name["design"]) == date(2027, 1, 7);
    assert s.finish_date(by_name["design"]) == date(2027, 1, 11);
    assert s.start_date(by_name["build"]) == date(2027, 1, 15);
    assert s.finish_date(by_name["build"]) == date(2027, 1, 21);
    assert s.start_date(by_name["signoff"]) == date(2027, 1, 22);
    assert s.finish_date(by_name["launch"]) == date(2027, 1, 22);
    critical = [slot.it.name for slot in s.slots if slot.critical()];
    assert critical == [
        "research",
        "design",
        "pour",
        "build",
        "signoff",
        "launch",
    ], f"got {critical}";
    assert by_name["docs"].slack() == 7;
}

test "if an item takes longer, the finish moves by what it has no room for" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 2);
    plan.add_task("long", 5);
    plan.add_task("short", 2);
    plan.add_milestone("end");
    add_wait(plan.item("long"), plan.item("a"), 0, "");
    add_wait(plan.item("short"), plan.item("a"), 0, "");
    add_wait(plan.item("end"), plan.item("long"), 0, "");
    add_wait(plan.item("end"), plan.item("short"), 0, "");
    base = make_schedule(plan);
    assert base.finish == 7;
    assert make_schedule(plan, "short", 3).finish == 7;
    assert make_schedule(plan, "short", 5).finish == 9;
    assert make_schedule(plan, "long", 4).finish == 11;
    assert make_schedule(plan, "a", 1).finish == 8;
    assert make_schedule(plan).finish == 7;
}

test "done items are not scheduled, and do not hold up what waits for them" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 3);
    plan.add_task("b", 2);
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    plan.mark_done("a");
    s = make_schedule(plan);
    assert [slot.it.name for slot in s.slots] == ["b"];
    assert s.finish == 2 and s.project_finish() == date(2027, 1, 5);
    try {
        make_schedule(plan, "a", 2);
        assert False, "a done item was allowed to slip";
    } except PlanError {}
    plan.mark_done("b");
    assert make_schedule(plan).project_finish() is None;
}

test "a start on a weekend begins on the Monday after" {
    plan = root ++> Plan(project="t", start="2027-01-02");
    plan.add_task("a", 1);
    s = make_schedule(plan);
    assert s.start_date(s.slots[0]) == date(2027, 1, 4);
}

test "a plan with a loop has no schedule, and says so instead of hanging" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 1);
    plan.add_task("b", 1);
    plan.add_task("c", 1);
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    link_wait(plan.item("a"), plan.item("b"), 0, "");
    try {
        make_schedule(plan);
        assert False, "a looped plan was scheduled";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
