glob ROCKET: dict[str, any] = {
    "project": "Apollo",
    "start": "2027-01-02",
    "holidays": [],
    "people": ["cy"],
    "items": [
        {"name": "design", "kind": "task", "estimate": 3},
        {"name": "build", "kind": "task", "estimate": 5},
        {"name": "signoff", "kind": "approval", "approver": "cy"},
        {"name": "launch", "kind": "milestone"},
        {"name": "docs", "kind": "task", "estimate": 2},
    ],
    "waits": [
        {"item": "build", "on": "design", "gap": 2, "reason": "needs 2 days to cure"},
        {"item": "signoff", "on": "build"},
        {"item": "launch", "on": "signoff"},
        {"item": "launch", "on": "docs"},
    ],
};

test "working days skip weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 2), off={"2027-01-05"});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 6);
    assert cal.day(4) == date(2027, 1, 11);
    assert cal.day(0).weekday() == 0;
}

test "earliest dates follow estimates, gaps and the calendar" {
    assert build(ROCKET) == [];
    tl = timeline({});
    cal = tl.calendar;
    want = {
        "design": (date(2027, 1, 4), date(2027, 1, 6)),
        "docs": (date(2027, 1, 4), date(2027, 1, 5)),
        "build": (date(2027, 1, 11), date(2027, 1, 15)),
        "signoff": (date(2027, 1, 18), date(2027, 1, 18)),
        "launch": (date(2027, 1, 18), date(2027, 1, 18)),
    };
    for s in tl.slots {
        assert (s.start_date(cal), s.finish_date(cal)) == want[s.item.name], s.item.name;
    }
    assert tl.end == 11;
    assert tl.finish_date() == date(2027, 1, 18);
}

test "a holiday pushes the finish to the next working day" {
    data = dict(ROCKET);
    data["holidays"] = [{"date": "2027-01-18", "name": "MLK day"}];
    assert build(data) == [];
    assert timeline({}).finish_date() == date(2027, 1, 19);
}

test "the longest chain is the items with no slack" {
    build(ROCKET);
    tl = timeline({});
    on_chain = [s.item.name for s in tl.slots if s.critical()];
    assert on_chain == ["design", "build", "signoff", "launch"], f"{on_chain}";
    docs = tl.slot_of("docs");
    assert docs is not None and docs.slack() == 9;
}

test "slipping an item on the longest chain moves the finish" {
    build(ROCKET);
    before = timeline({});
    after = timeline({"build": 3});
    assert after.end - before.end == 3;
    assert after.finish_date() == date(2027, 1, 21);
}

test "slipping an item with room does not move the finish until the room is used" {
    build(ROCKET);
    before = timeline({});
    assert timeline({"docs": 9}).end == before.end;
    assert timeline({"docs": 12}).end - before.end == 3;
    tl = timeline({"docs": 12});
    assert [s.item.name for s in tl.slots if s.critical()] == ["docs", "launch"];
}

test "done items drop out and constrain nothing" {
    build(ROCKET);
    item("design").done = True;
    tl = timeline({});
    assert tl.slot_of("design") is None;
    build_slot = tl.slot_of("build");
    assert build_slot is not None and build_slot.early_start == 0;
    assert tl.end == 6;
}

test "a schedule of a plan with a loop is refused, and names the loop" {
    data = dict(ROCKET);
    data["waits"] = ROCKET["waits"] + [{"item": "design", "on": "launch"}];
    build(data);
    try {
        timeline({});
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "design -> launch -> signoff -> build -> design" in str(e), str(e);
    }
}

test "what-if takes ITEM+N" {
    assert parse_what_if("build+3") == ("build", 3);
    assert parse_what_if("a.b-c+12") == ("a.b-c", 12);
    for bad in ["build", "build+", "+3", "build+x", "build+-2"] {
        try {
            parse_what_if(bad);
            assert False, bad;
        } except UsageError {
            assert True;
        }
    }
}
