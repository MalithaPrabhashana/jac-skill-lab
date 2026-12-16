test "blocked-by lists everything upstream once, nearest first, with its steps" {
    top = add_task("top", 1);
    left = add_task("left", 1);
    right = add_task("right", 1);
    base = add_task("base", 1);
    first = add_task("first", 1);
    safe_wait(top, left, 0, "");
    safe_wait(top, right, 0, "");
    safe_wait(left, base, 0, "");
    safe_wait(right, base, 0, "");
    safe_wait(base, first, 0, "");
    got = [(r.it.name, r.steps) for r in blocked_by(top)];
    assert got == [("left", 1), ("right", 1), ("base", 2), ("first", 3)], f"got {got}";
    assert blocked_by(first) == [];
}

test "impact lists everything downstream once, nearest first" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    c = add_task("c", 1);
    m = add_milestone("m");
    safe_wait(b, a, 0, "");
    safe_wait(c, a, 0, "");
    safe_wait(m, b, 0, "");
    safe_wait(m, c, 0, "");
    got = [(r.it.name, r.steps) for r in impact(a)];
    assert got == [("b", 1), ("c", 1), ("m", 2)], f"got {got}";
    assert impact(m) == [];
}

test "many paths between two items never list an item twice" {
    made: list[Item] = [];
    for i in range(8) {
        it = add_task(f"t{i}", 1);
        for earlier in made {
            safe_wait(it, earlier, 0, "");
        }
        made.append(it);
    }
    up = blocked_by(made[-1]);
    assert len(up) == 7;
    assert all(r.steps == 1 for r in up);
    down = impact(made[0]);
    assert sorted([r.it.name for r in down]) == [f"t{i}" for i in range(1, 8)];
    assert len({r.it.name for r in down}) == len(down);
}

test "the shortest distance counts when a near and a far path meet" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    c = add_task("c", 1);
    d = add_task("d", 1);
    safe_wait(a, b, 0, "");
    safe_wait(b, c, 0, "");
    safe_wait(c, d, 0, "");
    safe_wait(a, d, 0, "");
    got = {r.it.name: r.steps for r in blocked_by(a)};
    assert got == {"b": 1, "d": 1, "c": 2}, f"got {got}";
}

test "ready lists open tasks and approvals whose waits are all done" {
    add_person("cy");
    a = add_task("a", 2);
    b = add_task("b", 1);
    ok = add_approval("ok", "cy");
    m = add_milestone("m");
    c = add_task("c", 1);
    safe_wait(b, a, 0, "");
    safe_wait(ok, a, 0, "");
    safe_wait(m, ok, 0, "");
    safe_wait(c, m, 0, "");
    assert [it.name for it in ready()] == ["a"];
    mark_done(a);
    assert [it.name for it in ready()] == ["b", "ok"];
    mark_done(ok);
    assert is_done(m);
    assert [it.name for it in ready()] == ["b", "c"];
}

test "a milestone is done exactly when everything it waits for is done" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    m = add_milestone("m");
    safe_wait(m, a, 0, "");
    safe_wait(m, b, 0, "");
    assert not is_done(m);
    mark_done(a);
    assert not is_done(m);
    mark_done(b);
    assert is_done(m);
    try {
        mark_done(m);
        assert False, "a milestone was marked done by hand";
    } except PlanError {}
}

test "unowned stops at the nearest open item with no lead" {
    ann = add_person("ann");
    x = add_task("x", 1);
    y = add_task("y", 1);
    gate = add_milestone("gate");
    z = add_task("z", 1);
    w = add_task("w", 1);
    old = add_task("old", 1);
    safe_wait(x, y, 0, "");
    safe_wait(y, old, 0, "");
    safe_wait(y, gate, 0, "");
    safe_wait(gate, z, 0, "");
    safe_wait(z, w, 0, "");
    assign(ann, x, "lead");
    assign(ann, y, "lead");
    mark_done(old);
    found = unowned(x);
    assert found is not None;
    assert found.it.name == "z" and found.steps == 3, f"got {found.it.name} {found.steps}";
    assign(ann, z, "lead");
    found = unowned(x);
    assert found is not None and found.it.name == "w";
    assign(ann, w, "lead");
    assert unowned(x) is None;
}

test "a wait that closes a loop is refused, and the loop is named" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    c = add_task("c", 1);
    safe_wait(a, b, 0, "");
    safe_wait(b, c, 0, "");
    try {
        safe_wait(c, a, 0, "");
        assert False, "the loop was accepted";
    } except PlanError as e {
        assert "c -> a -> b -> c" in str(e), str(e);
    }
    assert [w.other.name for w in waits_of(c)] == [];
    try {
        safe_wait(a, a, 0, "");
        assert False, "an item waited for itself";
    } except PlanError as e {
        assert "a -> a" in str(e), str(e);
    }
}

test "chain questions end on a plan with a loop and list each item once" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    c = add_task("c", 1);
    m = add_milestone("m");
    tail = add_task("tail", 1);
    add_wait(a, b, 0, "");
    add_wait(b, c, 0, "");
    add_wait(c, a, 0, "");
    add_wait(m, c, 0, "");
    add_wait(tail, m, 0, "");
    up = [r.it.name for r in blocked_by(a)];
    assert up == ["b", "c"], f"got {up}";
    down = [r.it.name for r in impact(a)];
    assert down == ["c", "b", "m", "tail"], f"got {down}";
    assert not is_done(m);
    assert ready() == [];
    found = unowned(tail);
    assert found is not None and found.it.name == "c";
    assert loop_through(a) == ["a", "b", "c", "a"];
    assert loop_through(tail) == [];
}

test "find_loops names every loop, milestones in loops too" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    d = add_task("d", 1);
    m1 = add_milestone("m1");
    m2 = add_milestone("m2");
    ok = add_task("ok", 1);
    add_wait(a, b, 0, "");
    add_wait(b, a, 0, "");
    add_wait(d, d, 0, "");
    add_wait(m1, m2, 0, "");
    add_wait(m2, m1, 0, "");
    add_wait(ok, a, 0, "");
    loops = find_loops();
    assert loops == [["a", "b", "a"], ["d", "d"], ["m1", "m2", "m1"]], f"got {loops}";
    assert not is_done(m1) and not is_done(m2);
}

test "a plan with no loop has none to report" {
    a = add_task("a", 1);
    b = add_task("b", 1);
    safe_wait(a, b, 0, "");
    assert find_loops() == [];
}
