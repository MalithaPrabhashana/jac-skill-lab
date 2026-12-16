test "items start after what they wait for and its gap, and the longest chain is marked" {
    clear_plan();
    root ++> Project(title="t", start="2027-01-04");
    design = root ++> Task(name="design", estimate=3);
    pour = root ++> Task(name="pour", estimate=2);
    paint = root ++> Task(name="paint", estimate=2);
    sign = root ++> Approval(name="sign");
    launch = root ++> Milestone(name="launch");
    docs = root ++> Task(name="docs", estimate=2);
    pour +>:WaitsFor:+> design;
    paint +>:WaitsFor(gap=3):+> pour;
    sign +>:WaitsFor:+> paint;
    launch +>:WaitsFor:+> sign;
    launch +>:WaitsFor:+> docs;
    t = build_timeline();
    got = {s.item.name: (s.start, s.end, s.slack) for s in t.slots};
    assert got["design"] == (0, 3, 0), f"got {got}";
    assert got["pour"] == (3, 5, 0);
    assert got["paint"] == (8, 10, 0);
    assert got["sign"] == (10, 11, 0);
    assert got["launch"] == (11, 11, 0);
    assert got["docs"] == (0, 2, 9);
    assert t.end == 11;
    assert [s.item.name for s in t.slots if s.critical()] == [
        "design",
        "pour",
        "paint",
        "sign",
        "launch",
    ];
}

test "what-if: slipping a critical item moves the finish, slipping within slack does not" {
    clear_plan();
    root ++> Project(title="t", start="2027-01-04");
    a = root ++> Task(name="a", estimate=3);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=2);
    c +>:WaitsFor:+> a;
    c +>:WaitsFor:+> b;
    base = build_timeline();
    assert base.end == 5;
    assert build_timeline("a", 2).end == 7;
    assert build_timeline("b", 2).end == 5;
    assert build_timeline("b", 4).end == 7;
}

test "done items are left out and hold nothing up" {
    clear_plan();
    root ++> Project(title="t", start="2027-01-04");
    a = root ++> Task(name="a", estimate=3, done=True);
    b = root ++> Task(name="b", estimate=2);
    m = root ++> Milestone(name="m");
    b +>:WaitsFor(gap=2):+> a;
    m +>:WaitsFor:+> a;
    t = build_timeline();
    assert [s.item.name for s in t.slots] == ["b"];
    assert t.slots[0].start == 0 and t.end == 2;
}

test "a plan with a loop is refused, naming the loop, and does not hang" {
    clear_plan();
    root ++> Project(title="t", start="2027-01-04");
    x = root ++> Task(name="x", estimate=1);
    y = root ++> Task(name="y", estimate=1);
    x +>:WaitsFor:+> y;
    y +>:WaitsFor:+> x;
    try {
        build_timeline();
        assert False, "a loop was scheduled";
    } except PlanError as e {
        assert "x -> y -> x" in str(e), f"got {e}";
    }
}
