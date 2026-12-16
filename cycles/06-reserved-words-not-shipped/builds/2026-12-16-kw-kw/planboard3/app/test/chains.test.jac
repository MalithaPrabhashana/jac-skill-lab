glob DIAMOND: dict[str, any] = {
    "project": "Apollo",
    "start": "2027-01-04",
    "holidays": ["2027-01-18"],
    "people": ["ann", "bob", "cy"],
    "teams": [],
    "items": [
        {"name": "spec", "kind": "task", "estimate": 2, "lead": "ann", "waits_for": []},
        {"name": "design", "kind": "task", "estimate": 3, "waits_for": [{"item": "spec"}]},
        {
            "name": "frontend",
            "kind": "task",
            "estimate": 4,
            "lead": "bob",
            "waits_for": [{"item": "design"}],
        },
        {
            "name": "backend",
            "kind": "task",
            "estimate": 6,
            "waits_for": [{"item": "design", "gap": 1}, {"item": "spec"}],
        },
        {
            "name": "integrate",
            "kind": "task",
            "estimate": 2,
            "lead": "ann",
            "waits_for": [{"item": "frontend"}, {"item": "backend"}],
        },
        {
            "name": "signoff",
            "kind": "approval",
            "approver": "cy",
            "waits_for": [{"item": "integrate"}],
        },
        {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff"}]},
    ],
};

test "blocked-by lists everything upstream, nearest first, each once" {
    build(DIAMOND);
    got = [(r.item.name, r.steps) for r in blocked_by(find_item("launch"))];
    assert got == [
        ("signoff", 1),
        ("integrate", 2),
        ("frontend", 3),
        ("backend", 3),
        ("design", 4),
        ("spec", 4),
    ], f"got {got}";
}

test "blocked-by of an item that waits for nothing is empty" {
    build(DIAMOND);
    assert blocked_by(find_item("spec")) == [];
}

test "impact lists everything downstream, each once at its shortest distance" {
    build(DIAMOND);
    got = [(r.item.name, r.steps) for r in impact_of(find_item("spec"))];
    assert got == [
        ("design", 1),
        ("backend", 1),
        ("frontend", 2),
        ("integrate", 2),
        ("signoff", 3),
        ("launch", 4),
    ], f"got {got}";
    assert impact_of(find_item("launch")) == [];
}

test "many paths between two items never list an item twice" {
    rows: list[dict[str, any]] = [];
    for i in range(30) {
        waits: list[dict[str, any]] = [{"item": f"t{j}"} for j in range(i)];
        rows.append({"name": f"t{i}", "kind": "task", "estimate": 1, "waits_for": waits});
    }
    build({"project": "Wide", "start": "2027-01-04", "items": rows});
    up = blocked_by(find_item("t29"));
    assert len(up) == 29;
    assert len({r.item.name for r in up}) == 29;
    assert all([r.steps == 1 for r in up]);
    down = impact_of(find_item("t0"));
    assert len(down) == 29;
    assert len({r.item.name for r in down}) == 29;
}

test "ready lists open tasks and approvals whose waits are all done" {
    build(DIAMOND);
    assert [it.name for it in ready_items()] == ["spec"];
    find_item("spec").done = True;
    assert [it.name for it in ready_items()] == ["design"];
    for called in ["design", "frontend", "backend", "integrate"] {
        find_item(called).done = True;
    }
    assert [it.name for it in ready_items()] == ["signoff"];
    find_item("signoff").done = True;
    assert ready_items() == [];
    assert is_done(find_item("launch"));
}

test "unowned finds the nearest open item with no lead and stops there" {
    build(DIAMOND);
    found = nearest_unowned(find_item("launch"));
    assert found is not None;
    assert (found.item.name, found.steps) == ("backend", 3);
    find_person("bob") +>:Leads:+> find_item("backend");
    found = nearest_unowned(find_item("launch"));
    assert found is not None and found.item.name == "design" and found.steps == 4;
    find_item("design").done = True;
    assert nearest_unowned(find_item("launch")) is None;
}

test "unowned skips milestones and approvals, which have no lead" {
    build(DIAMOND);
    found = nearest_unowned(find_item("integrate"));
    assert found is not None and found.item.name == "backend";
    assert nearest_unowned(find_item("spec")) is None;
}

test "a wait that would close a loop is found, at any distance" {
    build(DIAMOND);
    lp = loop_through(find_item("spec"), find_item("launch"));
    assert [it.name for it in lp] == ["spec", "launch", "signoff", "integrate", "backend", "spec"];
    assert loop_text(lp) == "spec -> launch -> signoff -> integrate -> backend -> spec";
    assert loop_through(find_item("launch"), find_item("spec")) == [];
    assert [it.name for it in loop_through(find_item("design"), find_item("backend"))] == [
        "design",
        "backend",
        "design",
    ];
}

test "the chain questions finish on a plan with a loop" {
    build(DIAMOND);
    find_item("spec") +>:Waits:+> find_item("integrate");
    up = blocked_by(find_item("launch"));
    assert len(up) == 6 and len({r.item.name for r in up}) == 6;
    down = impact_of(find_item("backend"));
    assert {r.item.name for r in down} == {
        "integrate",
        "signoff",
        "launch",
        "spec",
        "design",
        "frontend",
    };
    assert ready_items() == [];
    found = nearest_unowned(find_item("spec"));
    assert found is not None and found.item.name == "backend";
    loops = find_loops();
    assert [loop_text(lp) for lp in loops] == ["spec -> integrate -> backend -> spec"];
}

test "milestones that wait on each other are not done and do not hang" {
    build({
        "project": "Odd",
        "start": "2027-01-04",
        "items": [
            {"name": "p", "kind": "milestone", "waits_for": [{"item": "q"}]},
            {"name": "q", "kind": "milestone", "waits_for": [{"item": "p"}]},
            {"name": "r", "kind": "milestone", "waits_for": [{"item": "r"}]},
        ],
    });
    assert not is_done(find_item("p"));
    assert not is_done(find_item("r"));
    assert [loop_text(lp) for lp in find_loops()] == ["p -> q -> p", "r -> r"];
}

test "a plan with no loop has none" {
    build(DIAMOND);
    assert find_loops() == [];
}
