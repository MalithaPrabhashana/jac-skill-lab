def task(name: str, days: int = 1) -> Item {
    return add_task(name, days);
}

def names(found: list[Step]) -> list[tuple[str, int]] {
    return [(s.item.name, s.steps) for s in found];
}

def diamond -> list[Item] {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    e = task("e");
    link_wait(b, a);
    link_wait(c, a);
    link_wait(d, b);
    link_wait(d, c);
    link_wait(e, d);
    link_wait(e, a);
    return [a, b, c, d, e];
}

test "blocked-by lists everything back, nearest first, each once" {
    items = diamond();
    assert names(blocked_by(items[4])) == [("d", 1), ("a", 1), ("b", 2), ("c", 2)];
    assert names(blocked_by(items[3])) == [("b", 1), ("c", 1), ("a", 2)];
    assert blocked_by(items[0]) == [];
}

test "impact lists everything forward, each once, and leaves out done items" {
    items = diamond();
    assert names(impact(items[0])) == [("b", 1), ("c", 1), ("e", 1), ("d", 2)];
    mark_done(items[2]);
    assert names(impact(items[0])) == [("b", 1), ("e", 1), ("d", 2)];
}

test "many items waiting on one item are each listed once" {
    hub = task("hub");
    for i in range(20) {
        link_wait(task(f"w{i}"), hub);
    }
    found = impact(hub);
    assert len(found) == 20;
    assert len({s.item.name for s in found}) == 20;
}

test "ready is the open items whose waits are all done" {
    items = diamond();
    assert [it.name for it in ready()] == ["a"];
    mark_done(items[0]);
    assert [it.name for it in ready()] == ["b", "c"];
    mark_done(items[1]);
    mark_done(items[2]);
    assert [it.name for it in ready()] == ["d"];
}

test "a milestone is done when everything it waits for is done" {
    a = task("a");
    b = task("b");
    m1 = add_milestone("m1");
    m2 = add_milestone("m2");
    link_wait(m1, a);
    link_wait(m2, m1);
    link_wait(m2, b);
    assert not is_done(m2);
    mark_done(a);
    assert is_done(m1) and not is_done(m2);
    mark_done(b);
    assert is_done(m2);
    assert is_done(add_milestone("empty"));
}

test "a milestone cannot be marked done by hand" {
    m = add_milestone("m");
    try {
        mark_done(m);
        assert False, "marked a milestone done";
    } except PlanError {}
}

test "unowned finds the nearest open item with no lead and stops there" {
    ann = add_person("ann");
    items = diamond();
    assign(items[3], ann, "lead");
    assign(items[1], ann, "lead");
    found = unowned(items[4]);
    assert found is not None;
    assert (found.item.name, found.steps) == ("a", 1);
    assign(items[0], ann, "lead");
    found = unowned(items[4]);
    assert found is not None and (found.item.name, found.steps) == ("c", 2);
    mark_done(items[2]);
    assert unowned(items[4]) is None;
}

test "unowned passes through milestones and counts an approver as the lead" {
    ann = add_person("ann");
    a = task("a");
    gate = add_milestone("gate");
    ok = add_approval("ok", ann);
    end = task("end");
    link_wait(end, ok);
    link_wait(ok, gate);
    link_wait(gate, a);
    found = unowned(end);
    assert found is not None and (found.item.name, found.steps) == ("a", 3);
}

test "a wait that would close a loop is refused and the loop named" {
    items = diamond();
    try {
        add_wait(items[0], items[4]);
        assert False, "made a loop";
    } except PlanError as e {
        assert "a -> e -> a" in str(e), str(e);
    }
    try {
        add_wait(items[0], items[1]);
        assert False, "made a loop of two";
    } except PlanError as e {
        assert "a -> b -> a" in str(e), str(e);
    }
    try {
        add_wait(items[0], items[0]);
        assert False, "an item waited for itself";
    } except PlanError {}
    assert len(waits_for(items[0])) == 0;
}

test "a plan with loops is walked to the end, each item once" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    link_wait(a, b);
    link_wait(b, c);
    link_wait(c, a);
    link_wait(d, a);
    link_wait(c, d);
    assert names(blocked_by(a)) == [("b", 1), ("c", 2), ("d", 3)];
    assert names(impact(a)) == [("c", 1), ("d", 1), ("b", 2)];
    assert ready() == [];
    assert unowned(a) is not None;
    assert loops() == [["a", "b", "c", "a"], ["d", "a", "b", "c", "d"]];
}

test "milestones waiting on each other are never done" {
    m = add_milestone("m");
    n = add_milestone("n");
    link_wait(m, n);
    link_wait(n, m);
    assert not is_done(m);
    assert not is_done(n);
    assert loops() == [["m", "n", "m"]];
}

test "every separate loop is found" {
    a = task("a");
    b = task("b");
    x = task("x");
    y = task("y");
    z = task("z");
    link_wait(a, b);
    link_wait(b, a);
    link_wait(x, y);
    link_wait(y, z);
    link_wait(z, x);
    assert loops() == [["a", "b", "a"], ["x", "y", "z", "x"]];
}
