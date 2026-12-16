glob house: list[str] = [
    "Dig 3 lead",
    "Pour 1 < Dig",
    "Walls 5 lead < Pour+2",
    "Wiring 2 < Pour",
    "Shell milestone < Walls Wiring",
    "Inspect approval < Shell Dig",
    "Garden 4",
];

test "blocked-by goes all the way back, nearest first, each item once" {
    plan = sketch(house);
    assert steps(blocked_by(plan.item("Inspect"))) == [
        ("Shell", 1),
        ("Dig", 1),
        ("Walls", 2),
        ("Wiring", 2),
        ("Pour", 3),
    ];
    assert blocked_by(plan.item("Dig")) == [];
}

test "blocked-by leaves out what is done and what only that waits for" {
    plan = sketch(house);
    finish_items(plan, "Walls", "Dig");
    assert steps(blocked_by(plan.item("Inspect"))) == [("Shell", 1), ("Wiring", 2), ("Pour", 3)];
    finish_items(plan, "Wiring");
    assert blocked_by(plan.item("Inspect")) == [];
}

test "impact goes all the way forward, each item once" {
    plan = sketch(house);
    assert steps(impact(plan.item("Dig"))) == [
        ("Pour", 1),
        ("Inspect", 1),
        ("Walls", 2),
        ("Wiring", 2),
        ("Shell", 3),
    ];
    assert impact(plan.item("Garden")) == [];
    finish_items(plan, "Dig");
    assert impact(plan.item("Dig")) == [];
}

test "many paths between two items list nothing twice" {
    lines = ["a0 1", "b0 1"];
    for n in range(1, 40) {
        lines += [f"a{n} 1 < a{n - 1} b{n - 1}", f"b{n} 1 < a{n - 1} b{n - 1}"];
    }
    plan = sketch(lines);
    back = blocked_by(plan.item("a39"));
    assert len(back) == 78 and len({step.item.name for step in back}) == 78;
    assert back[-1].away == 39;
    assert len(impact(plan.item("a0"))) == 78;
}

test "ready lists open items with nothing open before them" {
    plan = sketch(house);
    assert names(ready(plan)) == ["Dig", "Garden"];
    finish_items(plan, "Dig", "Pour");
    assert names(ready(plan)) == ["Walls", "Wiring", "Garden"];
    finish_items(plan, "Walls", "Wiring");
    assert plan.item("Shell").done;
    assert names(ready(plan)) == ["Inspect", "Garden"];
}

test "a milestone is done when what it waits for is, through other milestones" {
    plan = sketch(["A 1", "M milestone < N", "N milestone < A", "Start milestone"]);
    assert plan.item("Start").done and not plan.item("M").done;
    finish_items(plan, "A");
    assert plan.item("M").done and plan.item("N").done;
}

test "unowned stops at the nearest open task with no lead" {
    plan = sketch(house);
    found = unowned(plan.item("Inspect"));
    assert found is not None and (found.item.name, found.away) == ("Wiring", 2);
    finish_items(plan, "Wiring");
    found = unowned(plan.item("Inspect"));
    assert found is not None and (found.item.name, found.away) == ("Pour", 3);
    finish_items(plan, "Pour");
    assert unowned(plan.item("Inspect")) is None;
    assert unowned(plan.item("Garden")) is None;
}

test "a wait that closes a loop is found at any distance" {
    plan = sketch(["A 1", "B 1 < A", "C 1 < B", "D 1 < C"]);
    (a, b, d) = (plan.item("A"), plan.item("B"), plan.item("D"));
    assert names(loop_through(a, d)) == ["A", "D", "C", "B"];
    assert loop_text(loop_through(a, b)) == '"A" waits for "B", which waits for "A"';
    assert loop_text(loop_through(a, a)) == '"A" waits for "A"';
    assert loop_through(d, a) == [];
}

test "chain questions end on a loop" {
    plan = sketch(["A 1 lead < C", "B 1 lead < A", "C 1 lead < B", "D 1 < C"]);
    assert steps((plan.item("A") spawn BlockedBy()).found) == [("C", 1), ("B", 2)];
    assert steps((plan.item("A") spawn Impact()).found) == [("B", 1), ("C", 2), ("D", 3)];
    assert (plan.item("D") spawn Unowned()).nearest is None;
    assert ready(plan) == [] and in_order(plan) == [];
}

test "every separate loop is found, and what is only near one is not" {
    plan = sketch([
        "A 1 < B C",
        "B 1 < D",
        "C 1 < D",
        "D 1 < A",
        "E 1 < D F",
        "F 1 < F",
        "G 1 < E",
        "H 1",
    ]);
    assert [names(loop) for loop in find_loops(plan, 50)] == [
        ["A", "B", "D"],
        ["A", "C", "D"],
        ["F"],
    ];
    assert len(find_loops(plan, 2)) == 2;
    assert find_loops(sketch(house), 50) == [];
}

test "a plan tangled in loops is answered quickly" {
    lines: list[str] = [];
    for layer in range(20) {
        before = " ".join([f"i{(layer - 1) % 20}_{n}" for n in range(15)]);
        lines += [f"i{layer}_{n} 1 < {before}" for n in range(15)];
    }
    assert len(find_loops(sketch(lines), 50)) == 50;
}
