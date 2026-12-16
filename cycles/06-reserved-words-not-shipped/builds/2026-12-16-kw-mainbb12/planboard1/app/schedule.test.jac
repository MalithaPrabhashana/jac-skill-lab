def task(called: str, days: int, waits: list[tuple[str, int]]) -> dict[str, any] {
    return {
        "name": called,
        "kind": "task",
        "estimate": days,
        "waits_for": [{"item": w, "gap": g} for (w, g) in waits],
    };
}

def plan_with(start: str, holidays: list[str], items: list[any]) -> Plan {
    data: dict[str, any] = {"project": "p", "start": start, "holidays": holidays, "items": items};
    loaded = plan_from(data);
    assert loaded.problems == [], str(loaded.problems);
    return loaded.plan;
}

def rows(sched: Schedule) -> dict[str, tuple[str, str, int]] {
    out: dict[str, tuple[str, str, int]] = {};
    for sl in sched.slots {
        out[sl.item.name] = (
            sched.start_of(sl).isoformat(),
            sched.finish_of(sl).isoformat(),
            sl.slack,
        );
    }
    return out;
}

test "the calendar skips weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 1), holidays={"2027-01-05"});
    assert cal.day(0) == date(2027, 1, 1);
    assert cal.day(1) == date(2027, 1, 4);
    assert cal.day(2) == date(2027, 1, 6);
    assert cal.day(6) == date(2027, 1, 12);
}

test "a start date on a weekend moves to the next working day" {
    cal = Calendar(first=date(2027, 1, 2));
    assert cal.day(0) == date(2027, 1, 4);
}

test "a chain of tasks with a gap and a holiday" {
    plan = plan_with(
        "2027-01-04",
        ["2027-01-07"],
        [task("dig", 3, []), task("pour", 2, [("dig", 0)]), task("frame", 4, [("pour", 2)])],
    );
    sched = plan_schedule(plan, {});
    got = rows(sched);
    assert got["dig"] == ("2027-01-04", "2027-01-06", 0);
    assert got["pour"] == ("2027-01-08", "2027-01-11", 0);
    assert got["frame"] == ("2027-01-14", "2027-01-19", 0);
    assert sched.finish_day() == date(2027, 1, 19);
}

test "the longest chain has no slack and a side branch has some" {
    plan = plan_with(
        "2027-01-04",
        [],
        [
            task("a", 2, []),
            task("long", 5, [("a", 0)]),
            task("short", 2, [("a", 0)]),
            task("end", 1, [("long", 0), ("short", 0)]),
        ],
    );
    sched = plan_schedule(plan, {});
    critical = sorted([sl.item.name for sl in sched.slots if sl.critical()]);
    assert critical == ["a", "end", "long"];
    assert rows(sched)["short"][2] == 3;
    assert sched.finish_day() == date(2027, 1, 13);
}

test "approvals take a day and milestones none" {
    data: dict[str, any] = {
        "project": "p",
        "start": "2027-01-04",
        "people": ["cy"],
        "items": [
            {"name": "ok", "kind": "approval", "approver": "cy"},
            {"name": "m", "kind": "milestone", "waits_for": [{"item": "ok", "gap": 1}]},
            task("after", 1, [("m", 0)]),
        ],
    };
    sched = plan_schedule(plan_from(data).plan, {});
    got = rows(sched);
    assert got["ok"] == ("2027-01-04", "2027-01-04", 0);
    assert got["m"] == ("2027-01-05", "2027-01-05", 0);
    assert got["after"] == ("2027-01-06", "2027-01-06", 0);
}

test "done items are left out and hold nothing up" {
    plan = plan_with("2027-01-04", [], [task("a", 5, []), task("b", 2, [("a", 0)])]);
    [i for i in items_of(plan) if i.name == "a"][0].done = True;
    sched = plan_schedule(plan, {});
    assert [sl.item.name for sl in sched.slots] == ["b"];
    assert rows(sched)["b"] == ("2027-01-04", "2027-01-05", 0);
}

test "a slip on the longest chain moves the finish, one with slack may not" {
    plan = plan_with(
        "2027-01-04",
        [],
        [
            task("a", 2, []),
            task("long", 5, [("a", 0)]),
            task("short", 2, [("a", 0)]),
            task("end", 1, [("long", 0), ("short", 0)]),
        ],
    );
    base = plan_schedule(plan, {});
    assert plan_schedule(plan, {"long": 2}).finish - base.finish == 2;
    assert plan_schedule(plan, {"short": 3}).finish - base.finish == 0;
    assert plan_schedule(plan, {"short": 5}).finish - base.finish == 2;
}

test "a plan with a loop has no schedule and says where the loop is" {
    plan = plan_with("2027-01-04", [], [task("a", 1, [("b", 0)]), task("b", 1, [("a", 0)])]);
    try {
        plan_schedule(plan, {});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e);
    }
}
