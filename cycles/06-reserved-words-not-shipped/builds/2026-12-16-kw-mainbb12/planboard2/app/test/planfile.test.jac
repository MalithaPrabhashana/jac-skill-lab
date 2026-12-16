def has_problem(problems: list[str], text: str) -> bool {
    return any([text in p for p in problems]);
}

def plan_with(items_doc: list[any]) -> dict[str, any] {
    return {
        "project": "t",
        "start": "2027-01-04",
        "people": ["ann", "bob"],
        "teams": [],
        "items": items_doc,
    };
}

test "a good plan loads with no problems and saves as it was" {
    doc: dict[str, any] = {
        "project": "House",
        "start": "2027-01-04",
        "holidays": ["2027-01-06"],
        "people": ["ann", "bob"],
        "teams": [{"name": "build", "members": ["ann", "bob"]}],
        "items": [
            {
                "name": "dig",
                "kind": "task",
                "estimate": 3,
                "done": True,
                "lead": "ann",
                "helpers": ["bob"],
                "waits_for": [],
            },
            {
                "name": "permit",
                "kind": "approval",
                "done": False,
                "approver": "bob",
                "waits_for": [],
            },
            {
                "name": "pour",
                "kind": "task",
                "estimate": 2,
                "done": False,
                "lead": None,
                "helpers": [],
                "waits_for": [{"item": "dig", "gap": 2, "reason": "cure"}, {"item": "permit"}],
            },
            {"name": "slab", "kind": "milestone", "waits_for": [{"item": "pour"}]},
        ],
    };
    assert decode_plan(doc) == [];
    assert encode_plan() == doc;
}

test "an approval with no approver or with an estimate is a problem" {
    problems = decode_plan(
        plan_with([
            {"name": "a1", "kind": "approval"},
            {"name": "a2", "kind": "approval", "approver": "ann", "estimate": 2},
        ]),
    );
    assert has_problem(problems, "item 'a1': an approval has no approver"), str(problems);
    assert has_problem(problems, "item 'a2': an approval has an estimate"), str(problems);
    assert len(problems) == 2, str(problems);
}

test "a milestone with people, an estimate or marked done is a problem" {
    problems = decode_plan(
        plan_with([
            {"name": "m1", "kind": "milestone", "lead": "ann", "helpers": ["bob"]},
            {"name": "m2", "kind": "milestone", "estimate": 1, "done": True},
        ]),
    );
    assert has_problem(problems, "item 'm1': a milestone has people (ann, bob)"), str(problems);
    assert has_problem(problems, "item 'm2': a milestone has an estimate"), str(problems);
    assert has_problem(problems, "item 'm2': a milestone is marked done by hand"), str(problems);
}

test "names that do not exist are problems, wherever they are" {
    doc = plan_with([
        {
            "name": "t1",
            "kind": "task",
            "estimate": 1,
            "lead": "zed",
            "helpers": ["yan"],
            "waits_for": ["ghost"],
        },
        {"name": "a1", "kind": "approval", "approver": "xi"},
    ]);
    doc["teams"] = [{"name": "crew", "members": ["wu"]}];
    problems = decode_plan(doc);
    for text in [
        "its lead 'zed' does not exist",
        "its helper 'yan' does not exist",
        "waits for 'ghost', which does not exist",
        "its approver 'xi' does not exist",
        "its member 'wu' does not exist",
    ] {
        assert has_problem(problems, text), text;
    }
}

test "values of the wrong kind are problems, not crashes" {
    problems = decode_plan({
        "project": 7,
        "start": "someday",
        "holidays": "never",
        "people": ["ann", 3],
        "teams": {"x": 1},
        "items": [
            "loose",
            {"kind": "task"},
            {"name": "t", "kind": "task", "estimate": True, "done": "yes"},
            {"name": "u", "kind": "chore"},
            {
                "name": "v",
                "kind": "task",
                "estimate": 1,
                "waits_for": [{"item": "t", "gap": -1}, 5],
            },
        ],
    });
    assert len(problems) >= 10, str(problems);
    assert has_problem(problems, "its kind \"chore\""), str(problems);
}

test "duplicate names are problems" {
    problems = decode_plan(
        plan_with([
            {"name": "t", "kind": "task", "estimate": 1},
            {"name": "t", "kind": "task", "estimate": 2},
        ]),
    );
    assert has_problem(problems, "the item 't' is listed twice"), str(problems);
}
