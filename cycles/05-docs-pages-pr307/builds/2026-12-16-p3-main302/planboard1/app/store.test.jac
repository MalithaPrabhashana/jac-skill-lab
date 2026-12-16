test "a good plan loads with no problems and saves back the same" {
    doc: dict[str, any] = {
        "project": "Shed",
        "start": "2027-01-04",
        "holidays": ["2027-01-06"],
        "people": ["ann", "cy"],
        "teams": [{"name": "build", "members": ["ann"]}],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 2,
                "lead": "ann",
                "done": False,
                "waits_for": [],
            },
            {
                "name": "ok",
                "kind": "approval",
                "approver": "cy",
                "done": True,
                "waits_for": [{"item": "a", "gap": 1, "reason": "dry"}],
            },
            {"name": "m", "kind": "milestone", "waits_for": [{"item": "ok"}]},
        ],
    };
    assert build_graph(doc) == [];
    assert plan_doc() == doc;
}

test "a hand-edited plan reports every problem" {
    doc: dict[str, any] = {
        "project": "Bad",
        "start": "2027-01-04",
        "people": ["ann", "bob"],
        "teams": [{"name": "eng", "members": ["ann", "zed"]}],
        "items": [
            {"name": "noapp", "kind": "approval", "estimate": 2},
            {"name": "badapp", "kind": "approval", "approver": "nobody"},
            {"name": "m", "kind": "milestone", "lead": "ann", "helpers": ["bob"]},
            {"name": "t", "kind": "task", "lead": "carl", "waits_for": [{"item": "ghost"}]},
            {"name": "x", "kind": "epic"},
        ],
    };
    problems = build_graph(doc);
    text = "\n".join(problems);
    for part in [
        "'noapp': an approval always takes 1 working day and has no estimate",
        "'noapp': an approval needs exactly one approver",
        "'badapp': its approver 'nobody' is no person",
        "'m': a milestone has nobody assigned, but it has a lead",
        "'m': a milestone has nobody assigned, but it has a helper",
        "'t': a task needs an estimate",
        "'t': its lead 'carl' is no person",
        "'t': it waits for 'ghost', which is no item",
        "member 'zed' is no person",
        "'epic' is no kind of item",
    ] {
        assert part in text, f"missing: {part}\n{text}";
    }
    assert len(problems) == 10, text;
}

test "a loop in a hand-edited plan still loads, for check to name" {
    doc: dict[str, any] = {
        "project": "Loop",
        "start": "2027-01-04",
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
        ],
    };
    assert build_graph(doc) == [];
    assert len(items()) == 2;
}

test "loading again replaces the plan in the graph" {
    doc: dict[str, any] = {"project": "One", "start": "2027-01-04", "people": ["ann"]};
    build_graph(doc);
    build_graph(doc);
    assert len(people()) == 1;
}
