test "a hand-edited plan reports every problem, and keeps reading" {
    text = """{
      "project": "p", "start": "2026-01-05",
      "people": ["ann"],
      "teams": [{"name": "t", "members": ["ann", "ghost"]}],
      "items": [
        {"name": "a", "kind": "task", "estimate": 2, "lead": "bob", "waits": [{"for": "nope"}]},
        {"name": "ok", "kind": "approval"},
        {"name": "ok2", "kind": "approval", "approver": "ann", "estimate": 2},
        {"name": "m", "kind": "milestone", "lead": "ann", "helpers": ["ann"]}
      ]
    }""";
    problems = [p.text for p in read_plan_text(text, "plan.json")];
    expected = [
        "team 't' has member 'ghost', who is not a person in the plan",
        "approval 'ok2' has an estimate: an approval always takes 1 working day",
        "task 'a' has lead 'bob', who is not a person in the plan",
        "task 'a' waits for 'nope', which is not an item in the plan",
        "approval 'ok' has no approver",
        "milestone 'm' has people (lead 'ann', helper 'ann'): a milestone has nobody assigned",
    ];
    assert problems == expected, f"got {problems}";
    assert [it.name for it in all_items()] == ["a", "ok", "ok2", "m"];
}

test "only a missing approver can be fixed without losing anything" {
    text = """{"project": "p", "start": "2026-01-05", "people": [],
      "items": [{"name": "ok", "kind": "approval"}, {"name": "t", "kind": "task", "estimate": 1, "lead": "x"}]}""";
    lossy = [(p.text, p.lossy) for p in read_plan_text(text, "plan.json")];
    assert lossy == [
        ("approval 'ok' has no approver", False),
        ("task 't' has lead 'x', who is not a person in the plan", True),
    ], f"got {lossy}";
}

test "a loop in the file is kept, so check can name it" {
    text = """{"project": "p", "start": "2026-01-05",
      "items": [{"name": "a", "kind": "task", "estimate": 1, "waits": [{"for": "b"}]},
                {"name": "b", "kind": "task", "estimate": 1, "waits": [{"for": "a"}]}]}""";
    assert read_plan_text(text, "plan.json") == [];
    a = find_item("a");
    assert a is not None and [l.other.name for l in waits_for(a)] == ["b"];
}

test "a file that is not a plan is refused" {
    for text in ["{\"project\":", "[1, 2]", "\"plan\""] {
        try {
            read_plan_text(text, "plan.json");
            assert False, f"no error for {text}";
        } except PlanError {}
    }
}

test "a plan reads back as it was written" {
    text = """{
      "project": "garage", "start": "2026-01-05", "holidays": ["2026-01-19"],
      "people": ["ann", "bob"],
      "teams": [{"name": "build", "members": ["ann", "bob"]}],
      "items": [
        {"name": "dig", "kind": "task", "estimate": 3, "done": true, "lead": "ann", "helpers": ["bob"]},
        {"name": "ok", "kind": "approval", "done": false, "approver": "bob",
         "waits": [{"for": "dig", "gap": 2, "reason": "needs 2 days to cure"}]},
        {"name": "end", "kind": "milestone", "waits": [{"for": "ok"}]}
      ]
    }""";
    assert read_plan_text(text, "plan.json") == [];
    first = json.dumps(plan_data(), sort_keys=True);
    assert read_plan_text(first, "plan.json") == [];
    assert json.dumps(plan_data(), sort_keys=True) == first;
    assert json.loads(first) == json.loads(text);
}
