test "a good plan has no problems" {
    doc: dict[str, any] = json.loads(
        '{"project": "p", "start": "2027-01-04", "holidays": ["2027-01-06"],'
            + ' "people": [{"name": "ann"}], "teams": [{"name": "eng", "members": ["ann"]}],'
            + ' "items": [{"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "helpers": '
                '[], "done": false},'
            + ' {"name": "s", "kind": "approval", "approver": "ann", "done": false},'
            + ' {"name": "m", "kind": "milestone"}],'
            + ' "waits": [{"item": "s", "on": "a", "gap": 1, "reason": "dry"}, {"item": "m", "on": '
                '"s", "gap": 0}]}',
    );
    assert problems(doc) == [], str(problems(doc));
}

test "every loop is reported, however long" {
    doc: dict[str, any] = json.loads(
        '{"project": "p", "start": "2027-01-04", "people": [], "teams": [],'
            + ' "items": [{"name": "a", "kind": "task", "estimate": 1}, {"name": "b", "kind": '
                '"task", "estimate": 1},'
            + ' {"name": "c", "kind": "task", "estimate": 1}, {"name": "d", "kind": "task", '
                '"estimate": 1},'
            + ' {"name": "e", "kind": "milestone"}],'
            + ' "waits": [{"item": "a", "on": "b"}, {"item": "b", "on": "c"}, {"item": "c", "on": '
                '"a"},'
            + ' {"item": "d", "on": "d"}, {"item": "e", "on": "a"}]}',
    );
    found = problems(doc);
    assert found == [
        "loop: a -> b -> c -> a (each waits for the next)",
        "loop: 'd' waits for itself",
    ], str(found);
}

test "approvals with no approver or with an estimate are reported" {
    doc: dict[str, any] = json.loads(
        '{"project": "p", "start": "2027-01-04", "people": [{"name": "ann"}],'
            + ' "items": [{"name": "s", "kind": "approval"}, {"name": "t", "kind": "approval", '
                '"approver": "ann", "estimate": 2},'
            + ' {"name": "u", "kind": "approval", "approver": "zed"}]}',
    );
    found = problems(doc);
    assert "item 's' is an approval with no approver" in found, str(found);
    assert any(["item 't' is an approval with an estimate" in f for f in found]), str(found);
    assert "item 'u' has approver 'zed', and there is no person named 'zed'" in found, str(found);
    assert len(found) == 3, str(found);
}

test "milestones with people, an estimate or a done mark are reported" {
    doc: dict[str, any] = json.loads(
        '{"project": "p", "start": "2027-01-04", "people": [{"name": "ann"}],'
            + ' "items": [{"name": "m", "kind": "milestone", "lead": "ann"}, {"name": "n", "kind": '
                '"milestone", "helpers": ["ann"]},'
            + ' {"name": "o", "kind": "milestone", "estimate": 3, "done": true}]}',
    );
    found = problems(doc);
    assert len([f for f in found if "milestone with people" in f]) == 2, str(found);
    assert len([f for f in found if "milestone with an estimate" in f]) == 1, str(found);
    assert len([f for f in found if "milestone marked done" in f]) == 1, str(found);
}

test "names that do not exist are reported" {
    doc: dict[str, any] = json.loads(
        '{"project": "p", "start": "2027-01-04", "people": [{"name": "ann"}],'
            + ' "teams": [{"name": "eng", "members": ["ann", "bob"]}],'
            + ' "items": [{"name": "a", "kind": "task", "estimate": 1, "lead": "cy", "helpers": '
                '["dee"]}],'
            + ' "waits": [{"item": "a", "on": "ghost"}, {"item": "phantom", "on": "a"}]}',
    );
    found = problems(doc);
    for name in ["bob", "cy", "dee", "ghost", "phantom"] {
        assert any([f"'{name}'" in f for f in found]), f"{name} not reported: {found}";
    }
    assert len(found) == 5, str(found);
}

test "misshapen fields are reported, not crashed on" {
    doc: dict[str, any] = json.loads(
        '{"start": "someday", "holidays": ["xmas"], "people": [{"name": "ann"}, {"name": "ann"}, '
        '7],'
            + ' "items": [{"name": "a", "kind": "task"}, {"name": "a", "kind": "task", "estimate": '
                '1},'
            + ' {"name": "w", "kind": "widget"}, {"kind": "task"}, {"name": "b", "kind": "task", '
                '"estimate": "3"}],'
            + ' "waits": [{"item": "a", "on": "b", "gap": -2}, "nonsense"], "teams": {"x": 1}}',
    );
    found = problems(doc);
    for text in [
        "no project name",
        "start date",
        "holiday \"xmas\"",
        "person 'ann' is listed twice",
        "person #3 has no name",
        "item 'a' is a task, and its estimate",
        "item 'a' is listed twice",
        "kind \"widget\"",
        "item #4 has no name",
        "item 'b' is a task, and its estimate",
        "its gap should be",
        "wait #2 is not an object",
        "'teams' should be a list",
    ] {
        assert any([text in f for f in found]), f"'{text}' not reported: {found}";
    }
}
