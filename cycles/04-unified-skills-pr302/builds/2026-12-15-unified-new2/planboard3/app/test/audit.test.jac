import json;

test "check reports loops beside the other problems" {
    loaded = load_data(
        json.loads(
            '{"project": "p", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
            '"estimate": 1, "waits": [{"for": "b"}]}, {"name": "b", "kind": "approval", "waits": '
            '[{"for": "a"}]}]}',
        ),
    );
    assert problems_in(loaded) == [
        "approval 'b' has no approver",
        "loop: a -> b -> a (each waits for the next)",
    ];
}

test "a sound plan has no problems" {
    loaded = load_data(
        json.loads(
            '{"project": "p", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
            '"estimate": 1}]}',
        ),
    );
    assert problems_in(loaded) == [];
}
