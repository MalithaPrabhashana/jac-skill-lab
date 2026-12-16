def task(called: str, days: int = 1) -> Task {
    return root ++> Task(name=called, estimate=days);
}

def needs(waiter: Item, target: Item, gap: int = 0) {
    waiter +>:WaitsFor(gap=gap):+> target;
}

def names_steps(found: list[Reached]) -> list[tuple[str, int]] {
    return [(r.item.name, r.steps) for r in found];
}

test "blocked-by goes all the way back, nearest first, with steps" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    needs(d, c);
    needs(c, b);
    needs(b, a);
    assert names_steps(reach(d, True)) == [("c", 1), ("b", 2), ("a", 3)];
    assert reach(a, True) == [];
}

test "blocked-by lists an item reached by many paths once, at its nearest distance" {
    base = task("base");
    left = task("left");
    right = task("right");
    top = task("top");
    needs(left, base);
    needs(right, base);
    needs(top, left);
    needs(top, right);
    needs(top, base);
    found = names_steps(reach(top, True));
    assert sorted(found) == [("base", 1), ("left", 1), ("right", 1)];
    assert len(found) == 3;
}

test "impact goes forward through every waiter, each once" {
    base = task("base");
    left = task("left");
    right = task("right");
    top = task("top");
    needs(left, base);
    needs(right, base);
    needs(top, left);
    needs(top, right);
    found = names_steps(reach(base, False));
    assert found[0][1] == 1 and found[1][1] == 1;
    assert sorted(found) == [("left", 1), ("right", 1), ("top", 2)];
}

test "ready holds open items whose waits are all done" {
    a = task("a");
    b = task("b");
    c = task("c");
    m = root ++> Milestone(name="m");
    d = task("d");
    needs(b, a);
    needs(c, b);
    needs(m, a);
    needs(d, m);
    assert [i.name for i in ready_items()] == ["a"];
    a.done = True;
    assert is_done(m);
    assert [i.name for i in ready_items()] == ["b", "d"];
}

test "a milestone is done only when everything it waits for is done" {
    a = task("a");
    b = task("b");
    m = root ++> Milestone(name="m");
    needs(m, a);
    needs(m, b);
    a.done = True;
    assert not is_done(m);
    b.done = True;
    assert is_done(m);
}

test "unowned finds the nearest open item without a lead and stops there" {
    ann = root ++> Person(name="ann");
    far = task("far");
    near = task("near");
    owned = task("owned");
    finish = root ++> Milestone(name="finish");
    needs(finish, owned);
    needs(owned, near);
    needs(near, far);
    ann +>:Works(role=Role.LEAD):+> owned;
    hit = nearest_unowned(finish);
    assert hit is not None and hit.item.name == "near" and hit.steps == 2;
    ann +>:Works(role=Role.LEAD):+> near;
    hit = nearest_unowned(finish);
    assert hit is not None and hit.item.name == "far" and hit.steps == 3;
    far.done = True;
    assert nearest_unowned(finish) is None;
}

test "unowned skips done items and milestones but looks past them" {
    first = task("first");
    gate = root ++> Milestone(name="gate");
    done_one = task("done_one");
    last = task("last");
    needs(last, done_one);
    needs(done_one, gate);
    needs(gate, first);
    done_one.done = True;
    hit = nearest_unowned(last);
    assert hit is not None and hit.item.name == "first" and hit.steps == 3;
}

test "unowned counts an approval with no approver" {
    sign = root ++> Approval(name="sign");
    work = task("work");
    needs(work, sign);
    hit = nearest_unowned(work);
    assert hit is not None and hit.item.name == "sign";
}

test "a wait that closes a loop is refused, named, and not made" {
    a = task("a");
    b = task("b");
    c = task("c");
    assert not wait_for("b", "a", 0, "");
    assert not wait_for("c", "b", 2, "dries");
    try {
        wait_for("a", "c", 0, "");
        assert False, "the loop was not refused";
    } except PlanError as err {
        assert "a -> c -> b -> a" in str(err), str(err);
    }
    assert [x.name for x in [a ->:WaitsFor:->]] == [];
    try {
        wait_for("a", "a", 0, "");
        assert False, "waiting on itself was not refused";
    } except PlanError as err {
        assert "a -> a" in str(err), str(err);
    }
    assert find_loops() == [];
}

test "saying a wait again changes its gap instead of adding an edge" {
    a = task("a");
    b = task("b");
    wait_for("b", "a", 1, "");
    assert wait_for("b", "a", 3, "cure");
    links = [edge b ->:WaitsFor:->];
    assert len(links) == 1 and links[0].gap == 3 and links[0].reason == "cure";
}

test "walks end on a plan that already has loops" {
    a = task("a");
    b = task("b");
    c = task("c");
    m = root ++> Milestone(name="m");
    needs(a, b);
    needs(b, c);
    needs(c, a);
    needs(m, c);
    assert sorted(names_steps(reach(a, True))) == [("b", 1), ("c", 2)];
    assert sorted(names_steps(reach(a, False))) == [("b", 2), ("c", 1), ("m", 2)];
    assert not is_done(m);
    assert ready_items() == [];
    assert in_loop(a) and not in_loop(m);
    hit = nearest_unowned(m);
    assert hit is not None and hit.item.name == "c";
}

test "find_loops names each loop once, a self-wait too" {
    a = task("a");
    b = task("b");
    c = task("c");
    d = task("d");
    s = task("s");
    needs(a, b);
    needs(b, a);
    needs(c, d);
    needs(d, c);
    needs(c, a);
    needs(s, s);
    loops = [loop_text(loop) for loop in find_loops()];
    assert loops == ["a -> b -> a", "c -> d -> c", "s -> s"], str(loops);
}

test "a loop through a milestone is found, and deciding if it is done ends" {
    a = task("a");
    m = root ++> Milestone(name="m");
    needs(a, m);
    needs(m, a);
    a.done = True;
    assert [loop_text(loop) for loop in find_loops()] == ["a -> m -> a"];
    assert is_done(m);
}
