import json;
import from datetime { date }

def web_plan -> Loaded {
    loaded = new_plan("Web", "2026-01-05", "web.json");
    add_person("cy");
    add_task("spec", 2);
    add_task("design", 3);
    add_task("api", 5);
    add_task("ui", 4);
    add_task("integ", 2);
    add_task("docs", 2);
    add_approval("review", "cy");
    add_milestone("launch");
    add_wait("design", "spec", 0, "");
    add_wait("api", "design", 0, "");
    add_wait("ui", "design", 1, "");
    add_wait("integ", "api", 0, "");
    add_wait("integ", "ui", 0, "");
    add_wait("review", "integ", 0, "");
    add_wait("docs", "spec", 0, "");
    add_wait("launch", "review", 0, "");
    add_wait("launch", "docs", 0, "");
    set_done("spec", True);
    return loaded;
}

def dates(cal: Calendar, s: Slot) -> tuple[str, str] {
    return (cal.at(s.start).isoformat(), cal.at(s.finish - 1).isoformat());
}

def slot_of(plan: Schedule, called: str) -> Slot {
    s = plan.slot(called);
    assert s is not None, f"no slot for {called}";
    return s;
}

test "working days skip weekends and holidays" {
    cal = Calendar(first=date(2026, 1, 2), holidays={date(2026, 1, 6)});
    got = [cal.at(n).isoformat() for n in range(5)];
    assert got == [
        "2026-01-02",
        "2026-01-05",
        "2026-01-07",
        "2026-01-08",
        "2026-01-09",
    ], f"got {got}";
}

test "a start date on a weekend starts on the next working day" {
    cal = Calendar(first=date(2026, 1, 3));
    assert cal.at(0) == date(2026, 1, 5);
}

test "earliest dates follow estimates, gaps and the calendar" {
    loaded = web_plan();
    cal = calendar_of(loaded.project);
    plan = make_schedule({});
    assert [s.item.name for s in plan.slots] == [
        "docs",
        "design",
        "api",
        "ui",
        "integ",
        "review",
        "launch",
    ];
    assert dates(cal, slot_of(plan, "design")) == ("2026-01-05", "2026-01-07");
    assert dates(cal, slot_of(plan, "api")) == ("2026-01-08", "2026-01-14");
    assert dates(cal, slot_of(plan, "ui")) == ("2026-01-09", "2026-01-14");
    assert dates(cal, slot_of(plan, "integ")) == ("2026-01-15", "2026-01-16");
    assert dates(cal, slot_of(plan, "review")) == ("2026-01-19", "2026-01-19");
    assert plan.finish == 11;
    assert cal.at(plan.finish - 1) == date(2026, 1, 19);
    assert slot_of(plan, "launch").length == 0;
}

test "done items are left out and hold nothing up" {
    web_plan();
    plan = make_schedule({});
    assert plan.slot("spec") is None;
    assert slot_of(plan, "design").start == 0;
}

test "a done item's gap still counts from the start" {
    web_plan();
    add_task("paint", 1);
    add_task("dry", 1);
    add_wait("dry", "paint", 3, "needs 3 days to dry");
    set_done("paint", True);
    assert slot_of(make_schedule({}), "dry").start == 3;
}

test "a holiday pushes everything after it" {
    loaded = web_plan();
    add_holiday(loaded.project, "2026-01-12");
    cal = calendar_of(loaded.project);
    plan = make_schedule({});
    assert dates(cal, slot_of(plan, "api")) == ("2026-01-08", "2026-01-15");
    assert cal.at(plan.finish - 1) == date(2026, 1, 20);
}

test "the longest chain has no slack and the rest say how much they have" {
    web_plan();
    plan = make_schedule({});
    critical = [s.item.name for s in plan.slots if s.slack == 0];
    assert critical == ["design", "api", "ui", "integ", "review", "launch"], f"got {critical}";
    assert slot_of(plan, "docs").slack == 9;
}

test "a slip inside an item's slack does not move the finish" {
    web_plan();
    before = make_schedule({});
    after = make_schedule({"docs": 5});
    assert after.finish == before.finish;
    assert slot_of(after, "docs").slack == 4;
}

test "a slip past an item's slack moves the finish by the excess" {
    web_plan();
    before = make_schedule({});
    after = make_schedule({"docs": 12});
    assert after.finish - before.finish == 3;
    assert slot_of(after, "docs").slack == 0;
    assert slot_of(after, "design").slack == 3;
}

test "a slip on the longest chain moves the finish by all of it" {
    web_plan();
    assert make_schedule({"api": 2}).finish - make_schedule({}).finish == 2;
    assert make_schedule({"review": 1}).finish - make_schedule({}).finish == 1;
}

test "a plan with nothing open has an empty schedule" {
    new_plan("Empty", "2026-01-05", "empty.json");
    plan = make_schedule({});
    assert plan.slots == [] and plan.finish == 0;
}

test "a plan with a loop has no schedule, and the loop is named" {
    plan_items = [
        {"name": "a", "kind": "task", "estimate": 2, "waits_for": [{"item": "b"}]},
        {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
        {"name": "c", "kind": "task", "estimate": 1},
    ];
    parse_text(
        json.dumps({"project": "Loop", "start": "2026-01-05", "items": plan_items}), "loop.json"
    );
    try {
        make_schedule({});
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
