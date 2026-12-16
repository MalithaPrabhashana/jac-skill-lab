import from datetime { date }

glob PLAN: str = """
{"project": {"name": "Sched", "start": "2027-01-04", "holidays": ["2027-01-06"]},
 "people": ["bob"],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2},
  {"name": "b", "kind": "task", "estimate": 3, "waits_for": [{"item": "a", "gap": 2, "reason": "needs 2 days to cure"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
  {"name": "d", "kind": "task", "estimate": 2, "waits_for": [{"item": "b"}, {"item": "c"}]},
  {"name": "e", "kind": "approval", "approver": "bob", "waits_for": [{"item": "d"}]},
  {"name": "m", "kind": "milestone", "waits_for": [{"item": "e"}]}
 ]}
""";

test "the calendar skips weekends and holidays" {
    cal = Calendar(first=date(2027, 1, 2), holidays={date(2027, 1, 6)});
    assert cal.day(0) == date(2027, 1, 4), "a Saturday start begins on Monday";
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7), "the holiday is skipped";
    assert cal.day(4) == date(2027, 1, 11), "the weekend is skipped";
}

test "earliest dates follow estimates, gaps and the calendar" {
    assert load_text(PLAN) == [];
    sched = make_schedule({});
    got: dict[str, tuple[str, str]] = {};
    for s in sched.slots {
        got[s.item.name] = (sched.starts(s).isoformat(), sched.finishes(s).isoformat());
    }
    assert got["a"] == ("2027-01-04", "2027-01-05");
    assert got["b"] == ("2027-01-11", "2027-01-13"), f"b got {got['b']}";
    assert got["c"] == ("2027-01-07", "2027-01-07");
    assert got["d"] == ("2027-01-14", "2027-01-15");
    assert got["e"] == ("2027-01-18", "2027-01-18");
    assert got["m"] == ("2027-01-18", "2027-01-18");
    assert sched.end == 10;
    assert sched.finish() == date(2027, 1, 18);
}

test "the longest chain has no slack" {
    load_text(PLAN);
    sched = make_schedule({});
    critical = {s.item.name for s in sched.slots if s.critical()};
    assert critical == {"a", "b", "d", "e", "m"}, f"got {critical}";
    slack = {s.item.name: s.slack() for s in sched.slots};
    assert slack["c"] == 4;
}

test "a slip within the slack does not move the finish" {
    load_text(PLAN);
    base = make_schedule({});
    changed = make_schedule({"c": 4});
    assert changed.end == base.end;
    assert make_schedule({"c": 5}).end == base.end + 1;
}

test "a slip on the longest chain moves the finish by as much" {
    load_text(PLAN);
    base = make_schedule({});
    changed = make_schedule({"b": 3});
    assert changed.end - base.end == 3;
    assert changed.finish() == date(2027, 1, 21);
}

test "done items are left out and their followers start sooner" {
    load_text(PLAN);
    find_item("a").done = True;
    sched = make_schedule({});
    assert "a" not in [s.item.name for s in sched.slots];
    first = sched.slots[0];
    assert first.item.name == "c" and sched.starts(first) == date(2027, 1, 4);
    b = sched.slot_of(find_item("b"));
    assert b is not None
        and sched.starts(b) == date(2027, 1, 7), "the cure gap still counts after a done item";
}

test "a plan with a loop is refused and the loop is named" {
    load_text(PLAN);
    text = PLAN.replace(
        "{\"name\": \"a\", \"kind\": \"task\", \"estimate\": 2}",
        "{\"name\": \"a\", \"kind\": \"task\", \"estimate\": 2, \"waits_for\": [{\"item\": \"d\"}]}",
    );
    assert load_text(text) == [];
    try {
        make_schedule({});
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "a -> d -> b -> a" in str(e), f"got {e}";
    }
}
