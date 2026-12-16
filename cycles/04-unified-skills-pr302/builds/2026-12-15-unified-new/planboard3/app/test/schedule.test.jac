def house -> list[Item] {
    new_plan("house", "2026-01-05");
    ann = root ++> Person(name="ann");
    design = root ++> Task(name="design", estimate=3);
    build = root ++> Task(name="build", estimate=5);
    wire = root ++> Task(name="wire", estimate=2);
    plaster = root ++> Task(name="plaster", estimate=2);
    paint = root ++> Task(name="paint", estimate=1);
    sign = root ++> Approval(name="signoff");
    add_role(ann, sign, "approver");
    launch = root ++> Milestone(name="launch");
    add_wait(build, design, 0, "");
    add_wait(wire, design, 0, "");
    add_wait(plaster, build, 0, "");
    add_wait(plaster, wire, 0, "");
    add_wait(paint, plaster, 2, "needs 2 days to cure");
    add_wait(sign, paint, 0, "");
    add_wait(launch, sign, 0, "");
    return [design, build, wire, plaster, paint, sign, launch];
}

def dates(sched: Schedule, name: str) -> tuple[str, str] {
    s = sched.slot_of(name);
    assert s is not None, f"{name} is not scheduled";
    return (sched.start_date(s).isoformat(), sched.finish_date(s).isoformat());
}

test "working days skip weekends and holidays" {
    cal = Calendar(first=date(2026, 1, 3), holidays={"2026-01-06"});
    assert cal.day(0) == date(2026, 1, 5), "a Saturday start moves to Monday";
    assert cal.day(1) == date(2026, 1, 7), "the holiday is skipped";
    assert cal.day(4) == date(2026, 1, 12), "the weekend is skipped";
}

test "the schedule gives earliest dates, gaps included" {
    house();
    sched = make_schedule({});
    assert dates(sched, "design") == ("2026-01-05", "2026-01-07");
    assert dates(sched, "build") == ("2026-01-08", "2026-01-14");
    assert dates(sched, "wire") == ("2026-01-08", "2026-01-09");
    assert dates(sched, "plaster") == ("2026-01-15", "2026-01-16");
    assert dates(sched, "paint") == ("2026-01-21", "2026-01-21"), "two days to cure after plaster";
    assert dates(sched, "signoff") == ("2026-01-22", "2026-01-22"), "an approval takes one day";
    assert dates(sched, "launch") == ("2026-01-22", "2026-01-22"), "a milestone takes no time";
    assert sched.end == 14;
    assert sched.end_date() == date(2026, 1, 22);
}

test "the longest chain is marked and the rest has slack" {
    house();
    sched = make_schedule({});
    critical = [s.item.name for s in sched.slots if s.critical()];
    assert critical == ["design", "build", "plaster", "paint", "signoff", "launch"], f"got {critical}";
    wire = sched.slot_of("wire");
    assert wire is not None and wire.slack == 3;
}

test "holidays push the finish out" {
    house();
    project().holidays = ["2026-01-12"];
    sched = make_schedule({});
    assert dates(sched, "build") == ("2026-01-08", "2026-01-15");
    assert sched.end_date() == date(2026, 1, 23);
}

test "a slip within an item's slack does not move the finish" {
    house();
    base = make_schedule({});
    slipped = make_schedule({"wire": 3});
    assert slipped.end == base.end;
    w = slipped.slot_of("wire");
    assert w is not None and w.slack == 0;
}

test "a slip past an item's slack moves the finish by the excess" {
    house();
    base = make_schedule({});
    assert make_schedule({"wire": 4}).end - base.end == 1;
    assert make_schedule({"build": 2}).end - base.end == 2;
    moved = make_schedule({"design": 1});
    assert moved.end_date() == date(2026, 1, 23);
}

test "done items leave the schedule and their dependents start at the start" {
    its = house();
    its[0].done = True;
    sched = make_schedule({});
    assert sched.slot_of("design") is None;
    assert dates(sched, "build") == ("2026-01-05", "2026-01-09");
    for it in its {
        if not isinstance(it, Milestone) {
            it.done = True;
        }
    }
    assert make_schedule({}).slots == [];
}

test "a plan with a loop is refused, with the loop named" {
    its = house();
    add_wait(its[0], its[6], 0, "");
    try {
        make_schedule({});
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "design -> launch -> signoff -> paint -> plaster" in str(e), str(e);
    }
}
