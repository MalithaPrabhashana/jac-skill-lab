import json;

def web_plan {
    new_plan("Web", "2026-01-05", "web.json");
    for p in ["ann", "bob", "cy"] {
        add_person(p);
    }
    add_task("spec", 2);
    add_task("design", 3);
    add_task("api", 5);
    add_task("ui", 4);
    add_task("integ", 2);
    add_task("docs", 2);
    add_approval("review", "cy");
    add_milestone("launch");
    add_wait("design", "spec", 0, "");
    add_wait("api", "design", 0, "");
    add_wait("ui", "design", 1, "");
    add_wait("integ", "api", 0, "");
    add_wait("integ", "ui", 0, "");
    add_wait("review", "integ", 0, "");
    add_wait("docs", "spec", 0, "");
    add_wait("launch", "review", 0, "");
    add_wait("launch", "docs", 0, "");
    assign("ann", "design", "lead");
    assign("ann", "api", "lead");
    assign("bob", "integ", "lead");
    assign("cy", "docs", "lead");
    set_done("spec", True);
}

def loopy_plan {
    plan_items = [
        {"name": "a", "kind": "task", "estimate": 2, "waits_for": [{"item": "c"}]},
        {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
        {"name": "c", "kind": "task", "estimate": 3, "waits_for": [{"item": "b"}]},
        {"name": "d", "kind": "task", "estimate": 1, "waits_for": [{"item": "d"}]},
        {"name": "m1", "kind": "milestone", "waits_for": [{"item": "m2"}]},
        {"name": "m2", "kind": "milestone", "waits_for": [{"item": "m1"}]},
        {"name": "ok", "kind": "task", "estimate": 2, "waits_for": [{"item": "b"}, {"item": "a"}]},
    ];
    parse_text(
        json.dumps({"project": "Loops", "start": "2026-01-05", "items": plan_items}), "loops.json"
    );
}

def pairs(found: list[Link]) -> list[tuple[str, int]] {
    return [(l.item.name, l.steps) for l in found];
}

test "blocked-by lists everything back, nearest first, each once with its distance" {
    web_plan();
    got = pairs(blocked_by(find_item("launch")));
    assert got == [
        ("docs", 1),
        ("review", 1),
        ("integ", 2),
        ("spec", 2),
        ("api", 3),
        ("ui", 3),
        ("design", 4),
    ], f"got {got}";
}

test "an item reached by many paths is listed once" {
    web_plan();
    names = [l.item.name for l in blocked_by(find_item("integ"))];
    assert names == ["api", "ui", "design", "spec"], f"got {names}";
    assert len(names) == len(set(names));
}

test "impact lists everything forward, however far" {
    web_plan();
    got = pairs(impact(find_item("design")));
    assert got == [("api", 1), ("ui", 1), ("integ", 2), ("review", 3), ("launch", 4)], f"got {got}";
    assert pairs(impact(find_item("launch"))) == [];
    spec_impact = [l.item.name for l in impact(find_item("spec"))];
    assert sorted(spec_impact)
        == sorted(["design", "docs", "api", "ui", "integ", "review", "launch"]);
}

test "an item with nothing before it is blocked by nothing" {
    web_plan();
    assert blocked_by(find_item("spec")) == [];
}

test "ready lists the open items whose waits are all done" {
    web_plan();
    assert [i.name for i in ready_items()] == ["design", "docs"];
    set_done("design", True);
    assert [i.name for i in ready_items()] == ["api", "ui", "docs"];
}

test "a milestone is done once everything it waits for is done" {
    web_plan();
    launch = find_item("launch");
    assert not is_done(launch);
    for n in ["design", "api", "ui", "integ", "review", "docs"] {
        set_done(n, True);
    }
    assert is_done(launch);
    assert [i.name for i in ready_items()] == [];
}

test "unowned stops at the nearest open item with no owner" {
    web_plan();
    hit = first_unowned(find_item("launch"));
    assert hit is not None and hit.name == "ui", f"got {hit}";
    assign("bob", "ui", "lead");
    assert first_unowned(find_item("launch")) is None;
}

test "unowned skips done items and passes through milestones" {
    web_plan();
    add_task("after", 1);
    add_wait("after", "launch", 0, "");
    hit = first_unowned(find_item("after"));
    assert hit is not None and hit.name == "ui";
    set_done("ui", True);
    assert first_unowned(find_item("after")) is None;
}

test "a wait that would close a loop is refused and the loop is named" {
    web_plan();
    try {
        add_wait("spec", "launch", 0, "");
        assert False, "the loop was accepted";
    } except PlanError as e {
        msg = str(e);
        assert "loop" in msg;
        assert "spec -> launch -> " in msg and msg.endswith(" -> spec"), msg;
    }
    assert find_item("launch") not in [find_item("spec") ->:Waits:->];
}

test "a two-item loop and a self-wait are refused" {
    web_plan();
    try {
        add_wait("design", "api", 0, "");
        assert False, "the loop was accepted";
    } except PlanError as e {
        assert "design -> api -> design" in str(e), str(e);
    }
    try {
        add_wait("api", "api", 0, "");
        assert False, "the self-wait was accepted";
    } except PlanError as e {
        assert "api -> api" in str(e), str(e);
    }
}

test "a plan with no loop has none" {
    web_plan();
    assert find_loops() == [];
}

test "every loop of a hand-edited plan is found and named" {
    loopy_plan();
    loops = [loop_text(l) for l in find_loops()];
    assert loops == ["d -> d", "a -> c -> b -> a", "m1 -> m2 -> m1"], f"got {loops}";
}

test "chain questions finish on a plan with loops, listing each item once" {
    loopy_plan();
    assert pairs(blocked_by(find_item("ok"))) == [("a", 1), ("b", 1), ("c", 2)];
    assert pairs(blocked_by(find_item("a"))) == [("c", 1), ("b", 2)];
    assert pairs(impact(find_item("a"))) == [("b", 1), ("ok", 1), ("c", 2)];
    assert pairs(blocked_by(find_item("d"))) == [];
    hit = first_unowned(find_item("ok"));
    assert hit is not None and hit.name == "a";
    assert not is_done(find_item("m1"));
    assert [i.name for i in ready_items()] == [];
}
