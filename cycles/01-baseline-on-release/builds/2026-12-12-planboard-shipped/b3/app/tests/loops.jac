import json;
import os;

def refusal(item: Item, other: Item) -> str;

def written(doc: any) -> str;

def edited(items: list[dict[str, any]]) -> str;

def task(name: str, others: list[str]) -> dict[str, any];

test "a wait that would make a loop is refused, and the loop named" {
    plan = house();
    move = plan.item("Move");
    assert refusal(move, move) == "that would make a loop: 'Move' waits for 'Move'";
    assert refusal(plan.item("Dig"), plan.item("Pour"))
        == "that would make a loop: 'Dig' waits for 'Pour' waits for 'Dig'";
    assert refusal(plan.item("Pour"), move)
        == "that would make a loop: 'Pour' waits for 'Move' waits for 'Shell' waits for 'Frame' "
            "waits for 'Pour'";
    assert not loops(plan);
    assert not [plan.item("Dig") ->:Waits:->];
}

test "check names every loop of a file, and load refuses it" {
    path = edited([
        task("A", ["B"]),
        task("B", ["A", "C"]),
        task("C", ["B"]),
        task("D", ["D"]),
        task("E", ["A"]),
    ]);
    assert inspect(path).problems == [
        "loop: 'A' waits for 'B' waits for 'A'",
        "loop: 'B' waits for 'C' waits for 'B'",
        "loop: 'D' waits for 'D'",
    ];
    try {
        load(path);
        assert False, "loaded";
    } except PlanError as e {
        assert "'D' waits for 'D'" in str(e);
    }
}

test "walks over a loop come to an end" {
    plan = house();
    link(plan.item("Dig"), plan.item("Move"), 0, "");
    plan spawn Settle();
    dig = plan.item("Dig");
    assert len((dig spawn BlockedBy()).reports) == 5;
    assert len((dig spawn Impact()).reports) == 5;
    assert (dig spawn Unowned()).found is not None;
}

test "a loop of thousands of items is found" {
    n = 3000;
    path = edited([task(f"t{i}", [f"t{(i + 1) % n}"]) for i in range(n)]);
    assert len(inspect(path).problems) == 1;
}

test "check reports every other kind of problem" {
    problems = inspect(
        edited([
            {"name": "P", "kind": "approval"},
            {"name": "Q", "kind": "approval", "approver": "Ann", "estimate": 2},
            {"name": "R", "kind": "approval", "approver": "Zed"},
            {"name": "M", "kind": "milestone", "helpers": ["Ann"]},
            {
                "name": "T",
                "kind": "task",
                "estimate": 1,
                "lead": "Yan",
                "waits_for": [{"item": "Ghost", "gap": -1}],
            },
        ]),
    ).problems;
    assert problems == [
        "approval 'P': has no approver",
        "approval 'Q': has an estimate, and an approval always takes 1 working day",
        "approval 'R': approver 'Zed' is not a person of the plan",
        "milestone 'M': has helpers, and a milestone has nobody assigned",
        "task 'T': lead 'Yan' is not a person of the plan",
        "task 'T', waits_for: a gap is 0 working days or more, not -1",
        "task 'T', waits_for: 'Ghost' is not an item of the plan",
    ];
}

test "a repeated item is checked too, and its waits harm nothing" {
    problems = inspect(edited([task("A", []), task("A", ["A", "Ghost"])])).problems;
    assert problems == [
        "items[1]: 'A' is there twice",
        "items[1], waits_for: 'Ghost' is not an item of the plan",
    ];
}

test "a file that is no plan is told of, not crashed on" {
    for text in [
        "[1]",
        '"plan"',
        '{"items": 3}',
        '{"people": [[]], "teams": [{}], "items": [null, {"waits_for": [4]}]}',
    ] {
        assert inspect(written(json.loads(text))).problems;
    }
}
