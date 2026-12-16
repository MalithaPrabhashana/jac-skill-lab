def item(called: str) -> Item {
    return root ++> Item(name=called);
}

def chain_names(links: list[Link]) -> list[str] {
    return [f"{l.it.name}:{l.steps}" for l in links];
}

test "blocked-by goes all the way back, nearest first, each once" {
    a = item("a");
    b = item("b");
    c = item("c");
    d = item("d");
    e = item("e");
    add_wait(e, c, 0, "");
    add_wait(e, d, 0, "");
    add_wait(c, b, 0, "");
    add_wait(d, b, 0, "");
    add_wait(b, a, 0, "");
    add_wait(e, a, 0, "");
    assert chain_names(blocked_by(e)) == ["a:1", "c:1", "d:1", "b:2"];
    assert chain_names(blocked_by(a)) == [];
}

test "impact goes all the way forward and never lists an item twice" {
    a = item("a");
    b = item("b");
    c = item("c");
    d = item("d");
    add_wait(b, a, 0, "");
    add_wait(c, a, 0, "");
    add_wait(d, b, 0, "");
    add_wait(d, c, 0, "");
    assert chain_names(impact(a)) == ["b:1", "c:1", "d:2"];
    assert chain_names(impact(d)) == [];
}

test "many items waiting on one item" {
    hub = item("hub");
    for i in range(30) {
        add_wait(item(f"w{i:02d}"), hub, 0, "");
    }
    links = impact(hub);
    assert len(links) == 30;
    assert all([l.steps == 1 for l in links]);
    assert len({l.it.name for l in links}) == 30;
}

test "a wait that closes a loop is refused and the loop named" {
    a = item("a");
    b = item("b");
    c = item("c");
    add_wait(b, a, 0, "");
    add_wait(c, b, 0, "");
    try {
        add_wait(a, c, 0, "");
        assert False, "the loop was let in";
    } except PlanError as e {
        assert "a -> c -> b -> a" in str(e), str(e);
    }
    assert [x.name for x in [a ->:Waits:->]] == [];
}

test "an item cannot wait for itself" {
    a = item("a");
    try {
        add_wait(a, a, 0, "");
        assert False, "a self wait was let in";
    } except PlanError as e {
        assert "a -> a" in str(e), str(e);
    }
}

test "a wait twice, or with a negative gap, is refused" {
    a = item("a");
    b = item("b");
    add_wait(b, a, 2, "cure");
    for gap in [0, -1] {
        try {
            add_wait(b if gap == 0 else a, a if gap == 0 else b, gap, "");
            assert False, "accepted";
        } except PlanError {}
    }
    e = [edge b ->:Waits:->][0];
    assert e.gap == 2 and e.reason == "cure";
}

test "chains end on a plan that already has a loop" {
    a = item("a");
    b = item("b");
    c = item("c");
    a +>:Waits:+> b;
    b +>:Waits:+> c;
    c +>:Waits:+> a;
    assert chain_names(blocked_by(a)) == ["b:1", "c:2"];
    assert chain_names(impact(a)) == ["c:1", "b:2"];
    assert loop_through(a, b) == ["a", "b", "c", "a"];
    assert unowned(a) is not None;
    assert ready_items() == [];
}

test "ready lists the open items whose waits are all done" {
    a = item("a");
    b = item("b");
    c = item("c");
    m = root ++> Milestone(name="m");
    d = item("d");
    add_wait(b, a, 0, "");
    add_wait(m, a, 0, "");
    add_wait(c, m, 0, "");
    add_wait(d, b, 0, "");
    assert [x.name for x in ready_items()] == ["a"];
    a.done = True;
    forget_finished();
    assert [x.name for x in ready_items()] == ["b", "c"];
}

test "unowned stops at the nearest open item with no owner" {
    a = item("a");
    b = item("b");
    m = root ++> Milestone(name="m");
    c = item("c");
    add_wait(c, m, 0, "");
    add_wait(m, b, 0, "");
    add_wait(b, a, 0, "");
    found = unowned(c);
    assert found is not None and found.it.name == "b" and found.steps == 2;
    b.done = True;
    forget_finished();
    found = unowned(c);
    assert found is not None and found.it.name == "a" and found.steps == 3;
    a.done = True;
    forget_finished();
    assert unowned(c) is None;
}
