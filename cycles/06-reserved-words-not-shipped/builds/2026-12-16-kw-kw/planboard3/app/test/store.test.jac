glob GOOD: dict[str, any] = {
    "project": "Apollo",
    "start": "2027-01-04",
    "holidays": ["2027-01-18"],
    "people": ["ann", "bob", "cy"],
    "teams": [{"name": "eng", "members": ["ann", "bob"]}],
    "items": [
        {
            "name": "spec",
            "kind": "task",
            "estimate": 2,
            "done": True,
            "lead": "ann",
            "helpers": ["bob"],
            "waits_for": [],
        },
        {
            "name": "signoff",
            "kind": "approval",
            "done": False,
            "approver": "cy",
            "waits_for": [{"item": "spec", "gap": 2, "reason": "needs 2 days to cure"}],
        },
        {"name": "launch", "kind": "milestone", "waits_for": [{"item": "signoff", "gap": 0}]},
    ],
};

test "a sound plan has no problems" {
    assert doc_problems(GOOD) == [];
}

test "a plan survives being built and written back" {
    build(GOOD);
    assert to_doc() == GOOD, f"got {to_doc()}";
}

test "approvals with no approver or with an estimate are problems" {
    found = doc_problems({
        "project": "P",
        "start": "2027-01-04",
        "people": ["cy"],
        "items": [
            {"name": "a1", "kind": "approval"},
            {"name": "a2", "kind": "approval", "approver": "cy", "estimate": 3},
        ],
    });
    assert found == [
        "approval 'a1' has no approver",
        "approval 'a2' has an estimate: an approval always takes 1 working day",
    ], f"got {found}";
}

test "milestones with people or marked done are problems" {
    found = doc_problems({
        "project": "P",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [{"name": "m", "kind": "milestone", "lead": "ann", "done": True}],
    });
    assert len(found) == 2, f"got {found}";
    assert "milestone 'm' is marked done by hand" in found[0];
    assert "milestone 'm' has people on it (lead \"ann\")" in found[1];
}

test "names that do not exist are problems" {
    found = doc_problems({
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
                "helpers": ["ann", "nobody"],
                "waits_for": [{"item": "nowhere"}],
            },
            {"name": "ok", "kind": "approval", "approver": "phantom"},
        ],
    });
    assert found == [
        "team 'eng': member \"zed\" is not a person in the plan",
        "task 't': lead \"ghost\" is not a person in the plan",
        "task 't': helper \"nobody\" is not a person in the plan",
        "task 't' waits for \"nowhere\", which is not an item in the plan",
        "approval 'ok': approver \"phantom\" is not a person in the plan",
    ], f"got {found}";
}

test "bad dates, kinds, estimates and duplicates are problems" {
    found = doc_problems({
        "project": "",
        "start": "2027-02-30",
        "holidays": ["soon"],
        "people": ["ann", "ann"],
        "items": [
            {"name": "t", "kind": "task"},
            {"name": "u", "kind": "task", "estimate": "two"},
            {"name": "t", "kind": "epic"},
        ],
    });
    assert len(found) == 8, f"got {found}";
    assert "the plan has no project name" in found;
    assert "item 't' is listed twice" in found;
    assert "task 't' has no estimate" in found;
}

test "building a plan with dangling names keeps what it can" {
    build({
        "project": "P",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 1,
                "lead": "ghost",
                "waits_for": [{"item": "zz"}],
            },
            {"name": "b", "kind": "epic"},
        ],
    });
    assert [it.name for it in items()] == ["a"];
}
