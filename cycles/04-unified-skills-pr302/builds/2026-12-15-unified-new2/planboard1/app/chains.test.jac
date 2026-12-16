def plan_of(items: list[dict[str, any]], waits: list[list[str]]) -> Plan {
    ws: list[any] = [{"item": w[0], "on": w[1]} for w in waits];
    doc: dict[str, any] = {
        "project": "t",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "items": items,
        "waits": ws,
    };
    loaded = build_plan(doc);
    assert loaded.problems == [], str(loaded.problems);
    return loaded.plan;
}

def task(called: str, lead: str | None = None, done: bool = False) -> dict[str, any] {
    return {"name": called, "kind": "task", "estimate": 1, "lead": lead, "done": done};
}

def tasks(names: str) -> list[dict[str, any]] {
    return [task(n) for n in names.split()];
}

def named(found: list[tuple[Item, int]]) -> list[tuple[str, int]] {
    return [(i.name, n) for (i, n) in found];
}

test "blocked-by lists everything back, nearest first, with steps" {
    plan = plan_of(tasks("a b c d"), [["d", "c"], ["c", "b"], ["b", "a"]]);
    assert named(blocked_by(find_item(plan, "d"))) == [("c", 1), ("b", 2), ("a", 3)];
    assert named(blocked_by(find_item(plan, "a"))) == [];
}

test "blocked-by lists an item once, at its nearest, when many paths lead to it" {
    plan = plan_of(
        tasks("a b c d e"), [["e", "d"], ["e", "a"], ["d", "b"], ["d", "c"], ["b", "a"], ["c", "a"]]
    );
    found = named(blocked_by(find_item(plan, "e")));
    assert found == [("a", 1), ("d", 1), ("b", 2), ("c", 2)], str(found);
}

test "impact lists everything forward that moves, and none twice" {
    plan = plan_of(tasks("a b c d"), [["b", "a"], ["c", "a"], ["d", "b"], ["d", "c"]]);
    assert named(impact(find_item(plan, "a"))) == [("b", 1), ("c", 1), ("d", 2)];
    assert named(impact(find_item(plan, "d"))) == [];
}

test "impact stops at items that are done" {
    plan = plan_of([task("a"), task("b", done=True), task("c")], [["b", "a"], ["c", "b"]]);
    assert named(impact(find_item(plan, "a"))) == [];
}

test "many items waiting on one are each listed once" {
    names = [f"t{n}" for n in range(20)];
    plan = plan_of(tasks("root " + " ".join(names)), [[n, "root"] for n in names]);
    found = named(impact(find_item(plan, "root")));
    assert len(found) == 20;
    assert len({n for (n, _) in found}) == 20;
}

test "ready is the open items whose waits are all done" {
    plan = plan_of(
        [task("a", done=True), task("b"), task("c"), task("d"), {"name": "m", "kind": "milestone"}],
        [["b", "a"], ["c", "b"], ["m", "a"]],
    );
    assert [i.name for i in ready_items(plan)] == ["b", "d"];
}

test "a milestone is done when everything it waits for is done" {
    plan = plan_of(
        [task("a", done=True), task("b"), {"name": "m", "kind": "milestone"}],
        [["m", "a"], ["m", "b"]],
    );
    m = find_item(plan, "m");
    assert not is_done(m);
    b = find_item(plan, "b");
    b.marked = True;
    assert is_done(m);
}

test "unowned finds the nearest open item with no lead and stops there" {
    plan = plan_of(
        [task("a"), task("b", lead="ann"), task("c"), task("d", lead="ann"), task("e", lead="ann")],
        [["e", "d"], ["d", "b"], ["d", "c"], ["b", "a"]],
    );
    hit = nearest_unowned(find_item(plan, "e"));
    assert hit is not None;
    (i, n) = hit;
    assert i.name == "c" and n == 2;
}

test "unowned passes milestones and done items, and counts an approver as owner" {
    plan = plan_of(
        [
            task("a"),
            task("b", done=True),
            {"name": "m", "kind": "milestone"},
            {"name": "ok", "kind": "approval", "approver": "ann"},
            task("e", lead="ann"),
        ],
        [["e", "ok"], ["ok", "m"], ["m", "b"], ["b", "a"]],
    );
    hit = nearest_unowned(find_item(plan, "e"));
    assert hit is not None;
    (i, n) = hit;
    assert i.name == "a" and n == 4;
    assert nearest_unowned(find_item(plan, "a")) is None;
}

test "a wait that would close a loop is found, and the loop named" {
    plan = plan_of(tasks("a b c"), [["b", "a"], ["c", "b"]]);
    a = find_item(plan, "a");
    c = find_item(plan, "c");
    assert loop_text(loop_if_waits(a, c)) == "a -> c -> b -> a";
    assert loop_text(loop_if_waits(a, a)) == "a -> a";
    assert loop_if_waits(c, a) == [];
}

test "loops in a plan are found, each named once" {
    plan = plan_of(
        tasks("a b c d s x"),
        [["a", "b"], ["b", "c"], ["c", "a"], ["s", "s"], ["d", "a"], ["x", "d"]],
    );
    assert [loop_text(lp) for lp in loops_in(plan)] == ["a -> b -> c -> a", "s -> s"];
}

test "chain questions end on a plan that has a loop" {
    plan = plan_of(
        [task("a"), task("b"), task("c"), {"name": "m", "kind": "milestone"}],
        [["a", "b"], ["b", "c"], ["c", "a"], ["m", "a"]],
    );
    assert named(blocked_by(find_item(plan, "m"))) == [("a", 1), ("b", 2), ("c", 3)];
    assert named(blocked_by(find_item(plan, "a"))) == [("b", 1), ("c", 2)];
    assert named(impact(find_item(plan, "a"))) == [("c", 1), ("m", 1), ("b", 2)];
    hit = nearest_unowned(find_item(plan, "m"));
    assert hit is not None and hit[0].name == "a";
    assert not is_done(find_item(plan, "m"));
    assert [i.name for i in ready_items(plan)] == [];
}

test "a milestone in a loop is not done, and asking does not hang" {
    plan = plan_of(
        [{"name": "m", "kind": "milestone"}, {"name": "n", "kind": "milestone"}],
        [["m", "n"], ["n", "m"]],
    );
    assert not is_done(find_item(plan, "m"));
}
