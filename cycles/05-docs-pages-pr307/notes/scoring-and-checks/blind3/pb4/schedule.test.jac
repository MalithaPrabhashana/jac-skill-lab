glob HOUSE: dict[str, any] = {
    "project": "house",
    "start": "2027-01-02",
    "holidays": ["2027-01-06"],
    "people": ["dee"],
    "items": [
        {"name": "found", "kind": "task", "estimate": 3, "waits": []},
        {
            "name": "frame",
            "kind": "task",
            "estimate": 5,
            "waits": [{"on": "found", "gap": 2, "reason": "concrete cures"}],
        },
        {"name": "roof", "kind": "task", "estimate": 2, "waits": [{"on": "frame"}]},
        {"name": "wire", "kind": "task", "estimate": 2, "waits": [{"on": "frame"}]},
        {
            "name": "paint",
            "kind": "task",
            "estimate": 2,
            "waits": [{"on": "frame"}, {"on": "found"}],
        },
        {
            "name": "inspect",
            "kind": "approval",
            "approver": "dee",
            "waits": [{"on": "roof"}, {"on": "wire"}],
        },
        {"name": "shell", "kind": "milestone", "waits": [{"on": "inspect"}, {"on": "paint"}]},
    ],
};

glob LOOPED: dict[str, any] = {
    "project": "looped",
    "start": "2027-01-04",
    "items": [
        {"name": "a", "kind": "task", "estimate": 1, "waits": [{"on": "b"}]},
        {"name": "b", "kind": "milestone", "waits": [{"on": "a"}]},
    ],
};

test "the calendar skips weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 2), holidays={"2027-01-06"});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7);
    assert cal.day(4) == date(2027, 1, 11);
    assert show_day(cal.day(0)) == "Mon 2027-01-04";
}

test "the schedule gives every open item its earliest start and finish" {
    sched = schedule(Plan.from_data(HOUSE), {});
    dates: dict[str, tuple[str, str]] = {};
    for s in sched.slots {
        dates[s.item.name] = (
            sched.cal.day(s.first_day()).isoformat(),
            sched.cal.day(s.last_day()).isoformat(),
        );
    }
    assert dates["found"] == ("2027-01-04", "2027-01-07"), "the holiday is skipped";
    assert dates["frame"] == ("2027-01-12", "2027-01-18"), "the two-day gap is kept";
    assert dates["paint"] == ("2027-01-19", "2027-01-20");
    assert dates["inspect"] == ("2027-01-21", "2027-01-21"), "an approval takes one day";
    assert dates["shell"] == ("2027-01-21", "2027-01-21"), "a milestone takes no time";
    assert sched.finish() == date(2027, 1, 21);
    assert sched.span == 13;
}

test "the longest chain is the items with no room to slip" {
    sched = schedule(Plan.from_data(HOUSE), {});
    tight = sorted([s.item.name for s in sched.slots if s.slack == 0]);
    assert tight == ["found", "frame", "inspect", "roof", "shell", "wire"], f"got {tight}";
    paint = sched.slot("paint");
    assert paint is not None and paint.slack == 1;
}

test "done items leave the schedule" {
    plan = Plan.from_data(HOUSE);
    plan.mark_done(plan.need_item("found"));
    sched = schedule(plan, {});
    assert sched.slot("found") is None;
    frame = sched.slot("frame");
    assert frame is not None and frame.early_start == 0;
    assert sched.finish() == date(2027, 1, 14);
}

test "an item taking longer moves the finish only past its slack" {
    plan = Plan.from_data(HOUSE);
    base = schedule(plan, {});
    assert schedule(plan, {"paint": 1}).span == base.span;
    assert schedule(plan, {"paint": 3}).span == base.span + 2;
    longer = schedule(plan, {"frame": 2});
    assert longer.span == base.span + 2;
    assert longer.finish() == date(2027, 1, 25);
}

test "a plan with a loop has no schedule, and the error names the loop" {
    try {
        schedule(Plan.from_data(LOOPED), {});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
