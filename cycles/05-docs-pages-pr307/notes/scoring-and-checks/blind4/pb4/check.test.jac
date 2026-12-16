test "a well-formed plan has no problems" {
    raw: dict[str, any] = {
        "project": "Fine",
        "start": "2027-01-04",
        "holidays": ["2027-01-06"],
        "people": ["ann", "bo"],
        "teams": [{"name": "eng", "members": ["ann", "bo"]}],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 2,
                "lead": "ann",
                "helpers": ["bo"],
                "done": False,
            },
            {
                "name": "ok",
                "kind": "approval",
                "approver": "bo",
                "done": False,
                "waits_for": [{"item": "a", "gap": 1, "reason": "dry"}],
            },
            {"name": "m", "kind": "milestone", "waits_for": [{"item": "ok"}]},
        ],
    };
    assert raw_problems(raw) == [];
}

test "approvals with no approver or with an estimate are reported" {
    raw: dict[str, any] = {
        "project": "P",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {"name": "x", "kind": "approval"},
            {"name": "y", "kind": "approval", "approver": "ann", "estimate": 2},
        ],
    };
    assert raw_problems(raw) == [
        "approval x has no approver",
        "approval y has an estimate: an approval always takes 1 working day",
    ];
}

test "milestones with people, an estimate or marked done are reported" {
    raw: dict[str, any] = {
        "project": "P",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [{"name": "m", "kind": "milestone", "lead": "ann", "estimate": 1, "done": True}],
    };
    problems = raw_problems(raw);
    assert "milestone m has people on it: a milestone has nobody assigned" in problems;
    assert "milestone m has an estimate: a milestone takes no time" in problems;
    assert len(problems) == 3, str(problems);
}

test "names that do not exist are reported wherever they are used" {
    raw: dict[str, any] = {
        "project": "P",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [{"name": "eng", "members": ["zed"]}],
        "items": [
            {
                "name": "t",
                "kind": "task",
                "estimate": 1,
                "lead": "ghost",
                "helpers": ["nobody"],
                "waits_for": [{"item": "nowhere"}],
            },
            {"name": "ok", "kind": "approval", "approver": "phantom"},
        ],
    };
    assert raw_problems(raw) == [
        "team eng has member zed, who is not a person in the plan",
        "task t lead ghost is not a person in the plan",
        "task t helper nobody is not a person in the plan",
        "item t waits for nowhere, which is not an item in the plan",
        "approval ok approver phantom is not a person in the plan",
    ];
}

test "values of the wrong kind are reported, not crashed on" {
    raw: dict[str, any] = {
        "project": 7,
        "start": "soon",
        "holidays": "none",
        "people": [1],
        "teams": [3],
        "items": [
            {
                "name": "t",
                "kind": "task",
                "estimate": "two",
                "done": "yes",
                "waits_for": [{"item": "t", "gap": -2}],
            },
            {"kind": "task"},
            {"name": "t", "kind": "task", "estimate": 1},
            {"name": "e", "kind": "epic"},
            "loose",
        ],
    };
    problems = raw_problems(raw);
    for want in [
        "the plan has no project name",
        "the start date 'soon' is not a date (YYYY-MM-DD)",
        "holidays: should be a list of dates",
        "people: 1 is not a name",
        "teams: 3 is not a team",
        "items: 'loose' is not an item",
        "an item has no name (kind 'task')",
        "item t is listed twice",
        "task t has estimate 'two': it should be a whole number of working days, 1 or more",
        "item t has done 'yes': it should be true or false",
        "item t waits for t with gap -2: it should be a whole number of working days, 0 to 10000",
        "item e has kind 'epic': it should be task, approval or milestone",
    ] {
        assert want in problems, f"missing: {want} in {problems}";
    }
}
