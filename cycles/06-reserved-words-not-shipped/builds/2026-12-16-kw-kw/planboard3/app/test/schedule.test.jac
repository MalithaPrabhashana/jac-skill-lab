glob DIAMOND: dict[str, any] = {
    "project": "Apollo",
    "start": "2027-01-04",
    "holidays": ["2027-01-18"],
    "people": ["ann", "bob", "cy"],
    "teams": [],
    "items": [
        {"name": "spec", "kind": "task", "estimate": 2, "waits_for": []},
        {"name": "design", "kind": "task", "estimate": 3, "waits_for": [{"item": "spec"}]},
        {"name": "frontend", "kind": "task", "estimate": 4, "waits_for": [{"item": "design"}]},
        {
            "name": "backend",
            "kind": "task",
            "estimate": 6,
            "waits_for": [{"item": "design", "gap": 1, "reason": "settle"}, {"item": "spec"}],
        },
        {
            "name": "integrate",
            "kind": "task",
            "estimate": 2,
            "waits_for": [{"item": "frontend"}, {"item": "backend"}],
        },
        {
            "name": "signoff",
            "kind": "approval",
            "approver": "cy",
            "waits_for": [{"item": "integrate"}],
        },
        {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff"}]},
    ],
};

test "the calendar skips weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={date(2027, 1, 5)});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 6);
    assert cal.day(4) == date(2027, 1, 11);
    assert cal.day(0).weekday() == 0;
    assert all([cal.is_working(cal.day(i)) for i in range(40)]);
}

test "the schedule gives each open item its earliest dates" {
    build(DIAMOND);
    sched = build_schedule({});
    got: dict[str, tuple[str, str]] = {};
    for s in sched.slots {
        got[s.item.name] = (sched.start_date(s).isoformat(), sched.end_date(s).isoformat());
    }
    assert got["spec"] == ("2027-01-04", "2027-01-05");
    assert got["design"] == ("2027-01-06", "2027-01-08");
    assert got["frontend"] == ("2027-01-11", "2027-01-14");
    assert got["backend"] == ("2027-01-12", "2027-01-20"), f"backend {got['backend']}";
    assert got["integrate"] == ("2027-01-21", "2027-01-22");
    assert got["signoff"] == ("2027-01-25", "2027-01-25");
    assert got["launch"] == ("2027-01-25", "2027-01-25");
    assert sched.finish == 15;
    assert sched.finish_date() == date(2027, 1, 25);
}

test "the longest chain is the items with no slack" {
    build(DIAMOND);
    sched = build_schedule({});
    critical = [s.item.name for s in sched.slots if s.critical()];
    assert critical == ["spec", "design", "backend", "integrate", "signoff", "launch"];
    front = sched.slot_of(find_item("frontend"));
    assert front is not None and front.slack() == 3;
}

test "a slip within the slack does not move the finish" {
    build(DIAMOND);
    base = build_schedule({});
    assert build_schedule({"frontend": 3}).finish == base.finish;
    assert build_schedule({"frontend": 4}).finish == base.finish + 1;
}

test "a slip on the longest chain moves the finish by the slip" {
    build(DIAMOND);
    base = build_schedule({});
    later = build_schedule({"backend": 2});
    assert later.finish - base.finish == 2;
    assert later.finish_date() == date(2027, 1, 27);
    slot = later.slot_of(find_item("backend"));
    assert slot is not None and slot.length == 8;
}

test "done items are left out and free what waits for them" {
    build(DIAMOND);
    find_item("spec").done = True;
    sched = build_schedule({});
    assert sched.slot_of(find_item("spec")) is None;
    design = sched.slot_of(find_item("design"));
    assert design is not None and sched.start_date(design) == date(2027, 1, 4);
    assert sched.finish == 13;
}

test "an approval takes one day and a milestone none" {
    build({
        "project": "Small",
        "start": "2027-01-08",
        "people": ["cy"],
        "items": [
            {"name": "ok", "kind": "approval", "approver": "cy"},
            {"name": "gone", "kind": "milestone", "waits_for": [{"item": "ok", "gap": 2}]},
        ],
    });
    sched = build_schedule({});
    ok = sched.slot_of(find_item("ok"));
    gone = sched.slot_of(find_item("gone"));
    assert ok is not None and ok.length == 1 and sched.end_date(ok) == date(2027, 1, 8);
    assert gone is not None and gone.length == 0;
    assert sched.end_date(gone) == date(2027, 1, 12);
    assert sched.finish == 3;
}

test "a plan with a loop has no schedule, and the loop is named" {
    build(DIAMOND);
    find_item("spec") +>:Waits:+> find_item("integrate");
    try {
        build_schedule({});
        assert False, "a schedule was made for a plan with a loop";
    } except PlanError as e {
        assert "spec -> integrate -> backend -> spec" in str(e), str(e);
    }
}
