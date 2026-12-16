import json;

test "a hand-edited plan reports each problem and loads the rest" {
    raw: any = json.loads(
        '{"project": "p", "start": "2027-01-04", "people": ["ann"], "items": [{"name": "ok", '
        '"kind": "approval"}, {"name": "ok2", "kind": "approval", "approver": "ann", "estimate": '
        '2}, {"name": "m", "kind": "milestone", "lead": "ann"}, {"name": "t", "kind": "task", '
        '"estimate": 1, "lead": "zed"}], "waits": [{"item": "t", "on": "ghost"}]}',
    );
    problems = load_data(raw);
    text = "\n".join(problems);
    assert "approval 'ok' has no approver" in text, text;
    assert "approval 'ok2' has an estimate" in text, text;
    assert "milestone 'm' has people" in text, text;
    assert "names lead 'zed', who is not in the plan" in text, text;
    assert "'ghost', which is not in the plan" in text, text;
    assert len(problems) == 5, text;
    assert item_named("ok2") is not None and item_named("m") is not None;
}

test "a clean plan round-trips through its JSON" {
    raw: any = json.loads(
        '{"project": "p", "start": "2027-01-04", "holidays": ["2027-01-06"], "people": ["ann", '
        '"bo"], "teams": [{"name": "web", "members": ["ann"]}], "items": [{"name": "t", "kind": '
        '"task", "estimate": 2, "lead": "ann", "helpers": ["bo"], "done": false}, {"name": "a", '
        '"kind": "approval", "approver": "bo", "done": true}, {"name": "m", "kind": "milestone"}], '
        '"waits": [{"item": "m", "on": "t", "gap": 2, "reason": "cure"}, {"item": "m", "on": "a", '
        '"gap": 0}]}',
    );
    assert load_data(raw) == [];
    first = json.dumps(to_data(), sort_keys=True);
    assert load_data(json.loads(first)) == [];
    assert json.dumps(to_data(), sort_keys=True) == first;
}
