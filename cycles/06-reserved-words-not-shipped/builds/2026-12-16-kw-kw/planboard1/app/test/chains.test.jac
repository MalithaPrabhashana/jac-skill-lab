test "blocked-by lists everything upstream, nearest first, each once" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 1);
    plan.add_task("b", 1);
    plan.add_task("c", 1);
    plan.add_task("d", 1);
    plan.add_task("e", 1);
    add_wait(plan.item("e"), plan.item("c"), 0, "");
    add_wait(plan.item("e"), plan.item("d"), 0, "");
    add_wait(plan.item("c"), plan.item("b"), 0, "");
    add_wait(plan.item("d"), plan.item("b"), 0, "");
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    add_wait(plan.item("e"), plan.item("a"), 0, "");
    got = [(r.it.name, r.steps) for r in blocked_by(plan.item("e"))];
    assert got == [("c", 1), ("d", 1), ("a", 1), ("b", 2)], f"got {got}";
    assert blocked_by(plan.item("a")) == [];
}

test "impact lists everything downstream, each once at its shortest distance" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    for n in ["a", "b", "c", "d"] {
        plan.add_task(n, 1);
    }
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    add_wait(plan.item("c"), plan.item("a"), 0, "");
    add_wait(plan.item("d"), plan.item("b"), 0, "");
    add_wait(plan.item("d"), plan.item("c"), 0, "");
    got = [(r.it.name, r.steps) for r in impact(plan.item("a"))];
    assert got == [("b", 1), ("c", 1), ("d", 2)], f"got {got}";
    assert impact(plan.item("d")) == [];
}

test "many items waiting on one item are each listed once" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("base", 1);
    plan.add_milestone("end");
    for i in range(30) {
        plan.add_task(f"t{i}", 1);
        add_wait(plan.item(f"t{i}"), plan.item("base"), 0, "");
        add_wait(plan.item("end"), plan.item(f"t{i}"), 0, "");
    }
    up = blocked_by(plan.item("end"));
    assert len(up) == 31;
    assert len(set([r.it.name for r in up])) == 31;
    assert up[-1].it.name == "base" and up[-1].steps == 2;
    down = impact(plan.item("base"));
    assert len(down) == 31 and down[-1].it.name == "end";
}

test "ready lists open items whose waits are all done" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 1);
    plan.add_task("b", 1);
    plan.add_task("c", 1);
    plan.add_milestone("m");
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    add_wait(plan.item("m"), plan.item("a"), 0, "");
    add_wait(plan.item("c"), plan.item("m"), 0, "");
    assert [it.name for it in ready(plan)] == ["a"];
    plan.mark_done("a");
    assert is_done(plan.item("m"));
    assert [it.name for it in ready(plan)] == ["b", "c"];
}

test "unowned finds the nearest open item with no lead and stops there" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_person("ann");
    for n in ["far", "near", "owned", "top"] {
        plan.add_task(n, 1);
    }
    plan.add_milestone("gate");
    plan.assign("ann", "owned", "lead");
    plan.assign("ann", "top", "lead");
    add_wait(plan.item("top"), plan.item("owned"), 0, "");
    add_wait(plan.item("top"), plan.item("gate"), 0, "");
    add_wait(plan.item("gate"), plan.item("near"), 0, "");
    add_wait(plan.item("owned"), plan.item("far"), 0, "");
    r = unowned(plan.item("top"));
    assert r is not None;
    assert r.it.name == "far" and r.steps == 2, f"got {r}";
    plan.mark_done("far");
    r = unowned(plan.item("top"));
    assert r is not None and r.it.name == "near" and r.steps == 2;
    plan.mark_done("near");
    assert unowned(plan.item("top")) is None;
}

test "unowned skips done items and items with a lead" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_person("ann");
    for n in ["a", "b", "c"] {
        plan.add_task(n, 1);
    }
    add_wait(plan.item("c"), plan.item("b"), 0, "");
    add_wait(plan.item("b"), plan.item("a"), 0, "");
    plan.assign("ann", "b", "lead");
    r = unowned(plan.item("c"));
    assert r is not None and r.it.name == "a" and r.steps == 2;
    plan.mark_done("a");
    assert unowned(plan.item("c")) is None;
}

test "a wait that closes a loop is refused, and the loop is named" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    for n in ["a", "b", "c"] {
        plan.add_task(n, 1);
    }
    add_wait(plan.item("a"), plan.item("b"), 0, "");
    add_wait(plan.item("b"), plan.item("c"), 0, "");
    try {
        add_wait(plan.item("c"), plan.item("a"), 0, "");
        assert False, "the loop was allowed";
    } except PlanError as e {
        assert "c -> a -> b -> c" in str(e), str(e);
    }
    try {
        add_wait(plan.item("b"), plan.item("a"), 0, "");
        assert False, "the two-item loop was allowed";
    } except PlanError as e {
        assert "b -> a -> b" in str(e), str(e);
    }
    try {
        add_wait(plan.item("a"), plan.item("a"), 0, "");
        assert False, "a self wait was allowed";
    } except PlanError as e {
        assert "itself" in str(e);
    }
    assert find_loops(plan) == [];
}

test "a wait said twice changes its gap and reason" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 1);
    plan.add_task("b", 1);
    assert add_wait(plan.item("b"), plan.item("a"), 0, "");
    assert not add_wait(plan.item("b"), plan.item("a"), 2, "cure");
    e = wait_edge(plan.item("b"), plan.item("a"));
    assert e is not None and e.gap == 2 and e.reason == "cure";
    assert len(plan.item("b").prerequisites()) == 1;
}

test "chain questions finish on a plan that has loops" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    for n in ["a", "b", "c", "d"] {
        plan.add_task(n, 1);
    }
    plan.add_milestone("m");
    link_wait(plan.item("a"), plan.item("b"), 0, "");
    link_wait(plan.item("b"), plan.item("c"), 0, "");
    link_wait(plan.item("c"), plan.item("a"), 0, "");
    link_wait(plan.item("d"), plan.item("c"), 0, "");
    link_wait(plan.item("m"), plan.item("m"), 0, "");
    up = [(r.it.name, r.steps) for r in blocked_by(plan.item("d"))];
    assert up == [("c", 1), ("a", 2), ("b", 3)], f"got {up}";
    down = [r.it.name for r in impact(plan.item("a"))];
    assert down == ["c", "b", "d"], f"got {down}";
    assert [r.it.name for r in blocked_by(plan.item("a"))] == ["b", "c"];
    r = unowned(plan.item("d"));
    assert r is not None and r.it.name == "c";
    assert not is_done(plan.item("m"));
    assert [it.name for it in ready(plan)] == [];
    loops = [loop_text(l) for l in find_loops(plan)];
    assert loops == ["a -> b -> c -> a", "m -> m"], f"got {loops}";
}
