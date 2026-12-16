"""Tests of the calendar and the schedule: dates, gaps, the longest chain, what-if, and loops."""
import from datetime { date }

def plan_of(items: list[any], holidays: list[str] = [], start: str = "2027-01-04") -> Board;

def task(called: str, days: int, waits: list[any] = []) -> dict[str, any];

def diamond -> Board;

def slot_of(s: Schedule, called: str) -> Slot;

def span(s: Schedule, called: str) -> str;

test "working days skip weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={"2027-01-06"});
    got = [cal.day(i).isoformat() for i in range(5)];
    assert got == [
        "2027-01-04",
        "2027-01-05",
        "2027-01-07",
        "2027-01-08",
        "2027-01-11",
    ], f"got {got}";
}

test "earliest dates follow estimates, waits and gaps" {
    s = plan_schedule(diamond());
    assert span(s, "spec") == "2027-01-04..2027-01-05";
    assert span(s, "api") == "2027-01-06..2027-01-08";
    assert span(s, "ui") == "2027-01-06..2027-01-11";
    assert span(s, "tests") == "2027-01-13..2027-01-14";
    assert span(s, "release") == "2027-01-14..2027-01-14";
    assert s.finish == 9;
    assert s.finish_date().isoformat() == "2027-01-14";
}

test "the longest chain has no slack, and the rest has some" {
    s = plan_schedule(diamond());
    critical = sorted([slot.item.name for slot in s.slots if slot.critical()]);
    assert critical == ["release", "spec", "tests", "ui"], f"got {critical}";
    assert slot_of(s, "api").slack == 2;
}

test "a holiday pushes the finish out" {
    b = diamond();
    b.holidays.append("2027-01-12");
    s = plan_schedule(b);
    assert s.finish_date().isoformat() == "2027-01-15";
}

test "done items are left out and do not hold anything up" {
    b = diamond();
    b.item("spec").done = True;
    s = plan_schedule(b);
    assert "spec" not in [slot.item.name for slot in s.slots];
    assert span(s, "api") == "2027-01-04..2027-01-06";
    assert s.finish == 7;
}

test "an approval takes one day, a milestone none" {
    b = plan_of([
        task("draft", 2),
        {"name": "ok", "kind": "approval", "waits": [{"on": "draft"}]},
        {"name": "gate", "kind": "milestone", "waits": [{"on": "ok"}]},
        task("ship", 1, [{"on": "gate"}]),
    ]);
    s = plan_schedule(b);
    assert span(s, "ok") == "2027-01-06..2027-01-06";
    assert span(s, "gate") == "2027-01-06..2027-01-06";
    assert span(s, "ship") == "2027-01-07..2027-01-07";
}

test "what-if on the longest chain moves the finish" {
    b = diamond();
    base = plan_schedule(b);
    moved = plan_schedule(b, {"ui": 2});
    assert moved.finish - base.finish == 2;
    assert moved.finish_date().isoformat() == "2027-01-18";
}

test "what-if with slack moves the finish only past the slack" {
    b = diamond();
    base = plan_schedule(b);
    assert plan_schedule(b, {"api": 2}).finish == base.finish;
    assert plan_schedule(b, {"api": 3}).finish - base.finish == 1;
    assert slot_of(plan_schedule(b, {"api": 2}), "api").critical();
}

test "a loop is refused with the loop named, not hung on" {
    b = plan_of([
        task("a", 1, [{"on": "c"}]),
        task("b", 1, [{"on": "a"}]),
        task("c", 1, [{"on": "b"}]),
        task("d", 1),
    ]);
    try {
        plan_schedule(b);
        assert False, "no error";
    } except PlanError as e {
        assert "a waits for c, c waits for b, b waits for a" in str(e), str(e);
    }
}

test "a loop through done items does not stop the schedule" {
    b = plan_of([
        task("a", 1, [{"on": "b"}]),
        task("b", 2, [{"on": "a"}]),
        task("c", 1, [{"on": "b"}]),
    ]);
    b.item("a").done = True;
    s = plan_schedule(b);
    assert span(s, "c") == "2027-01-06..2027-01-06";
}

test "nothing open is an empty schedule" {
    b = plan_of([task("a", 1)]);
    b.item("a").done = True;
    s = plan_schedule(b);
    assert s.slots == [] and s.finish == 0;
}
