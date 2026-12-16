def diamond -> dict[str, Item] {
    new_plan("diamond", "2027-01-04");
    ann = add_person("ann");
    items: dict[str, Item] = {};
    for (name, days) in [("spec", 2), ("frame", 3), ("wiring", 2), ("paint", 1), ("test", 2)] {
        items[name] = add_task(name, days);
    }
    items["qa"] = add_approval("qa", ann);
    items["launch"] = add_milestone("launch");
    add_wait(items["frame"], items["spec"], 0, "");
    add_wait(items["wiring"], items["spec"], 0, "");
    add_wait(items["paint"], items["frame"], 2, "cure");
    add_wait(items["test"], items["wiring"], 0, "");
    add_wait(items["test"], items["paint"], 0, "");
    add_wait(items["qa"], items["test"], 0, "");
    add_wait(items["launch"], items["qa"], 0, "");
    return items;
}

def named(found: list[Reach]) -> list[tuple[str, int]] {
    return [(r.item.name, r.steps) for r in found];
}

test "blocked-by lists every item back, nearest first, once each" {
    items = diamond();
    got = named(blocked_by(items["launch"]));
    assert got == [
        ("qa", 1),
        ("test", 2),
        ("wiring", 3),
        ("paint", 3),
        ("spec", 4),
        ("frame", 4),
    ], f"{got}";
}

test "blocked-by of a first item is empty" {
    items = diamond();
    assert blocked_by(items["spec"]) == [];
}

test "impact lists everything forward once, though spec has two paths to test" {
    items = diamond();
    got = named(impact(items["spec"]));
    names = [n for (n, _) in got];
    assert len(names) == len(set(names));
    assert got == [
        ("frame", 1),
        ("wiring", 1),
        ("paint", 2),
        ("test", 2),
        ("qa", 3),
        ("launch", 4),
    ], f"{got}";
}

test "ready is the open items whose waits are all done" {
    items = diamond();
    assert [it.name for it in ready_items()] == ["spec"];
    mark_done(items["spec"]);
    assert [it.name for it in ready_items()] == ["frame", "wiring"];
}

test "a milestone is done when what it waits for is done" {
    items = diamond();
    for name in ["spec", "frame", "wiring", "paint", "test"] {
        mark_done(items[name]);
    }
    assert not is_done(items["launch"]);
    mark_done(items["qa"]);
    assert is_done(items["launch"]);
    assert ready_items() == [];
}

test "unowned finds the nearest open item with no lead and stops there" {
    items = diamond();
    assign(items["test"], find_person("ann"), "lead");
    found = first_unowned(items["launch"]);
    assert found is not None;
    assert (found.item.name, found.steps) == ("wiring", 3), f"{found.item.name}";
}

test "unowned skips done items, owned items and milestones" {
    items = diamond();
    ann = find_person("ann");
    for name in ["spec", "frame", "wiring", "paint", "test"] {
        assign(items[name], ann, "lead");
    }
    assert first_unowned(items["launch"]) is None;
    m = add_milestone("gate");
    add_wait(items["spec"], m, 0, "");
    t = add_task("permit", 1);
    add_wait(m, t, 0, "");
    found = first_unowned(items["launch"]);
    assert found is not None and found.item.name == "permit";
}

test "chains end on a plan with a loop and list nothing twice" {
    items = diamond();
    add_wait(items["spec"], items["launch"], 0, "");
    back = named(blocked_by(items["test"]));
    names = [n for (n, _) in back];
    assert len(names) == len(set(names));
    assert set(names) == {"spec", "frame", "wiring", "paint", "qa", "launch"};
    fwd = [n for (n, _) in named(impact(items["test"]))];
    assert len(fwd) == len(set(fwd)) and "test" not in fwd;
    assert first_unowned(items["test"]) is not None;
    assert not is_done(items["launch"]);
}

test "a new wait that closes a loop is found, at any distance" {
    items = diamond();
    loop = loop_if_waits(items["spec"], items["launch"]);
    assert [it.name for it in loop][0] == "spec" and [it.name for it in loop][-1] == "spec";
    assert loop_text(loop).startswith("spec waits for launch waits for qa waits for test");
    assert loop_if_waits(items["paint"], items["paint"]) != [];
    assert loop_if_waits(items["launch"], items["spec"]) == [];
    assert loop_if_waits(items["wiring"], items["frame"]) == [];
}

test "find_loops names each loop once, and none in a plan without one" {
    items = diamond();
    assert find_loops() == [];
    add_wait(items["spec"], items["test"], 0, "");
    add_wait(items["qa"], items["qa"], 0, "");
    texts = [loop_text(lp) for lp in find_loops()];
    assert "qa waits for qa" in texts, f"{texts}";
    assert len(texts) == len(set(texts));
    assert any(["spec waits for test" in t for t in texts]), f"{texts}";
}
