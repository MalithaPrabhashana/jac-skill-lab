glob DIAMOND: dict[str, any] = {
    "project": "d",
    "start": "2027-01-04",
    "people": ["ann"],
    "items": [
        {"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
        {"name": "b", "kind": "task", "estimate": 3},
        {"name": "c", "kind": "task", "estimate": 1, "lead": "ann"},
        {"name": "d", "kind": "approval", "approver": "ann"},
        {"name": "m", "kind": "milestone"},
        {"name": "e", "kind": "task", "estimate": 4, "lead": "ann"},
        {"name": "z", "kind": "task", "estimate": 1},
    ],
    "waits": [
        {"item": "b", "on": "a"},
        {"item": "c", "on": "a"},
        {"item": "d", "on": "b"},
        {"item": "d", "on": "c"},
        {"item": "m", "on": "d"},
        {"item": "e", "on": "m"},
        {"item": "e", "on": "a"},
    ],
};

glob LOOPED: dict[str, any] = {
    "project": "l",
    "start": "2027-01-04",
    "items": [
        {"name": "x", "kind": "task", "estimate": 1},
        {"name": "y", "kind": "task", "estimate": 1},
        {"name": "w", "kind": "milestone"},
        {"name": "v", "kind": "milestone"},
        {"name": "u", "kind": "task", "estimate": 1},
    ],
    "waits": [
        {"item": "x", "on": "y"},
        {"item": "y", "on": "w"},
        {"item": "w", "on": "x"},
        {"item": "v", "on": "w"},
        {"item": "u", "on": "u"},
    ],
};

test "blocked-by reaches every item upstream, nearest first, each once" {
    assert build(DIAMOND) == [];
    found = [(s.item.name, s.steps) for s in upstream(item("e"))];
    assert found == [("m", 1), ("a", 1), ("d", 2), ("b", 3), ("c", 3)], f"{found}";
}

test "an item reached by many paths is listed once, at its shortest distance" {
    build(DIAMOND);
    names = [s.item.name for s in upstream(item("d"))];
    assert sorted(names) == ["a", "b", "c"];
    assert len(names) == len(set(names));
    a_steps = [s.steps for s in upstream(item("e")) if s.item.name == "a"];
    assert a_steps == [1];
}

test "impact reaches everything downstream, each once" {
    build(DIAMOND);
    found = {s.item.name: s.steps for s in downstream(item("a"))};
    assert found == {"b": 1, "c": 1, "e": 1, "d": 2, "m": 3}, f"{found}";
    assert len(downstream(item("a"))) == 5;
    assert downstream(item("z")) == [];
}

test "ready lists open items whose waits are all done" {
    build(DIAMOND);
    assert [it.name for it in ready_items()] == ["a", "z"];
    item("a").done = True;
    assert [it.name for it in ready_items()] == ["b", "c", "z"];
}

test "a milestone is done once everything it waits for is done" {
    build(DIAMOND);
    for called in ["a", "b", "c"] {
        item(called).done = True;
    }
    assert not is_done(item("m"));
    assert [it.name for it in ready_items()] == ["d", "z"];
    item("d").done = True;
    assert is_done(item("m"));
    assert [it.name for it in ready_items()] == ["e", "z"];
}

test "unowned finds the nearest open item with no lead and stops there" {
    build(DIAMOND);
    hit = nearest_unowned(item("e"));
    assert hit is not None;
    assert hit.item.name == "b" and hit.steps == 3;
    assert nearest_unowned(item("c")) is None;
    item("b").done = True;
    assert nearest_unowned(item("e")) is None;
}

test "unowned skips milestones and done items" {
    build(DIAMOND);
    assert nearest_unowned(item("m")) is not None;
    assert nearest_unowned(item("m")).item.name == "b";
}

test "a wait that closes a loop is found and named" {
    build(DIAMOND);
    assert loop_if_waits(item("a"), item("e")) == ["a", "e", "a"];
    assert loop_if_waits(item("a"), item("d")) == ["a", "d", "b", "a"];
    assert loop_if_waits(item("a"), item("a")) == ["a", "a"];
    assert loop_if_waits(item("z"), item("e")) == [];
    assert loop_if_waits(item("e"), item("z")) == [];
}

test "every loop in a plan is found, once" {
    build(LOOPED);
    assert find_loops() == [["x", "y", "w", "x"], ["u", "u"]], f"{find_loops()}";
}

test "chains end on a plan with loops" {
    build(LOOPED);
    assert sorted([s.item.name for s in upstream(item("x"))]) == ["w", "y"];
    assert sorted([s.item.name for s in downstream(item("w"))]) == ["v", "x", "y"];
    assert [s.item.name for s in upstream(item("u"))] == [];
    assert ready_items() == [];
    assert not is_done(item("w"));
    hit = nearest_unowned(item("v"));
    assert hit is not None and hit.item.name == "x";
    assert loop_through(item("y")) == ["y", "w", "x", "y"];
    assert loop_through(item("v")) == [];
}
