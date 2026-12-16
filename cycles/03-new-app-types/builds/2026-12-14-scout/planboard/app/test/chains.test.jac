glob diamond: Plan = Plan(path="diamond.json");

glob fan: Plan = Plan(path="fan.json");

with entry {
    for who in ["ann", "bob", "cy"] {
        diamond.add_person(who);
    }
    diamond.add_task("spec", 2);
    diamond.add_task("design", 3);
    diamond.add_task("api", 4);
    diamond.add_task("ui", 2);
    diamond.add_task("build", 5);
    diamond.add_approval("review", "cy");
    diamond.add_milestone("launch");
    diamond.add_wait("design", "spec", 0, "");
    diamond.add_wait("api", "design", 0, "");
    diamond.add_wait("ui", "design", 1, "");
    diamond.add_wait("build", "api", 0, "");
    diamond.add_wait("build", "ui", 0, "");
    diamond.add_wait("review", "build", 0, "");
    diamond.add_wait("launch", "review", 0, "");
    diamond.add_wait("launch", "build", 0, "");
    diamond.assign("spec", "ann", "lead");
    diamond.assign("design", "ann", "lead");
    diamond.assign("api", "bob", "lead");
    diamond.mark_done("spec", True);
    fan.add_task("root0", 1);
    for i in range(6) {
        fan.add_task(f"mid{i}", 1);
        fan.add_wait(f"mid{i}", "root0", 0, "");
        for j in range(i) {
            fan.add_wait(f"mid{i}", f"mid{j}", 0, "");
        }
    }
    fan.add_milestone("end");
    for i in range(6) {
        fan.add_wait("end", f"mid{i}", 0, "");
    }
}

test "blocked-by lists everything back, nearest first, each once" {
    got = [(r.item.name, r.steps) for r in reaches(blocked_by(diamond.item("launch")))];
    assert got == [
        ("review", 1),
        ("build", 1),
        ("api", 2),
        ("ui", 2),
        ("design", 3),
        ("spec", 4),
    ], str(got);
}

test "blocked-by of an item that waits for nothing is empty" {
    assert reaches(blocked_by(diamond.item("spec"))) == [];
}

test "impact lists everything forward, nearest first, each once" {
    got = [(r.item.name, r.steps) for r in reaches(impact(diamond.item("design")))];
    assert got == [("api", 1), ("ui", 1), ("build", 2), ("review", 3), ("launch", 3)], str(got);
    assert reaches(impact(diamond.item("launch"))) == [];
}

test "many paths between two items never list an item twice" {
    up = [r.item.name for r in reaches(blocked_by(fan.item("end")))];
    assert len(up) == len(set(up)) == 7, str(up);
    assert up[-1] == "root0";
    down = reaches(impact(fan.item("root0")));
    names = [r.item.name for r in down];
    assert len(names) == len(set(names)) == 7, str(names);
    assert all([r.steps == 1 for r in down if r.item.name.startswith("mid")]);
    assert [r.steps for r in down if r.item.name == "end"] == [2];
}

test "ready lists open items whose waits are all done" {
    assert [it.name for it in ready(diamond)] == ["design"];
    diamond.mark_done("design", True);
    assert [it.name for it in ready(diamond)] == ["api", "ui"];
}

test "a milestone counts as done once what it waits for is done" {
    for name in ["design", "api", "ui", "build"] {
        diamond.mark_done(name, True);
    }
    assert [it.name for it in ready(diamond)] == ["review"];
    assert not diamond.done_states()["launch"];
    diamond.mark_done("review", True);
    assert diamond.done_states()["launch"];
    assert ready(diamond) == [];
}

test "ready passes through a done milestone" {
    plan = Plan(path="m.json");
    plan.add_task("a", 1);
    plan.add_milestone("m");
    plan.add_task("b", 1);
    plan.add_wait("m", "a", 0, "");
    plan.add_wait("b", "m", 0, "");
    assert [it.name for it in ready(plan)] == ["a"];
    plan.mark_done("a", True);
    assert [it.name for it in ready(plan)] == ["b"];
}

test "unowned finds the nearest open item with no lead and stops there" {
    hit = nearest_unowned(diamond, diamond.item("launch"));
    assert hit is not None and hit.item.name == "build" and hit.steps == 1;
    diamond.assign("build", "bob", "lead");
    hit = nearest_unowned(diamond, diamond.item("launch"));
    assert hit is not None and hit.item.name == "ui" and hit.steps == 2;
}

test "unowned skips done items and items with an owner" {
    diamond.assign("build", "bob", "lead");
    diamond.assign("ui", "cy", "lead");
    assert nearest_unowned(diamond, diamond.item("launch")) is None;
    diamond.unassign("spec", "ann");
    assert nearest_unowned(diamond, diamond.item("launch")) is None;
    diamond.unassign("design", "ann");
    hit = nearest_unowned(diamond, diamond.item("launch"));
    assert hit is not None and hit.item.name == "design" and hit.steps == 3;
}

test "unowned does not report the item it starts from" {
    hit = nearest_unowned(diamond, diamond.item("build"));
    assert hit is not None and hit.item.name == "ui";
}

test "a new wait that would close a loop is named by its shortest way round" {
    assert loop_if_waits(diamond.item("spec"), diamond.item("launch")) == [
        "spec",
        "launch",
        "build",
        "api",
        "design",
        "spec",
    ];
    assert loop_if_waits(diamond.item("api"), diamond.item("api")) == ["api", "api"];
    assert loop_if_waits(diamond.item("launch"), diamond.item("spec")) == [];
    assert loop_if_waits(diamond.item("ui"), diamond.item("api")) == [];
}

test "find_loops names each loop once" {
    assert find_loops(diamond) == [];
    plan = Plan(path="loops.json");
    for name in ["a", "b", "c", "d", "e"] {
        plan.add_task(name, 1);
    }
    plan.add_wait("a", "b", 0, "");
    plan.add_wait("b", "c", 0, "");
    plan.add_wait("c", "a", 0, "");
    plan.add_wait("d", "e", 0, "");
    plan.add_wait("e", "d", 0, "");
    plan.add_wait("e", "e", 0, "");
    plan.add_wait("d", "a", 0, "");
    assert [loop_text(x) for x in find_loops(plan)] == [
        "a -> b -> c -> a",
        "d -> e -> d",
        "e -> e",
    ], str(find_loops(plan));
}

test "chain questions finish on a plan with a loop" {
    plan = Plan(path="loop.json");
    plan.add_task("a", 1);
    plan.add_task("b", 1);
    plan.add_milestone("m");
    plan.add_wait("a", "b", 0, "");
    plan.add_wait("b", "m", 0, "");
    plan.add_wait("m", "a", 0, "");
    up = blocked_by(plan.item("a"));
    assert [r.item.name for r in reaches(up)] == ["b", "m"];
    assert up.loops_back;
    down = impact(plan.item("a"));
    assert [r.item.name for r in reaches(down)] == ["m", "b"];
    assert down.loops_back;
    assert not plan.done_states()["m"];
    assert ready(plan) == [];
    hit = nearest_unowned(plan, plan.item("a"));
    assert hit is not None and hit.item.name == "b";
    assert not blocked_by(diamond.item("launch")).loops_back;
}
