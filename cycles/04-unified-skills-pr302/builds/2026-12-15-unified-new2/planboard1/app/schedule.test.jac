def plan_from(
    start: str, holidays: list[str], items: list[dict[str, any]], waits: list[dict[str, any]]
) -> Plan {
    doc: dict[str, any] = {
        "project": "t",
        "start": start,
        "holidays": holidays,
        "people": [{"name": "cy"}],
        "items": items,
        "waits": waits,
    };
    loaded = build_plan(doc);
    assert loaded.problems == [], str(loaded.problems);
    return loaded.plan;
}

def task(called: str, days: int, done: bool = False) -> dict[str, any] {
    return {"name": called, "kind": "task", "estimate": days, "done": done};
}

def waits(item: str, on: str, gap: int = 0) -> dict[str, any] {
    return {"item": item, "on": on, "gap": gap};
}

def web_plan -> Plan {
    return plan_from(
        "2027-01-04",
        ["2027-01-06"],
        [
            task("spec", 2),
            task("design", 3),
            task("docs", 1),
            task("build", 5),
            {"name": "signoff", "kind": "approval", "approver": "cy"},
            {"name": "launch", "kind": "milestone"},
        ],
        [
            waits("design", "spec", 2),
            waits("docs", "spec"),
            waits("build", "design"),
            waits("signoff", "build"),
            waits("signoff", "docs"),
            waits("launch", "signoff"),
        ],
    );
}

def dates(plan: Plan, sched: Schedule) -> dict[str, tuple[str, str, int]] {
    cal = calendar_from(date(2027, 1, 4), plan.holidays);
    out: dict[str, tuple[str, str, int]] = {};
    for s in sched.slots {
        out[s.item.name] = (start_day(cal, s).isoformat(), finish_day(cal, s).isoformat(), s.slack);
    }
    return out;
}

test "working days skip weekends and holidays" {
    cal = calendar_from(date(2027, 1, 2), ["2027-01-06"]);
    got = [cal.day(n).isoformat() for n in range(6)];
    assert got == [
        "2027-01-04",
        "2027-01-05",
        "2027-01-07",
        "2027-01-08",
        "2027-01-11",
        "2027-01-12",
    ], str(got);
}

test "earliest dates follow estimates, gaps, holidays and weekends" {
    plan = web_plan();
    sched = schedule_of(plan);
    got = dates(plan, sched);
    assert got["spec"] == ("2027-01-04", "2027-01-05", 0);
    assert got["docs"] == ("2027-01-07", "2027-01-07", 9);
    assert got["design"] == ("2027-01-11", "2027-01-13", 0), str(got["design"]);
    assert got["build"] == ("2027-01-14", "2027-01-20", 0);
    assert got["signoff"] == ("2027-01-21", "2027-01-21", 0);
    assert got["launch"] == ("2027-01-21", "2027-01-21", 0);
    assert sched.end == 13;
    cal = calendar_from(date(2027, 1, 4), plan.holidays);
    assert end_day(cal, sched).isoformat() == "2027-01-21";
}

test "the longest chain is the items with no room to slip" {
    sched = schedule_of(web_plan());
    critical = [s.item.name for s in sched.slots if s.slack == 0];
    assert critical == ["spec", "design", "build", "signoff", "launch"], str(critical);
}

test "an approval takes one day and a milestone none" {
    plan = plan_from(
        "2027-01-04",
        [],
        [{"name": "ok", "kind": "approval", "approver": "cy"}, {"name": "m", "kind": "milestone"}],
        [waits("m", "ok")],
    );
    sched = schedule_of(plan);
    lengths = {s.item.name: s.length for s in sched.slots};
    assert lengths == {"ok": 1, "m": 0};
    assert sched.end == 1;
}

test "what if: slipping an item on the longest chain moves the finish" {
    plan = web_plan();
    base = schedule_of(plan);
    slower = schedule_of(plan, find_item(plan, "design"), 2);
    assert slower.end - base.end == 2;
    cal = calendar_from(date(2027, 1, 4), plan.holidays);
    assert end_day(cal, slower).isoformat() == "2027-01-25";
}

test "what if: an item with slack absorbs a slip up to its slack" {
    plan = web_plan();
    base = schedule_of(plan);
    docs = find_item(plan, "docs");
    assert schedule_of(plan, docs, 9).end == base.end;
    assert schedule_of(plan, docs, 12).end - base.end == 3;
}

test "done items are left out, and what waited on them starts at the start" {
    plan = plan_from(
        "2027-01-04", [], [task("a", 3, done=True), task("b", 2)], [waits("b", "a", 1)]
    );
    sched = schedule_of(plan);
    assert [s.item.name for s in sched.slots] == ["b"];
    assert sched.slots[0].start == 0 and sched.end == 2;
}

test "a start date on a weekend begins on the next working day" {
    plan = plan_from("2027-01-09", [], [task("a", 1)], []);
    sched = schedule_of(plan);
    cal = calendar_from(date(2027, 1, 9), []);
    assert start_day(cal, sched.slots[0]).isoformat() == "2027-01-11";
}

test "a plan with a loop has no schedule, and says which loop" {
    plan = plan_from(
        "2027-01-04",
        [],
        [task("a", 1), task("b", 1), task("c", 1)],
        [waits("a", "b"), waits("b", "a"), waits("c", "a")],
    );
    try {
        schedule_of(plan);
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
