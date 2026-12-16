def plan_of(waits: list[tuple[str, str, int]], days: dict[str, int]) -> dict[str, Item] {
    new_plan("p", "2027-01-04");
    made: dict[str, Item] = {};
    for (name, n) in days.items() {
        made[name] = make_item("milestone" if n < 0 else "task", name, None if n < 0 else n);
    }
    for (waiter, on, gap) in waits {
        add_wait(made[waiter], made[on], gap, "");
    }
    return made;
}

def dates(s: Schedule, it: Item) -> tuple[str, str] {
    slot = s.slot(it);
    cal = s.calendar;
    start = cal.day(slot.early) if slot.days > 0 else cal.finish_of(slot.early, slot.early);
    return (start.isoformat(), cal.finish_of(slot.early, slot.finish()).isoformat());
}

test "each item starts when everything it waits for is finished, plus the gap" {
    made = plan_of(
        [("b", "a", 0), ("c", "a", 2), ("d", "b", 0), ("d", "c", 0), ("end", "d", 0)],
        {"a": 3, "b": 2, "c": 1, "d": 1, "end": -1},
    );
    s = make_schedule({});
    assert dates(s, made["a"]) == ("2027-01-04", "2027-01-06");
    assert dates(s, made["b"]) == ("2027-01-07", "2027-01-08");
    assert dates(s, made["c"]) == ("2027-01-11", "2027-01-11");
    assert dates(s, made["d"]) == ("2027-01-12", "2027-01-12");
    assert dates(s, made["end"]) == ("2027-01-12", "2027-01-12");
    assert s.finish == 7;
    assert s.finish_day() == date(2027, 1, 12);
}

test "the longest chain is the items with no slack" {
    made = plan_of(
        [("b", "a", 0), ("c", "a", 2), ("d", "b", 0), ("d", "c", 0)],
        {"a": 3, "b": 2, "c": 1, "d": 1},
    );
    s = make_schedule({});
    critical = [x.item.name for x in s.slots if x.critical()];
    assert critical == ["a", "c", "d"], f"{critical}";
    assert s.slot(made["b"]).slack() == 1;
}

test "holidays push the dates back" {
    made = plan_of([("b", "a", 0)], {"a": 2, "b": 2});
    project().holidays.append("2027-01-05");
    s = make_schedule({});
    assert dates(s, made["a"]) == ("2027-01-04", "2027-01-06");
    assert dates(s, made["b"]) == ("2027-01-07", "2027-01-08");
}

test "items already done are finished before the start, and their gaps count from it" {
    made = plan_of([("b", "a", 0), ("c", "b", 1)], {"a": 5, "b": 2, "c": 1});
    made["a"].done = True;
    s = make_schedule({});
    assert dates(s, made["b"]) == ("2027-01-04", "2027-01-05");
    assert dates(s, made["c"]) == ("2027-01-07", "2027-01-07");
    assert [x.item.name for x in s.open_slots()] == ["b", "c"];
}

test "a slip on the longest chain moves the finish, and one within the slack does not" {
    made = plan_of(
        [("b", "a", 0), ("c", "a", 0), ("end", "b", 0), ("end", "c", 0)],
        {"a": 1, "b": 4, "c": 1, "end": -1},
    );
    base = make_schedule({});
    assert base.finish == 5;
    assert make_schedule({"c": 3}).finish == 5;
    assert make_schedule({"c": 5}).finish == 7;
    assert make_schedule({"b": 2}).finish == 7;
    assert make_schedule({"a": 1}).finish_day() == date(2027, 1, 11);
}

test "a plan with a loop has no schedule, and the refusal names the loop" {
    made = plan_of([("b", "a", 0)], {"a": 1, "b": 1, "c": 1});
    made["a"] +>:Waits:+> made["b"];
    try {
        make_schedule({});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
}
