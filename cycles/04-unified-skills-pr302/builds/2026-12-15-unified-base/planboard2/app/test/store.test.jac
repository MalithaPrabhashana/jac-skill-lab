def problems(text: str) -> list[str] {
    return plan_from_json(json.loads(text)).problems;
}

glob good: str = '{"project": "P", "start": "2027-01-04", "people": ["ann"], "teams": [{"name": '
    '"eng", "members": ["ann"]}], "items": [{"name": "a", "kind": "task", "estimate": 2, "lead": '
    '"ann", "helpers": []}, {"name": "s", "kind": "approval", "approver": "ann"}, {"name": "m", '
    '"kind": "milestone"}], "waits": [{"item": "s", "on": "a", "gap": 1, "reason": "dry"}, '
    '{"item": "m", "on": "s"}]}';

test "a good plan loads with no problems and writes back the same" {
    loaded = plan_from_json(json.loads(good));
    assert loaded.problems == [];
    again = plan_from_json(plan_to_json(loaded.plan));
    assert again.problems == [];
    assert plan_to_json(again.plan) == plan_to_json(loaded.plan);
    e = loaded.plan.item("s").wait_on(loaded.plan.item("a"));
    assert e is not None and e.gap == 1 and e.reason == "dry";
}

test "approvals with no approver or with an estimate" {
    found = problems(
        '{"project": "P", "start": "2027-01-04", "people": ["bo"], "items": [{"name": "s", "kind": '
        '"approval"}, {"name": "t", "kind": "approval", "approver": "bo", "estimate": 2}]}',
    );
    assert found == [
        "approval 's' has no approver",
        "approval 't' has an estimate; an approval always takes 1 working day",
    ];
}

test "milestones with people, an estimate or a done mark" {
    found = problems(
        '{"project": "P", "start": "2027-01-04", "people": ["bo"], "items": [{"name": "m", "kind": '
        '"milestone", "lead": "bo", "helpers": ["bo"]}, {"name": "n", "kind": "milestone", '
        '"estimate": 1, "done": true}]}',
    );
    assert len(found) == 4;
    assert "milestone 'm' has people ('lead'); a milestone has nobody on it" in found;
    assert "milestone 'm' has people ('helpers'); a milestone has nobody on it" in found;
    assert "milestone 'n' has an estimate; a milestone takes no time" in found;
}

test "names that do not exist" {
    found = problems(
        '{"project": "P", "start": "2027-01-04", "people": ["ann"], "teams": [{"name": "eng", '
        '"members": ["zed"]}], "items": [{"name": "a", "kind": "task", "estimate": 1, "lead": '
        '"nobody", "helpers": ["ghost"]}, {"name": "s", "kind": "approval", "approver": "who"}], '
        '"waits": [{"item": "a", "on": "nowhere"}, {"item": "x", "on": "a"}]}',
    );
    assert found == [
        "team 'eng' has member 'zed', who is not a person in the plan",
        "task 'a' has lead \"nobody\", who is not a person in the plan",
        "task 'a' has helper 'ghost', who is not a person in the plan",
        "approval 's' has approver \"who\", who is not a person in the plan",
        "'a' waits for \"nowhere\", which is not in the plan",
        "a wait names item \"x\", which is not in the plan",
    ];
}

test "wrong shapes are problems, not crashes" {
    assert problems('[1, 2]') == ["the plan is not a JSON object"];
    found = problems(
        '{"project": 3, "start": "soon", "people": "ann", "teams": [7], "items": [{"name": "t", '
        '"kind": "task", "estimate": 1.5, "done": "yes"}, {"name": "u", "kind": "epic"}, {"name": '
        '"t", "kind": "task", "estimate": 1}], "waits": [{"item": "t", "on": "t", "gap": -2}]}',
    );
    assert "the plan has no 'project', or it is not a name" in found;
    assert "the plan's 'start' is missing or not a date (YYYY-MM-DD)" in found;
    assert "'people' is not a list of names" in found;
    assert "teams[0] is not an object" in found;
    assert "task 't' needs an estimate of at least 1 working day" in found;
    assert "item 't' has a 'done' that is not true or false" in found;
    assert "item 'u' has kind \"epic\"; it must be task, approval or milestone" in found;
    assert "item 't' is listed twice" in found;
    assert "the wait of 't' for 't' has a gap that is not a whole number of days" in found;
}
