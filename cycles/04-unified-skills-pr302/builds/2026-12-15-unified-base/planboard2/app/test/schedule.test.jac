def house -> Plan {
    plan = Plan(project="house", start="2027-01-04");
    survey = plan.add_task("survey", 2);
    design = plan.add_task("design", 3);
    permit = plan.add_approval("permit");
    frame = plan.add_task("frame", 5);
    wire = plan.add_task("wire", 2);
    plumb = plan.add_task("plumb", 3);
    shell = plan.add_milestone("shell");
    drywall = plan.add_task("drywall", 4);
    handover = plan.add_milestone("handover");
    design.wait_for(survey);
    permit.wait_for(design);
    frame.wait_for(permit);
    wire.wait_for(frame);
    plumb.wait_for(frame);
    shell.wait_for(wire);
    shell.wait_for(plumb);
    drywall.wait_for(shell, 1, "let it settle");
    handover.wait_for(drywall);
    handover.wait_for(wire);
    return plan;
}

def rows(t: Timetable) -> dict[str, tuple[int, int, int]] {
    return {s.item.name: (s.start, s.finish, s.slack) for s in t.slots};
}

test "earliest starts follow estimates, approvals and gaps" {
    got = rows(timetable(house()));
    assert got["survey"] == (0, 2, 0);
    assert got["design"] == (2, 5, 0);
    assert got["permit"] == (5, 6, 0), "an approval takes 1 working day";
    assert got["frame"] == (6, 11, 0);
    assert got["wire"] == (11, 13, 1);
    assert got["plumb"] == (11, 14, 0);
    assert got["shell"] == (14, 14, 0), "a milestone takes no time";
    assert got["drywall"] == (15, 19, 0), "the gap of 1 working day";
    assert got["handover"] == (19, 19, 0);
}

test "the project ends with its last item" {
    assert timetable(house()).end == 19;
}

test "the longest chain is the items with no slack" {
    t = timetable(house());
    assert [s.item.name for s in t.slots if s.critical()] == [
        "survey",
        "design",
        "permit",
        "frame",
        "plumb",
        "shell",
        "drywall",
        "handover",
    ];
}

test "a slip within the slack does not move the end" {
    plan = house();
    assert timetable(plan, "wire", 1).end == 19;
    assert timetable(plan, "wire", 3).end == 21;
    assert timetable(plan, "frame", 2).end == 21;
    assert rows(timetable(plan, "wire", 3))["plumb"][2] == 2;
}

test "done items are not scheduled and hold nothing up" {
    plan = house();
    plan.item("survey").done = True;
    plan.item("design").done = True;
    got = rows(timetable(plan));
    assert "survey" not in got and "design" not in got;
    assert got["permit"] == (0, 1, 0);
}

test "a gap after a done item is not waited for" {
    plan = Plan(project="p", start="2027-01-04");
    a = plan.add_task("a", 2, True);
    b = plan.add_task("b", 1);
    b.wait_for(a, 3);
    assert rows(timetable(plan))["b"] == (0, 1, 0);
}

test "items that wait for nothing start at once" {
    plan = Plan(project="p", start="2027-01-04");
    plan.add_task("a", 4);
    plan.add_task("b", 2);
    got = rows(timetable(plan));
    assert got["a"] == (0, 4, 0);
    assert got["b"] == (0, 2, 2);
}

test "a plan with a loop is refused, never scheduled" {
    plan = Plan(project="p", start="2027-01-04");
    a = plan.add_task("a", 1);
    b = plan.add_task("b", 1);
    c = plan.add_task("c", 1);
    b.wait_for(a);
    a.wait_for(b);
    c.wait_for(a);
    try {
        timetable(plan);
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "loop" in str(e);
    }
}
