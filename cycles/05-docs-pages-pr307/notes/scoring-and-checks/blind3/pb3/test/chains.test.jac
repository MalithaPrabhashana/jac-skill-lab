def rec(called: str, kind: str, on: list[str]) -> dict[str, any] {
    r: dict[str, any] = {"name": called, "kind": kind, "waits": [{"on": o} for o in on]};
    if kind == "task" {
        r["estimate"] = 1;
    }
    return r;
}

def plan_with(items: list[dict[str, any]]) {
    doc: dict[str, any] = {
        "project": "t",
        "start": "2027-01-04",
        "people": ["ann", "bo"],
        "items": items,
    };
    build_plan(doc);
}

def named(found: list[Step]) -> list[tuple[str, int]] {
    return [(s.item.name, s.steps) for s in found];
}

def diamond {
    plan_with([
        rec("a", "task", []),
        rec("b", "task", ["a"]),
        rec("c", "task", ["a"]),
        rec("d", "task", ["b", "c"]),
        rec("e", "task", ["d", "a"]),
    ]);
}

test "blocked-by lists everything behind an item once, nearest first" {
    diamond();
    assert named(blocked_by(item_named("d"))) == [("b", 1), ("c", 1), ("a", 2)];
    assert named(blocked_by(item_named("e"))) == [("a", 1), ("d", 1), ("b", 2), ("c", 2)];
    assert named(blocked_by(item_named("a"))) == [];
}

test "impact lists everything after an item once, nearest first" {
    diamond();
    assert named(impact(item_named("a"))) == [("b", 1), ("c", 1), ("e", 1), ("d", 2)];
    assert named(impact(item_named("d"))) == [("e", 1)];
    assert named(impact(item_named("e"))) == [];
}

test "many paths and shared items never list an item twice" {
    items = [rec("base", "task", [])];
    for i in range(30) {
        items.append(rec(f"mid{i}", "task", ["base"] + ([f"mid{i - 1}"] if i else [])));
    }
    items.append(rec("top", "task", [f"mid{i}" for i in range(30)]));
    plan_with(items);
    found = blocked_by(item_named("top"));
    names = [s.item.name for s in found];
    assert len(names) == len(set(names)) == 31;
    assert ("base", 2) in named(found);
    assert len(impact(item_named("base"))) == 31;
}

test "chains end on a loop instead of going round it" {
    plan_with([
        rec("a", "task", ["c"]),
        rec("b", "task", ["a"]),
        rec("c", "task", ["b"]),
        rec("x", "task", ["a"]),
    ]);
    assert named(blocked_by(item_named("a"))) == [("c", 1), ("b", 2)];
    assert named(impact(item_named("a"))) == [("b", 1), ("x", 1), ("c", 2)];
    assert first_unowned(item_named("x")) is not None;
    assert ready_items() == [];
}

test "a wait that would close a loop is found and named" {
    plan_with([rec("a", "task", []), rec("b", "task", ["a"]), rec("c", "task", ["b"])]);
    a = item_named("a");
    c = item_named("c");
    assert loop_text(loop_if_waits(a, c)) == "a waits for c waits for b waits for a";
    assert loop_text(loop_if_waits(a, a)) == "a waits for a";
    assert loop_if_waits(c, a) == [];
    assert find_loop() == [];
}

test "find_loop finds a loop in a plan that has one" {
    plan_with([rec("a", "task", ["b"]), rec("b", "task", ["a"]), rec("z", "task", [])]);
    assert sorted([i.name for i in find_loop()]) == ["a", "a", "b"];
}

test "ready is the open items whose waits are all done, milestones counting when theirs are" {
    items = [
        rec("spec", "task", []),
        rec("review", "approval", ["spec"]),
        rec("gate", "milestone", ["spec", "review"]),
        rec("build", "task", ["gate"]),
        rec("docs", "task", ["spec"]),
        rec("free", "task", []),
    ];
    items[0]["done"] = True;
    plan_with(items);
    assert [i.name for i in ready_items()] == ["review", "docs", "free"];
    items[1]["done"] = True;
    plan_with(items);
    assert [i.name for i in ready_items()] == ["build", "docs", "free"];
}

test "unowned stops at the nearest open item with nobody in charge" {
    items = [
        rec("w", "task", []),
        rec("z", "task", ["w"]),
        rec("gate", "milestone", ["z"]),
        rec("ok", "approval", ["gate"]),
        rec("y", "task", ["ok"]),
        rec("top", "task", ["y"]),
    ];
    items[3]["approver"] = "bo";
    items[4]["lead"] = "ann";
    plan_with(items);
    found = first_unowned(item_named("top"));
    assert found is not None and found.item.name == "z" and found.steps == 4;
    items[1]["done"] = True;
    plan_with(items);
    found = first_unowned(item_named("top"));
    assert found is not None and found.item.name == "w" and found.steps == 5;
    items[0]["lead"] = "ann";
    plan_with(items);
    assert first_unowned(item_named("top")) is None;
}

test "an approval with no approver counts as unowned" {
    plan_with([rec("sign", "approval", []), rec("top", "task", ["sign"])]);
    found = first_unowned(item_named("top"));
    assert found is not None and found.item.name == "sign";
}
