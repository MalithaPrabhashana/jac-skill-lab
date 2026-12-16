test "blocked-by lists everything upstream once, nearest first, with its steps" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    d = root ++> Task(name="d", estimate=1);
    e = root ++> Task(name="e", estimate=1);
    add_wait(e, c, 0, "");
    add_wait(e, d, 0, "");
    add_wait(c, b, 0, "");
    add_wait(d, b, 0, "");
    add_wait(d, a, 0, "");
    add_wait(b, a, 0, "");
    got = [(r.item.name, r.steps) for r in blocked_by(e)];
    assert got == [("c", 1), ("d", 1), ("b", 2), ("a", 2)], f"got {got}";
    assert blocked_by(a) == [];
}

test "impact lists everything downstream once, however far forward" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    m = root ++> Milestone(name="m");
    add_wait(b, a, 0, "");
    add_wait(c, a, 0, "");
    add_wait(c, b, 0, "");
    add_wait(m, c, 0, "");
    add_wait(m, b, 0, "");
    got = [(r.item.name, r.steps) for r in impact(a)];
    assert got == [("b", 1), ("c", 1), ("m", 2)], f"got {got}";
    assert [r.item.name for r in impact(m)] == [];
}

test "ready lists open items whose waits are all done" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    m = root ++> Milestone(name="m");
    c = root ++> Task(name="c", estimate=1);
    add_wait(b, a, 0, "");
    add_wait(m, a, 0, "");
    add_wait(c, m, 0, "");
    assert [it.name for it in ready()] == ["a"];
    a.done = True;
    assert is_done(m), "a milestone is done once everything it waits for is done";
    assert [it.name for it in ready()] == ["b", "c"];
}

test "unowned stops at the nearest open item with no lead" {
    new_plan("t", "2026-01-05");
    ann = root ++> Person(name="ann");
    far = root ++> Task(name="far", estimate=1);
    near = root ++> Task(name="near", estimate=1);
    led = root ++> Task(name="led", estimate=1);
    gate = root ++> Milestone(name="gate");
    sign = root ++> Approval(name="sign");
    top = root ++> Task(name="top", estimate=1);
    add_role(ann, led, "lead");
    add_role(ann, sign, "approver");
    add_wait(top, gate, 0, "");
    add_wait(gate, led, 0, "");
    add_wait(gate, sign, 0, "");
    add_wait(led, near, 0, "");
    add_wait(near, far, 0, "");
    r = unowned(top);
    assert r is not None and r.item.name == "near" and r.steps == 3, f"got {r}";
    near.done = True;
    r2 = unowned(top);
    assert r2 is not None and r2.item.name == "far" and r2.steps == 4;
    add_role(ann, far, "lead");
    assert unowned(top) is None;
    assert unowned(far) is None;
}

test "an approval with no approver counts as unowned" {
    new_plan("t", "2026-01-05");
    sign = root ++> Approval(name="sign");
    top = root ++> Task(name="top", estimate=1);
    add_wait(top, sign, 0, "");
    r = unowned(top);
    assert r is not None and r.item.name == "sign" and r.steps == 1;
}

test "a wait that closes a loop is found and named, at any distance" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    add_wait(b, a, 0, "");
    add_wait(c, b, 0, "");
    assert loop_text(loop_if_waits(a, c)) == "a -> c -> b -> a";
    assert loop_text(loop_if_waits(a, b)) == "a -> b -> a";
    assert loop_text(loop_if_waits(a, a)) == "a -> a";
    assert loop_if_waits(c, a) == [];
}

test "every loop in a plan is found once" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    d = root ++> Task(name="d", estimate=1);
    m = root ++> Milestone(name="m");
    n = root ++> Milestone(name="n");
    add_wait(a, b, 0, "");
    add_wait(b, c, 0, "");
    add_wait(c, a, 0, "");
    add_wait(d, d, 0, "");
    add_wait(d, a, 0, "");
    add_wait(m, n, 0, "");
    add_wait(n, m, 0, "");
    got = sorted([loop_text(cycle) for cycle in all_loops()]);
    assert got == ["a -> b -> c -> a", "d -> d", "m -> n -> m"], f"got {got}";
}

test "chain questions end on a plan with loops" {
    new_plan("t", "2026-01-05");
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    m = root ++> Milestone(name="m");
    n = root ++> Milestone(name="n");
    add_wait(a, b, 0, "");
    add_wait(b, a, 0, "");
    add_wait(m, n, 0, "");
    add_wait(n, m, 0, "");
    add_wait(n, a, 0, "");
    assert [r.item.name for r in blocked_by(a)] == ["b"];
    assert [r.item.name for r in impact(a)] == ["b", "n", "m"];
    assert [r.item.name for r in blocked_by(m)] == ["n", "a", "b"];
    assert not is_done(m);
    assert ready() == [];
    r = unowned(m);
    assert r is not None and r.item.name == "a";
}
