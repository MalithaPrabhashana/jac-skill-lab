import json;

def bad_plan -> Loaded {
    plan_items = [
        {
            "name": "a",
            "kind": "task",
            "estimate": 2,
            "lead": "ghost",
            "waits_for": [{"item": "nothere"}],
        },
        {"name": "ap", "kind": "approval", "estimate": 3},
        {"name": "ap2", "kind": "approval", "approver": "ann", "lead": "ann"},
        {"name": "ms", "kind": "milestone", "lead": "ann", "helpers": ["bob"], "done": True},
        {"name": "x", "kind": "widget"},
        {"name": "t0", "kind": "task"},
        {"name": "a", "kind": "task", "estimate": 1},
    ];
    data = {
        "project": "Bad",
        "start": "2026-01-05",
        "people": ["ann", "bob", "ann"],
        "teams": {"eng": ["ann", "zed"]},
        "items": plan_items,
    };
    return parse_text(json.dumps(data), "bad.json");
}

def has_problem(loaded: Loaded, text: str) -> bool {
    return any(text in p for p in loaded.problems);
}

test "a hand-edited plan's problems are each reported" {
    loaded = bad_plan();
    for text in [
        "task 'a' has lead \"ghost\", who is not a person",
        "item 'a' waits for \"nothere\", which is not an item",
        "approval 'ap' has an estimate",
        "approval 'ap' has no approver",
        "approval 'ap2' has a lead or helpers",
        "milestone 'ms' has people (lead)",
        "milestone 'ms' has people (helpers)",
        "milestone 'ms' is marked done",
        "item 'x' has kind \"widget\"",
        "task 't0' has no estimate",
        "item 'a' is listed twice",
        "person 'ann' is listed twice",
        "team 'eng' names \"zed\", who is not a person",
    ] {
        assert has_problem(loaded, text), f"missing: {text}; got {loaded.problems}";
    }
    assert len(loaded.problems) == 13, f"got {loaded.problems}";
}

test "what fits of a bad plan is still loaded" {
    bad_plan();
    assert [i.name for i in items()] == ["a", "ap", "ap2", "ms", "t0"];
    assert [p.name for p in people()] == ["ann", "bob"];
    assert lead_of(find_item("a")) is None;
    assert waits_of(find_item("a")) == [];
}

test "a change is refused on a plan with problems" {
    loaded = bad_plan();
    try {
        require_sound(loaded);
        assert False, "a plan with problems was accepted";
    } except PlanError as e {
        assert "13 problems" in str(e), str(e);
    }
}

test "text that is not a plan is refused" {
    try {
        parse_text("{\"project\": ", "x.json");
        assert False, "broken JSON was accepted";
    } except PlanError as e {
        assert "not valid JSON" in str(e);
    }
    try {
        parse_text("[1, 2]", "x.json");
        assert False, "a list was accepted";
    } except PlanError as e {
        assert "JSON object" in str(e);
    }
}

test "a plan survives being written and read back" {
    loaded = new_plan("Shed", "2026-01-05", "shed.json");
    add_person("ann");
    add_person("bob");
    add_team("eng");
    join_team("ann", "eng");
    add_task("pour", 2);
    add_task("frame", 3);
    add_approval("permit", "bob");
    add_milestone("built");
    assign("ann", "pour", "lead");
    assign("bob", "pour", "helper");
    find_item("frame") +>:Waits(gap=2, reason="needs 2 days to cure"):+> find_item("pour");
    set_done("permit", True);
    add_holiday(loaded.project, "2026-01-06");
    first = plan_data(loaded.project);
    again = parse_text(json.dumps(first), "shed.json");
    assert again.problems == [], f"got {again.problems}";
    assert plan_data(again.project) == first;
    w = waits_of(find_item("frame"))[0];
    assert (wait_target(w).name, w.gap, w.reason) == ("pour", 2, "needs 2 days to cure");
}

test "a task has one lead at most and any number of helpers" {
    new_plan("P", "2026-01-05", "p.json");
    for p in ["ann", "bob", "cy"] {
        add_person(p);
    }
    add_task("t", 1);
    assign("ann", "t", "lead");
    assign("bob", "t", "helper");
    assign("cy", "t", "helper");
    try {
        assign("bob", "t", "lead");
        assert False, "a second lead was accepted";
    } except PlanError as e {
        assert "already has a lead, 'ann'" in str(e);
    }
    assert [h.name for h in helpers_of(find_item("t"))] == ["bob", "cy"];
    unassign("ann", "t");
    assign("bob", "t", "lead");
    assert lead_of(find_item("t")).name == "bob";
    assert [h.name for h in helpers_of(find_item("t"))] == ["cy"];
}

test "approvals and milestones take no assignment" {
    new_plan("P", "2026-01-05", "p.json");
    add_person("ann");
    add_approval("ok", "ann");
    add_milestone("m");
    for target in ["ok", "m"] {
        try {
            assign("ann", target, "lead");
            assert False, f"{target} was assigned";
        } except PlanError {}
    }
}

test "a milestone cannot be marked done by hand" {
    new_plan("P", "2026-01-05", "p.json");
    add_milestone("m");
    try {
        set_done("m", True);
        assert False, "a milestone was marked";
    } except PlanError as e {
        assert "milestone" in str(e);
    }
}

test "names must be new and must exist" {
    new_plan("P", "2026-01-05", "p.json");
    add_person("ann");
    add_task("t", 1);
    for attempt in [
        lambda { add_person("ann"); },
        lambda { add_milestone("t"); },
        lambda { add_approval("ok", "nobody"); },
        lambda { add_task("u", 0); },
        lambda { find_item("nope"); },
        lambda { join_team("ann", "noteam"); },
    ] {
        try {
            attempt();
            assert False, "accepted";
        } except PlanError {}
    }
}
