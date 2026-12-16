import json;

def problems(
    items: list[dict[str, any]], people: list[any] = ["Ann"], teams: list[any] = []
) -> list[str];

test "a plan reads back as it was written" {
    text = json.dumps({
        "name": "Café",
        "start": "2026-01-05",
        "holidays": ["2026-01-07"],
        "people": ["Ann", "Bob"],
        "teams": [{"name": "Core", "members": ["Bob", "Ann"]}],
        "items": [
            {
                "name": "Dig",
                "kind": "task",
                "estimate": 3,
                "done": True,
                "lead": "Ann",
                "helpers": ["Bob"],
            },
            {"name": "Sign", "kind": "approval", "approver": "Bob"},
            {
                "name": "M",
                "kind": "milestone",
                "waits_for": [{"item": "Dig", "gap": 2, "reason": "cure"}, {"item": "Sign"}],
            },
        ],
    });
    loaded = read_plan(text);
    assert loaded.problems == [];
    written = write_plan(loaded.plan);
    assert write_plan(read_plan(written).plan) == written;
    record: dict[str, any] = json.loads(written);
    assert record["name"] == "Café" and record["items"][0]["lead"] == "Ann";
    assert record["items"][2]["waits_for"][0] == {"item": "Dig", "gap": 2, "reason": "cure"};
    assert "done" not in record["items"][2];
}

test "approvals with no approver or with an estimate are problems" {
    found = problems([{"name": "S", "kind": "approval", "estimate": 2}]);
    assert found == [
        'item "S": an approval cannot have an estimate: it always takes 1 working day',
        'item "S": an approval needs an approver',
    ];
}

test "milestones with people or marked by hand are problems" {
    found = problems([
        {"name": "M", "kind": "milestone", "lead": "Ann"},
        {"name": "N", "kind": "milestone", "helpers": ["Ann"]},
        {"name": "O", "kind": "milestone", "done": True},
    ]);
    assert found == [
        'item "M": a milestone cannot have people',
        'item "N": a milestone cannot have people',
        'item "O": a milestone cannot be marked done by hand',
    ];
}

test "names that do not exist are problems, wherever they are" {
    found = problems(
        [
            {
                "name": "T",
                "kind": "task",
                "estimate": 1,
                "lead": "X1",
                "helpers": ["X2"],
                "waits_for": [{"item": "X3"}],
            },
            {"name": "S", "kind": "approval", "approver": "X4"},
        ],
        teams=[{"name": "Core", "members": ["X5"]}],
    );
    assert len(found) == 5;
    for n in range(1, 6) {
        assert len([p for p in found if f'"X{n}"' in p]) == 1;
    }
}

test "loops are problems, and are reported beside the others" {
    found = problems([
        {"name": "A", "kind": "task", "estimate": 1, "waits_for": [{"item": "B"}]},
        {"name": "B", "kind": "milestone", "waits_for": [{"item": "A"}]},
        {"name": "C", "kind": "task", "waits_for": [{"item": "C"}]},
    ]);
    assert len(found) == 3 and "estimate" in found[0];
    assert found[1:] == ['loop: "A" waits for "B", which waits for "A"', 'loop: "C" waits for "C"'];
}

test "values of the wrong shape are problems and not crashes" {
    odd: list[any] = [None, 5, "x", [], {}, True, 1.5];
    for value in odd {
        record: dict[str, any] = {
            "name": value,
            "start": value,
            "holidays": [value],
            "people": [value],
            "teams": [value],
            "items": [
                value,
                {"name": value, "kind": value},
                {"name": "T", "kind": value},
                {
                    "name": "U",
                    "kind": "task",
                    "estimate": value,
                    "lead": value,
                    "helpers": [value],
                    "approver": value,
                    "done": value,
                    "waits_for": [value, {"item": value, "gap": value, "reason": value}],
                },
            ],
        };
        assert read_plan(json.dumps(record)).problems;
        wide: dict[str, any] = {
            key: value
            for key in ["name", "start", "holidays", "people", "teams", "items"]
        };
        assert read_plan(json.dumps(wide)).problems;
    }
}
