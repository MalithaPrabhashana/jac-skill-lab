glob DIAMOND: dict[str, any] = {
    "project": "diamond",
    "start": "2027-01-04",
    "people": ["ann"],
    "items": [
        {"name": "a", "kind": "task", "estimate": 1, "lead": "ann", "waits": []},
        {"name": "b", "kind": "task", "estimate": 1, "waits": [{"on": "a"}]},
        {"name": "c", "kind": "task", "estimate": 1, "lead": "ann", "waits": [{"on": "a"}]},
        {
            "name": "d",
            "kind": "task",
            "estimate": 1,
            "lead": "ann",
            "waits": [{"on": "b"}, {"on": "c"}, {"on": "a"}],
        },
        {"name": "e", "kind": "milestone", "waits": [{"on": "d"}]},
        {"name": "f", "kind": "task", "estimate": 1, "waits": [{"on": "e"}, {"on": "d"}]},
    ],
};

glob LOOPED: dict[str, any] = {
    "project": "looped",
    "start": "2027-01-04",
    "items": [
        {"name": "a", "kind": "task", "estimate": 1, "waits": [{"on": "c"}]},
        {"name": "b", "kind": "task", "estimate": 1, "waits": [{"on": "a"}]},
        {"name": "c", "kind": "task", "estimate": 1, "waits": [{"on": "b"}]},
        {"name": "d", "kind": "task", "estimate": 1, "waits": [{"on": "a"}, {"on": "d"}]},
        {"name": "x", "kind": "task", "estimate": 1, "waits": []},
    ],
};

test "blocked-by lists everything behind an item once, nearest first, with steps" {
    plan = Plan.from_data(DIAMOND);
    got = [(s.item.name, s.steps) for s in blocked_by(plan.need_item("f"))];
    assert got == [("d", 1), ("e", 1), ("a", 2), ("b", 2), ("c", 2)], f"got {got}";
}

test "blocked-by of an item that waits for nothing is empty" {
    plan = Plan.from_data(DIAMOND);
    assert blocked_by(plan.need_item("a")) == [];
}

test "impact lists everything ahead of an item once, nearest first" {
    plan = Plan.from_data(DIAMOND);
    got = [(s.item.name, s.steps) for s in impact(plan.need_item("a"))];
    assert got == [("b", 1), ("c", 1), ("d", 1), ("e", 2), ("f", 2)], f"got {got}";
    assert [s.item.name for s in impact(plan.need_item("f"))] == [];
}

test "ready lists open items whose waits are all done" {
    plan = Plan.from_data(DIAMOND);
    assert [i.name for i in ready(plan)] == ["a"];
    plan.mark_done(plan.need_item("a"));
    assert [i.name for i in ready(plan)] == ["b", "c"];
    plan.mark_done(plan.need_item("b"));
    plan.mark_done(plan.need_item("c"));
    plan.mark_done(plan.need_item("d"));
    assert plan.is_done(plan.need_item("e"));
    assert [i.name for i in ready(plan)] == ["f"];
}

test "unowned finds the nearest open task with no lead and stops there" {
    plan = Plan.from_data(DIAMOND);
    hit = unowned(plan, plan.need_item("f"));
    assert hit is not None and hit.name == "b", f"got {hit}";
    plan.mark_done(plan.need_item("b"));
    assert unowned(plan, plan.need_item("f")) is None;
    assert unowned(plan, plan.need_item("b")) is None;
}

test "a wait that would close a loop is named, at any distance" {
    plan = Plan.from_data(DIAMOND);
    assert loop_text(loop_if_waits(plan.need_item("a"), plan.need_item("f"))) == "a -> f -> d -> a";
    assert loop_text(loop_if_waits(plan.need_item("b"), plan.need_item("b"))) == "b -> b";
    assert loop_if_waits(plan.need_item("f"), plan.need_item("a")) == [];
    assert loop_if_waits(plan.need_item("b"), plan.need_item("c")) == [];
}

test "loops finds each loop once, and a wait on itself" {
    plan = Plan.from_data(LOOPED);
    assert [loop_text(c) for c in loops(plan)] == ["a -> c -> b -> a", "d -> d"];
    assert loops(Plan.from_data(DIAMOND)) == [];
}

test "chain questions end on a plan with loops" {
    plan = Plan.from_data(LOOPED);
    assert [s.item.name for s in blocked_by(plan.need_item("d"))] == ["a", "c", "b"];
    assert [s.item.name for s in impact(plan.need_item("a"))] == ["b", "d", "c"];
    assert [i.name for i in ready(plan)] == ["x"];
    hit = unowned(plan, plan.need_item("a"));
    assert hit is not None and hit.name == "c";
    assert loop_text(path_between(plan.need_item("b"), plan.need_item("b"))) == "b -> a -> c -> b";
}
