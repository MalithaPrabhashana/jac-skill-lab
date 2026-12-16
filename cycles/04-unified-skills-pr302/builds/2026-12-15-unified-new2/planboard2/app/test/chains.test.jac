test "blocked-by lists every item before, nearest first, each once, on a diamond" {
    clear_plan();
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    d = root ++> Task(name="d", estimate=1);
    e = root ++> Task(name="e", estimate=1);
    b +>:WaitsFor:+> a;
    c +>:WaitsFor:+> a;
    d +>:WaitsFor:+> b;
    d +>:WaitsFor:+> c;
    e +>:WaitsFor:+> d;
    e +>:WaitsFor:+> a;
    found = [(r.item.name, r.steps) for r in blocked_by(e)];
    assert found == [("a", 1), ("d", 1), ("b", 2), ("c", 2)], f"got {found}";
    assert blocked_by(a) == [];
}

test "impact lists everything that waits, however far forward, each once" {
    clear_plan();
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    m = root ++> Milestone(name="m");
    b +>:WaitsFor:+> a;
    c +>:WaitsFor:+> a;
    m +>:WaitsFor:+> b;
    m +>:WaitsFor:+> c;
    found = [(r.item.name, r.steps) for r in impact_of(a)];
    assert found == [("b", 1), ("c", 1), ("m", 2)], f"got {found}";
    assert impact_of(m) == [];
}

test "ready holds open tasks and approvals whose waits are all done" {
    clear_plan();
    a = root ++> Task(name="a", estimate=1, done=True);
    b = root ++> Task(name="b", estimate=1);
    m = root ++> Milestone(name="m");
    c = root ++> Approval(name="c");
    d = root ++> Task(name="d", estimate=2);
    m +>:WaitsFor:+> a;
    c +>:WaitsFor:+> m;
    d +>:WaitsFor:+> b;
    assert is_done(m), "a milestone is done when all it waits for is done";
    assert [i.name for i in ready_items()] == ["b", "c"];
}

test "unowned stops at the nearest open item with no lead, passing milestones and owned items" {
    clear_plan();
    ann = root ++> Person(name="ann");
    top = root ++> Task(name="top", estimate=1);
    m = root ++> Milestone(name="m");
    led = root ++> Task(name="led", estimate=1);
    far = root ++> Task(name="far", estimate=1);
    farther = root ++> Task(name="farther", estimate=1);
    done = root ++> Task(name="gone", estimate=1, done=True);
    ann +>:Leads:+> led;
    top +>:WaitsFor:+> m;
    top +>:WaitsFor:+> led;
    m +>:WaitsFor:+> done;
    done +>:WaitsFor:+> far;
    far +>:WaitsFor:+> farther;
    found = unowned_before(top);
    assert found is not None and found.item.name == "far" and found.steps == 3, f"got {found}";
    ann +>:Leads:+> far;
    found2 = unowned_before(top);
    assert found2 is not None and found2.item.name == "farther" and found2.steps == 4;
    ann +>:Leads:+> farther;
    assert unowned_before(top) is None;
}

test "a wait that would close a loop is found and named" {
    clear_plan();
    a = root ++> Task(name="a", estimate=1);
    b = root ++> Task(name="b", estimate=1);
    c = root ++> Task(name="c", estimate=1);
    b +>:WaitsFor:+> a;
    c +>:WaitsFor:+> b;
    loop = loop_if_waits(a, c);
    assert [i.name for i in loop] == ["a", "c", "b", "a"], f"got {[i.name for i in loop]}";
    assert loop_text(loop).startswith("a -> c -> b -> a");
    assert [i.name for i in loop_if_waits(a, a)] == ["a", "a"];
    assert loop_if_waits(c, a) == [];
}

test "chains finish on a plan that has loops, and every loop is reported once" {
    clear_plan();
    x = root ++> Task(name="x", estimate=1);
    y = root ++> Task(name="y", estimate=1);
    z = root ++> Milestone(name="z");
    s = root ++> Task(name="s", estimate=1);
    w = root ++> Task(name="w", estimate=1);
    x +>:WaitsFor:+> y;
    y +>:WaitsFor:+> z;
    z +>:WaitsFor:+> x;
    s +>:WaitsFor:+> s;
    w +>:WaitsFor:+> x;
    assert [r.item.name for r in blocked_by(w)] == ["x", "y", "z"];
    assert [r.item.name for r in blocked_by(x)] == ["y", "z"];
    assert [r.item.name for r in impact_of(x)] == ["w", "z", "y"];
    assert not is_done(z);
    assert [i.name for i in ready_items()] == [];
    problems = loop_problems();
    assert len(problems) == 2, f"got {problems}";
    assert "s -> s" in problems[0];
    assert "w ->" not in problems[1] and "x -> y -> z -> x" in problems[1], f"got {problems}";
}
