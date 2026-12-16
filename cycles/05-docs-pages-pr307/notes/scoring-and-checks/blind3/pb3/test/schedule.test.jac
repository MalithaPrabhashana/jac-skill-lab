def rec(
    called: str, kind: str, days: int, on: list[str], gaps: dict[str, int] = {}
) -> dict[str, any] {
    waits: list[any] = [];
    for o in on {
        w: dict[str, any] = {"on": o, "gap": gaps.get(o, 0), "reason": ""};
        waits.append(w);
    }
    r: dict[str, any] = {"name": called, "kind": kind, "waits": waits};
    if kind == "task" {
        r["estimate"] = days;
    }
    return r;
}

def house -> list[dict[str, any]] {
    items = [
        rec("spec", "task", 2, []),
        rec("permit", "approval", 0, []),
        rec("found", "task", 5, ["spec", "permit"]),
        rec("walls", "task", 4, ["found"], {"found": 2}),
        rec("wiring", "task", 2, ["found"]),
        rec("roof", "task", 3, ["walls"]),
        rec("shell", "milestone", 0, ["roof", "wiring"]),
        rec("paint", "task", 2, ["shell", "walls"]),
    ];
    items[0]["done"] = True;
    return items;
}

def plan_with(items: list[dict[str, any]], start: str, holidays: list[str]) {
    doc: dict[str, any] = {
        "project": "t",
        "start": start,
        "holidays": holidays,
        "people": [],
        "items": items,
    };
    build_plan(doc);
}

def dates(sched: Schedule, called: str) -> tuple[str, str, int] {
    s = slot_of(sched, called);
    assert s is not None, f"{called} is not scheduled";
    return (start_date(sched, s).isoformat(), finish_date(sched, s).isoformat(), s.slack);
}

test "the calendar skips weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 1), holidays={"2027-01-05"});
    assert [cal.day(i).isoformat() for i in range(4)] == [
        "2027-01-01",
        "2027-01-04",
        "2027-01-06",
        "2027-01-07",
    ];
    sat = Calendar(first=date(2027, 1, 2), holidays=set());
    assert sat.day(0).isoformat() == "2027-01-04";
}

test "earliest dates follow estimates, gaps, done items and the calendar" {
    plan_with(house(), "2027-01-04", ["2027-01-18"]);
    sched = plan_schedule({});
    assert slot_of(sched, "spec") is None;
    assert dates(sched, "permit") == ("2027-01-04", "2027-01-04", 0);
    assert dates(sched, "found") == ("2027-01-05", "2027-01-11", 0);
    assert dates(sched, "wiring") == ("2027-01-12", "2027-01-13", 7);
    assert dates(sched, "walls") == ("2027-01-14", "2027-01-20", 0);
    assert dates(sched, "roof") == ("2027-01-21", "2027-01-25", 0);
    assert dates(sched, "shell") == ("2027-01-25", "2027-01-25", 0);
    assert dates(sched, "paint") == ("2027-01-26", "2027-01-27", 0);
    assert sched.finish == 17;
    assert end_date(sched).isoformat() == "2027-01-27";
}

test "the longest chain is the items with no slack" {
    plan_with(house(), "2027-01-04", []);
    sched = plan_schedule({});
    assert [s.item.name for s in sched.slots if s.slack == 0] == [
        "permit",
        "found",
        "walls",
        "roof",
        "shell",
        "paint",
    ];
}

test "a slip within an item's slack does not move the finish" {
    plan_with(house(), "2027-01-04", ["2027-01-18"]);
    base = plan_schedule({});
    assert plan_schedule({"wiring": 7}).finish == base.finish;
    assert plan_schedule({"wiring": 9}).finish - base.finish == 2;
}

test "a slip on the longest chain moves the finish by as much" {
    plan_with(house(), "2027-01-04", ["2027-01-18"]);
    base = plan_schedule({});
    after = plan_schedule({"found": 2});
    assert after.finish - base.finish == 2;
    assert end_date(after).isoformat() == "2027-01-29";
    assert dates(after, "walls") == ("2027-01-19", "2027-01-22", 0);
}

test "a gap after a done item counts from the start" {
    items = [rec("cast", "task", 1, []), rec("sand", "task", 1, ["cast"], {"cast": 3})];
    items[0]["done"] = True;
    plan_with(items, "2027-01-04", []);
    assert dates(plan_schedule({}), "sand") == ("2027-01-07", "2027-01-07", 0);
}

test "a plan whose open items loop has no schedule, and says which loop" {
    plan_with(
        [rec("a", "task", 1, ["b"]), rec("b", "task", 1, ["a"]), rec("c", "task", 1, [])],
        "2027-01-04",
        [],
    );
    try {
        plan_schedule({});
        assert False, "a looping plan was scheduled";
    } except PlanError as e {
        assert "a waits for b waits for a" in str(e);
    }
}

test "every item done leaves nothing to schedule" {
    items = [rec("a", "task", 1, []), rec("m", "milestone", 0, ["a"])];
    items[0]["done"] = True;
    plan_with(items, "2027-01-04", []);
    assert plan_schedule({}).slots == [];
}
