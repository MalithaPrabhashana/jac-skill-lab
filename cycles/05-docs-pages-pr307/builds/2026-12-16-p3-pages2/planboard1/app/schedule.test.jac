test "working days skip weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 1), holidays={"2027-01-05"});
    assert cal.day(0) == date(2027, 1, 1);
    assert cal.day(1) == date(2027, 1, 4);
    assert cal.day(2) == date(2027, 1, 6);
    assert cal.day(4) == date(2027, 1, 8);
    assert cal.day(5) == date(2027, 1, 11);
}

test "a start on a weekend moves to the Monday" {
    plan = new_plan("Weekend", "2027-01-02");
    add_task(plan, "a", 1);
    sched = schedule_plan(plan, {});
    assert start_date(sched, sched.slots[0]) == date(2027, 1, 4);
}

test "schedule: estimates, gaps, approvals and milestones" {
    plan = new_plan("Rocket", "2027-01-04");
    add_person(plan, "bo");
    add_task(plan, "design", 3);
    add_task(plan, "build", 2);
    add_approval(plan, "signoff", "bo");
    add_milestone(plan, "launch");
    add_wait(plan, "build", "design", 2, "needs 2 days to cure");
    add_wait(plan, "launch", "build", 0, "");
    add_wait(plan, "launch", "signoff", 0, "");
    sched = schedule_plan(plan, {});
    dates = {
        s.item.name: (start_date(sched, s).isoformat(), finish_date(sched, s).isoformat())
        for s in sched.slots
    };
    assert dates["design"] == ("2027-01-04", "2027-01-06"), str(dates);
    assert dates["build"] == ("2027-01-11", "2027-01-12"), str(dates);
    assert dates["signoff"] == ("2027-01-04", "2027-01-04"), str(dates);
    assert dates["launch"] == ("2027-01-12", "2027-01-12"), str(dates);
    assert end_date(sched) == date(2027, 1, 12);
    assert sched.end == 7;
    on_chain = [s.item.name for s in sched.slots if critical(s)];
    assert on_chain == ["design", "build", "launch"], str(on_chain);
    slack = {s.item.name: s.slack for s in sched.slots};
    assert slack["signoff"] == 6;
}

test "a holiday pushes the finish" {
    plan = new_plan("Holiday", "2027-01-04");
    add_task(plan, "a", 5);
    add_holiday(plan, "2027-01-06");
    sched = schedule_plan(plan, {});
    assert end_date(sched) == date(2027, 1, 11);
}

test "done items hold nothing up and leave the schedule" {
    plan = new_plan("Done", "2027-01-04");
    add_task(plan, "a", 3);
    add_task(plan, "b", 2);
    add_wait(plan, "b", "a", 1, "");
    mark_done(plan, "a");
    sched = schedule_plan(plan, {});
    assert [s.item.name for s in sched.slots] == ["b"];
    assert start_date(sched, sched.slots[0]) == date(2027, 1, 4);
    mark_done(plan, "b");
    assert schedule_plan(plan, {}).slots == [];
}

test "what if: a slip on the longest chain moves the finish, one with room does not" {
    plan = new_plan("WhatIf", "2027-01-04");
    add_person(plan, "bo");
    add_task(plan, "design", 3);
    add_task(plan, "build", 2);
    add_approval(plan, "signoff", "bo");
    add_milestone(plan, "launch");
    add_wait(plan, "build", "design", 2, "");
    add_wait(plan, "launch", "build", 0, "");
    add_wait(plan, "launch", "signoff", 0, "");
    base = schedule_plan(plan, {});
    later = schedule_plan(plan, {"design": 4});
    assert later.end - base.end == 4;
    assert end_date(later) == date(2027, 1, 18);
    roomy = schedule_plan(plan, {"signoff": 6});
    assert roomy.end == base.end;
    tight = schedule_plan(plan, {"signoff": 7});
    assert tight.end - base.end == 1;
    assert [s.item.name for s in tight.slots if critical(s)] == ["signoff", "launch"];
}

test "a plan with a loop has no schedule, and says which loop" {
    raw: dict[str, any] = {
        "project": "Looped",
        "start": "2027-01-04",
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
            {"name": "c", "kind": "task", "estimate": 1},
        ],
    };
    try {
        schedule_plan(build_plan(raw), {});
        assert False, "a looped plan was scheduled";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
