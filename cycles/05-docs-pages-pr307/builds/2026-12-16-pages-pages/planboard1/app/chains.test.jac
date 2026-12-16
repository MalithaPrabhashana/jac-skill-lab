def names(chain: list[tuple[Item, int]]) -> list[tuple[str, int]] {
    return [(it.name, steps) for (it, steps) in chain];
}

def diamond -> dict[str, Item] {
    new_plan("p", "2027-01-04");
    made: dict[str, Item] = {};
    for name in ["spec", "design", "build", "test"] {
        made[name] = make_item("task", name, 1);
    }
    made["release"] = make_item("milestone", "release", None);
    add_wait(made["design"], made["spec"], 0, "");
    add_wait(made["build"], made["design"], 0, "");
    add_wait(made["test"], made["design"], 0, "");
    add_wait(made["build"], made["spec"], 0, "");
    add_wait(made["release"], made["build"], 0, "");
    add_wait(made["release"], made["test"], 0, "");
    return made;
}

test "blocked-by lists everything behind an item once, nearest first" {
    made = diamond();
    got = names(blocked_by(made["release"]));
    assert got == [("build", 1), ("test", 1), ("design", 2), ("spec", 2)], f"{got}";
    assert names(blocked_by(made["spec"])) == [];
}

test "impact lists everything ahead of an item once, nearest first" {
    made = diamond();
    got = names(impact(made["spec"]));
    assert got == [("design", 1), ("build", 1), ("test", 2), ("release", 2)], f"{got}";
    assert names(impact(made["release"])) == [];
}

test "ready names the open items whose waits are all done" {
    made = diamond();
    assert [it.name for it in ready()] == ["spec"];
    made["spec"].done = True;
    assert [it.name for it in ready()] == ["design"];
    made["design"].done = True;
    assert [it.name for it in ready()] == ["build", "test"];
    made["build"].done = True;
    made["test"].done = True;
    assert [it.name for it in ready()] == [];
}

test "unowned stops at the nearest open item with no owner" {
    made = diamond();
    ann = root ++> Person(name="ann");
    assign(made["build"], ann, LEAD);
    found = unowned(made["release"]);
    assert found is not None and found[0].name == "test" and found[1] == 1;
    assign(made["test"], ann, LEAD);
    found = unowned(made["release"]);
    assert found is not None and found[0].name == "design" and found[1] == 2;
    made["design"].done = True;
    found = unowned(made["release"]);
    assert found is not None and found[0].name == "spec";
    assign(made["spec"], ann, LEAD);
    assert unowned(made["release"]) is None;
}

test "unowned passes through milestones and counts an approver as owner" {
    new_plan("p", "2027-01-04");
    top = make_item("task", "top", 1);
    gate = make_item("milestone", "gate", None);
    ok = make_item("approval", "ok", None);
    base = make_item("task", "base", 1);
    add_wait(top, gate, 0, "");
    add_wait(gate, ok, 0, "");
    add_wait(ok, base, 0, "");
    assign(ok, root ++> Person(name="cy"), None);
    found = unowned(top);
    assert found is not None and found[0].name == "base" and found[1] == 3;
}

test "chain questions end on a loop and list nothing twice" {
    new_plan("p", "2027-01-04");
    a = make_item("task", "a", 1);
    b = make_item("task", "b", 1);
    c = make_item("task", "c", 1);
    a +>:Waits:+> b;
    b +>:Waits:+> c;
    c +>:Waits:+> a;
    assert names(blocked_by(a)) == [("b", 1), ("c", 2)];
    assert names(impact(a)) == [("c", 1), ("b", 2)];
    assert ready() == [];
    found = unowned(a);
    assert found is not None and found[0].name == "b";
}

test "a wait that closes a loop is found, and named" {
    made = diamond();
    assert loop_if_waits(made["build"], made["test"]) == [];
    loop = loop_if_waits(made["spec"], made["release"]);
    assert loop_text(loop) == "spec -> release -> build -> spec", loop_text(loop);
    assert loop_text(loop_if_waits(made["spec"], made["spec"])) == "spec -> spec";
    assert loops() == [];
}

test "every loop in a plan is found once" {
    new_plan("p", "2027-01-04");
    made: dict[str, Item] = {};
    for name in ["a", "b", "c", "d", "e", "f"] {
        made[name] = make_item("task", name, 1);
    }
    made["a"] +>:Waits:+> made["b"];
    made["b"] +>:Waits:+> made["c"];
    made["c"] +>:Waits:+> made["a"];
    made["c"] +>:Waits:+> made["d"];
    made["e"] +>:Waits:+> made["e"];
    made["f"] +>:Waits:+> made["a"];
    found = sorted([loop_text(x) for x in loops()]);
    assert found == ["a -> b -> c -> a", "e -> e"], f"{found}";
}
