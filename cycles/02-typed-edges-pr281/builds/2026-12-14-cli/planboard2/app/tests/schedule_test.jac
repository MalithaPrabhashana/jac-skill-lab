"""Tests of the working-day calendar, the schedule, the longest chain, what-if slips and loops."""

import from datetime { date }

with entry {
    start_plan("Apollo", "2027-01-04");
    add_person("cy");
    add_task("spec", 3);
    add_task("design", 2);
    add_task("api", 4);
    add_task("ui", 3);
    add_task("test", 2);
    add_approval("review", "cy");
    add_milestone("launch");
    add_task("docs", 1);
    add_wait("design", "spec");
    add_wait("api", "design");
    add_wait("ui", "design");
    add_wait("test", "api");
    add_wait("test", "ui", 1);
    add_wait("review", "test");
    add_wait("launch", "review");
    add_wait("launch", "docs");
    add_wait("docs", "spec");
    mark_done("spec");
}

test "working days skip weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 1), off={"2027-01-05"});
    assert [cal.day(i).isoformat() for i in range(5)] == [
        "2027-01-01",
        "2027-01-04",
        "2027-01-06",
        "2027-01-07",
        "2027-01-08",
    ];
    weekend = Calendar(first=date(2027, 1, 2));
    assert weekend.day(0) == date(2027, 1, 4);
    assert weekend.day(5) == date(2027, 1, 11);
}

test "each open item gets its earliest dates" {
    sched = plan_schedule();
    got: dict[str, tuple[str, str, int]] = {};
    for s in sched.slots {
        got[s.item.name] = (sched.start_of(s).isoformat(), sched.end_of(s).isoformat(), s.room());
    }
    assert "spec" not in got, "done items are not scheduled";
    assert got["design"] == ("2027-01-04", "2027-01-05", 0);
    assert got["api"] == ("2027-01-06", "2027-01-11", 0);
    assert got["ui"] == ("2027-01-06", "2027-01-08", 0), "the 1-day gap leaves ui no room";
    assert got["test"] == ("2027-01-12", "2027-01-13", 0);
    assert got["review"] == ("2027-01-14", "2027-01-14", 0);
    assert got["launch"] == ("2027-01-14", "2027-01-14", 0);
    assert got["docs"] == ("2027-01-04", "2027-01-04", 8);
    assert sched.finish == 9;
    assert sched.finish_date() == date(2027, 1, 14);
}

test "the longest chain is the items with no room" {
    sched = plan_schedule();
    longest = [s.item.name for s in sched.slots if s.critical()];
    assert longest == ["design", "ui", "api", "test", "review", "launch"], str(longest);
}

test "a gap pushes the next item" {
    add_wait("review", "test", 3);
    sched = plan_schedule();
    for s in sched.slots {
        if s.item.name == "review" {
            assert sched.start_of(s) == date(2027, 1, 19);
        }
    }
    assert sched.finish_date() == date(2027, 1, 19);
}

test "a holiday moves the dates after it" {
    add_holiday("2027-01-12");
    assert plan_schedule().finish_date() == date(2027, 1, 15);
}

test "what-if: a slip on the longest chain moves the finish" {
    moved = plan_schedule({"api": 2});
    assert moved.finish - plan_schedule().finish == 2;
    assert moved.finish_date() == date(2027, 1, 18);
    off = [s.item.name for s in moved.slots if not s.critical()];
    assert "ui" in off, "ui gets room when api runs late";
}

test "what-if: a slip within an item's room moves nothing" {
    assert plan_schedule({"docs": 8}).finish == 9;
    assert plan_schedule({"docs": 9}).finish == 10;
}

test "done items let what waits on them start at the beginning" {
    for called in ["design", "api", "ui"] {
        mark_done(called);
    }
    sched = plan_schedule();
    first = sched.slots[0];
    assert first.item.name in ["docs", "test"] and first.early == 0;
    assert sched.finish_date() == date(2027, 1, 6);
}

test "an all-done plan has nothing to schedule" {
    for called in ["design", "api", "ui", "test", "review", "docs"] {
        mark_done(called);
    }
    assert plan_schedule().slots == [];
}

test "a loop is refused by name, not hung on" {
    item_named("design") +>:WaitsFor:+> item_named("test");
    try {
        plan_schedule();
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "api -> design -> test -> api" in str(e), str(e);
    }
}
