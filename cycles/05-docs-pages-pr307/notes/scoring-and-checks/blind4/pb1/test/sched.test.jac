def build_diamond(start: str) -> Plan {
    plan = new_plan("diamond", start);
    bob = add_person("bob");
    for (name, days) in [("spec", 2), ("frame", 3), ("wiring", 2), ("paint", 1), ("test", 2)] {
        add_task(name, days);
    }
    add_approval("qa", bob);
    add_milestone("launch");
    for (a, b, gap) in [
        ("frame", "spec", 0),
        ("wiring", "spec", 0),
        ("paint", "frame", 2),
        ("test", "wiring", 0),
        ("test", "paint", 0),
        ("qa", "test", 0),
        ("launch", "qa", 0),
    ] {
        add_wait(item_named(a), item_named(b), gap, "");
    }
    return plan;
}

def slot_of(sch: Schedule, called: str) -> Slot {
    return [sl for sl in sch.slots if sl.item.name == called][0];
}

def dates_of(sch: Schedule, called: str) -> tuple[str, str] {
    sl = slot_of(sch, called);
    return (sch.first_date(sl).isoformat(), sch.last_date(sl).isoformat());
}

test "the calendar skips weekends and holidays" {
    cal = Calendar(first=parse_date("2027-01-02"), off={"2027-01-05"});
    assert cal.day(0).isoformat() == "2027-01-04";
    assert cal.day(1).isoformat() == "2027-01-06";
    assert cal.day(4).isoformat() == "2027-01-11";
}

test "earliest dates follow estimates, gaps and weekends" {
    plan = build_diamond("2027-01-02");
    sch = schedule_plan(plan, {});
    assert dates_of(sch, "spec") == ("2027-01-04", "2027-01-05");
    assert dates_of(sch, "frame") == ("2027-01-06", "2027-01-08");
    assert dates_of(sch, "wiring") == ("2027-01-06", "2027-01-07");
    assert dates_of(sch, "paint") == ("2027-01-13", "2027-01-13");
    assert dates_of(sch, "test") == ("2027-01-14", "2027-01-15");
    assert dates_of(sch, "qa") == ("2027-01-18", "2027-01-18");
    assert dates_of(sch, "launch") == ("2027-01-18", "2027-01-18");
    assert sch.end == 11;
    assert sch.finish_date().isoformat() == "2027-01-18";
}

test "the longest chain has no slack, and the short branch has some" {
    plan = build_diamond("2027-01-04");
    sch = schedule_plan(plan, {});
    critical = [sl.item.name for sl in sch.slots if sl.critical()];
    assert critical == ["spec", "frame", "paint", "test", "qa", "launch"], f"{critical}";
    assert slot_of(sch, "wiring").slack == 4;
}

test "a holiday pushes the finish" {
    plan = build_diamond("2027-01-04");
    add_holiday(plan, "2027-01-12");
    sch = schedule_plan(plan, {});
    assert dates_of(sch, "paint") == ("2027-01-14", "2027-01-14");
    assert sch.finish_date().isoformat() == "2027-01-19";
}

test "done items leave the schedule and stop holding others" {
    plan = build_diamond("2027-01-04");
    mark_done(item_named("spec"));
    sch = schedule_plan(plan, {});
    assert "spec" not in [sl.item.name for sl in sch.slots];
    assert dates_of(sch, "frame") == ("2027-01-04", "2027-01-06");
    assert sch.end == 9;
}

test "what if: slack absorbs a slip, past it the finish moves" {
    plan = build_diamond("2027-01-04");
    base = schedule_plan(plan, {});
    assert schedule_plan(plan, {"wiring": 4}).end == base.end;
    assert schedule_plan(plan, {"wiring": 6}).end == base.end + 2;
    assert schedule_plan(plan, {"spec": 3}).end == base.end + 3;
    assert slot_of(schedule_plan(plan, {"wiring": 6}), "wiring").critical();
}

test "an approval takes one day and a milestone none" {
    plan = new_plan("p", "2027-01-04");
    add_person("cy");
    a = add_approval("ok", find_person("cy"));
    m = add_milestone("gate");
    add_wait(m, a, 0, "");
    sch = schedule_plan(plan, {});
    assert (slot_of(sch, "ok").start, slot_of(sch, "ok").finish) == (0, 1);
    assert (slot_of(sch, "gate").start, slot_of(sch, "gate").finish) == (1, 1);
    assert sch.finish_date().isoformat() == "2027-01-04";
}

test "a plan with a loop is refused, naming the loop, and does not hang" {
    plan = build_diamond("2027-01-04");
    add_wait(item_named("spec"), item_named("test"), 0, "");
    try {
        schedule_plan(plan, {});
        assert False, "scheduled a loop";
    } except PlanError as e {
        msg = str(e);
        assert "loop" in msg, msg;
        assert "spec waits for test" in msg, msg;
    }
}
