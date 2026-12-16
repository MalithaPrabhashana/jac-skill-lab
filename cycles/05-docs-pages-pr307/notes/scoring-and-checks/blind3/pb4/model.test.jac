glob SMALL: dict[str, any] = {
    "project": "small",
    "start": "2027-01-04",
    "holidays": ["2027-01-06"],
    "people": ["ann", "bo", "cy"],
    "teams": {"eng": ["ann", "bo"], "ops": ["ann"]},
    "items": [
        {
            "name": "build",
            "kind": "task",
            "estimate": 3,
            "lead": "ann",
            "helpers": ["bo"],
            "done": False,
            "waits": [],
        },
        {
            "name": "sign",
            "kind": "approval",
            "approver": "cy",
            "done": False,
            "waits": [{"on": "build", "gap": 2, "reason": "settle"}],
        },
        {"name": "ship", "kind": "milestone", "waits": [{"on": "sign"}]},
    ],
};

glob BROKEN: dict[str, any] = {
    "project": "broken",
    "start": "2027-01-04",
    "people": ["ann"],
    "items": [
        {"name": "a", "kind": "approval", "estimate": 2, "waits": []},
        {"name": "m", "kind": "milestone", "lead": "ann", "waits": [{"on": "ghost"}]},
        {"name": "t", "kind": "task", "estimate": 1, "lead": "zed", "waits": []},
    ],
};

test "a plan reads and writes back the same" {
    plan = Plan.from_data(SMALL);
    assert plan.problems == [], f"{plan.problems}";
    again = Plan.from_data(plan.to_data());
    assert again.to_data() == plan.to_data();
    assert plan.to_data()["items"][1]["waits"] == [{"on": "build", "gap": 2, "reason": "settle"}];
}

test "people, teams and roles" {
    plan = Plan.from_data(SMALL);
    ann = plan.need_person("ann");
    assert [t.name for t in plan.teams_of(ann)] == ["eng", "ops"];
    assert [p.name for p in plan.members(plan.need_team("eng"))] == ["ann", "bo"];
    build = plan.need_item("build");
    assert plan.role_of(ann, build) == "lead";
    assert plan.role_of(plan.need_person("bo"), build) == "helper";
    lead = plan.lead(plan.need_item("sign"));
    assert lead is not None and lead.name == "cy";
}

test "a task has one lead at most, and only tasks take people" {
    plan = Plan.from_data(SMALL);
    try {
        plan.assign(plan.need_person("cy"), plan.need_item("build"), "lead");
        assert False, "a second lead";
    } except PlanError {}
    plan.assign(plan.need_person("cy"), plan.need_item("build"), "helper");
    assert len(plan.helpers(plan.need_item("build"))) == 2;
    try {
        plan.assign(plan.need_person("ann"), plan.need_item("ship"), "helper");
        assert False, "people on a milestone";
    } except PlanError {}
}

test "a milestone is done when what it waits for is, and never by hand" {
    plan = Plan.from_data(SMALL);
    ship = plan.need_item("ship");
    assert not plan.is_done(ship);
    plan.mark_done(plan.need_item("build"));
    plan.mark_done(plan.need_item("sign"));
    assert plan.is_done(ship);
    try {
        plan.mark_done(ship);
        assert False, "a milestone marked by hand";
    } except PlanError {}
}

test "problems in a hand-edited plan are each reported" {
    found = Plan.from_data(BROKEN).problems;
    text = "\n".join(found);
    assert "approval a has an estimate" in text, text;
    assert "approval a has no approver" in text, text;
    assert "milestone m has people" in text, text;
    assert "'ghost', which is not an item" in text, text;
    assert "'zed' as lead, who is not a person" in text, text;
    assert len(found) == 5, text;
}

test "a strict plan refuses to load with problems" {
    try {
        Plan.from_data(BROKEN).strict();
        assert False, "loaded";
    } except PlanError as e {
        assert "planboard check" in str(e);
    }
}
