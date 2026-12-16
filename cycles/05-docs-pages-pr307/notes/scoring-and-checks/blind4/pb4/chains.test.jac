test "blocked-by lists everything behind an item, nearest first, each once" {
    plan = new_plan("Diamond", "2027-01-04");
    for n in ["a", "b", "c", "d", "e"] {
        add_task(plan, n, 2);
    }
    add_wait(plan, "b", "a", 0, "");
    add_wait(plan, "c", "a", 0, "");
    add_wait(plan, "d", "b", 0, "");
    add_wait(plan, "d", "c", 0, "");
    add_wait(plan, "e", "d", 0, "");
    add_wait(plan, "e", "a", 0, "");
    got = [(s.item.name, s.steps) for s in blocked_by(find_item(plan, "e"))];
    assert got == [("d", 1), ("a", 1), ("b", 2), ("c", 2)], f"got {got}";
    assert blocked_by(find_item(plan, "a")) == [];
}

test "impact lists everything that moves, however far forward, each once" {
    plan = new_plan("Diamond", "2027-01-04");
    for n in ["a", "b", "c", "d"] {
        add_task(plan, n, 1);
    }
    add_milestone(plan, "m");
    add_wait(plan, "b", "a", 0, "");
    add_wait(plan, "c", "a", 0, "");
    add_wait(plan, "d", "b", 0, "");
    add_wait(plan, "d", "c", 0, "");
    add_wait(plan, "m", "d", 0, "");
    got = [(s.item.name, s.steps) for s in impact(find_item(plan, "a"))];
    assert got == [("b", 1), ("c", 1), ("d", 2), ("m", 3)], f"got {got}";
    assert impact(find_item(plan, "m")) == [];
}

test "ready is the open items whose waits are all done" {
    plan = new_plan("Ready", "2027-01-04");
    add_task(plan, "a", 1);
    add_task(plan, "b", 1);
    add_task(plan, "c", 1);
    add_milestone(plan, "m");
    add_wait(plan, "b", "a", 0, "");
    add_wait(plan, "m", "a", 0, "");
    add_wait(plan, "c", "m", 0, "");
    assert [i.name for i in ready(plan)] == ["a"];
    mark_done(plan, "a");
    assert is_done(find_item(plan, "m"));
    assert [i.name for i in ready(plan)] == ["b", "c"];
}

test "unowned finds the nearest open item with no lead, past milestones and done items" {
    plan = new_plan("Owners", "2027-01-04");
    add_person(plan, "ann");
    add_task(plan, "far", 1);
    add_task(plan, "done_one", 1);
    add_task(plan, "led", 1);
    add_milestone(plan, "gate");
    add_task(plan, "near", 1);
    add_task(plan, "top", 1);
    add_wait(plan, "top", "gate", 0, "");
    add_wait(plan, "top", "led", 0, "");
    add_wait(plan, "gate", "done_one", 0, "");
    add_wait(plan, "gate", "near", 0, "");
    add_wait(plan, "near", "far", 0, "");
    assign(plan, "led", "ann", "lead");
    mark_done(plan, "done_one");
    found = nearest_unowned(find_item(plan, "top"));
    assert found is not None and found.item.name == "near" and found.steps == 2;
    assign(plan, "near", "ann", "lead");
    found = nearest_unowned(find_item(plan, "top"));
    assert found is not None and found.item.name == "far" and found.steps == 3;
    assign(plan, "far", "ann", "helper");
    found = nearest_unowned(find_item(plan, "top"));
    assert found is not None and found.item.name == "far";
}

test "unowned is None when everything behind has a lead or an approver" {
    plan = new_plan("Owners", "2027-01-04");
    add_person(plan, "ann");
    add_task(plan, "a", 1);
    add_approval(plan, "ok", "ann");
    add_task(plan, "b", 1);
    add_wait(plan, "b", "a", 0, "");
    add_wait(plan, "b", "ok", 0, "");
    assign(plan, "a", "ann", "lead");
    assert nearest_unowned(find_item(plan, "b")) is None;
    assert nearest_unowned(find_item(plan, "a")) is None;
}

test "a wait that would close a loop is refused and the loop named" {
    plan = new_plan("Loops", "2027-01-04");
    add_task(plan, "a", 1);
    add_task(plan, "b", 1);
    add_task(plan, "c", 1);
    wait_for(plan, "b", "a", 0, "");
    wait_for(plan, "c", "b", 0, "");
    try {
        wait_for(plan, "a", "c", 0, "");
        assert False, "the loop was accepted";
    } except PlanError as e {
        assert "a -> c -> b -> a" in str(e), str(e);
    }
    try {
        wait_for(plan, "a", "a", 0, "");
        assert False, "a self-wait was accepted";
    } except PlanError as e {
        assert "a -> a" in str(e), str(e);
    }
    assert prereqs(find_item(plan, "a")) == [];
    assert find_loops(plan) == [];
}

test "every chain question ends on a plan file that has loops" {
    raw: dict[str, any] = {
        "project": "Looped",
        "start": "2027-01-04",
        "people": [],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "c"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
            {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
            {"name": "m", "kind": "milestone", "waits_for": [{"item": "m"}, {"item": "n"}]},
            {"name": "n", "kind": "milestone", "waits_for": [{"item": "m"}]},
            {"name": "d", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
        ],
    };
    plan = build_plan(raw);
    a = find_item(plan, "a");
    assert [s.item.name for s in blocked_by(a)] == ["c", "b"];
    assert [s.item.name for s in impact(a)] == ["b", "d", "c"];
    assert ready(plan) == [];
    assert not is_done(find_item(plan, "m"));
    found = nearest_unowned(find_item(plan, "d"));
    assert found is not None and found.item.name == "a";
    loops = [loop_text(l) for l in find_loops(plan)];
    assert loops == ["a -> c -> b -> a", "m -> m"], f"got {loops}";
}
