import json;

def plan_text(items: str) -> any {
    return json.loads(
        '{"project": "p", "start": "2027-01-04", "people": ["ann", "bo"], "teams": [{"name": '
        '"eng", "members": ["ann"]}], "items": ['
            + items
            + "]}",
    );
}

def has_problem(problems: list[str], text: str) -> bool {
    return any([text in p for p in problems]);
}

test "a sound plan has no problems" {
    problems = check_plan(
        plan_text(
            '{"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "helpers": ["bo"], '
            '"waits": []},'
                + '{"name": "ok", "kind": "approval", "approver": "bo", "waits": [{"on": "a", '
                    '"gap": 1, "reason": "dry"}]},'
                + '{"name": "m", "kind": "milestone", "waits": [{"on": "ok"}]}',
        ),
    );
    assert problems == [], f"{problems}";
}

test "every loop is reported once, whatever item it is entered from" {
    problems = check_plan(
        plan_text(
            '{"name": "c", "kind": "task", "estimate": 1, "waits": [{"on": "a"}]},'
                + '{"name": "a", "kind": "task", "estimate": 1, "waits": [{"on": "b"}]},'
                + '{"name": "b", "kind": "task", "estimate": 1, "waits": [{"on": "c"}]},'
                + '{"name": "s", "kind": "task", "estimate": 1, "waits": [{"on": "s"}]},'
                + '{"name": "x", "kind": "task", "estimate": 1, "waits": [{"on": "a"}, {"on": '
                    '"y"}]},'
                + '{"name": "y", "kind": "task", "estimate": 1, "waits": [{"on": "x"}]}',
        ),
    );
    assert sorted([p for p in problems if p.startswith("loop")]) == [
        "loop: a waits for b waits for c waits for a",
        "loop: s waits for s",
        "loop: x waits for y waits for x",
    ], f"{problems}";
}

test "approvals need exactly one approver and no estimate" {
    problems = check_plan(
        plan_text(
            '{"name": "none", "kind": "approval"},'
                + '{"name": "two", "kind": "approval", "approver": ["ann", "bo"]},'
                + '{"name": "est", "kind": "approval", "approver": "ann", "estimate": 3},'
                + '{"name": "led", "kind": "approval", "approver": "ann", "lead": "bo"}',
        ),
    );
    assert has_problem(problems, "item none: an approval needs exactly one approver, and has none");
    assert has_problem(problems, "item two: an approval needs exactly one approver");
    assert has_problem(problems, "item est: an approval has no estimate");
    assert has_problem(problems, "item led: an approval has only its approver");
    assert len(problems) == 4, f"{problems}";
}

test "milestones have no people, no estimate and are never marked done" {
    problems = check_plan(
        plan_text(
            '{"name": "m1", "kind": "milestone", "lead": "ann"},'
                + '{"name": "m2", "kind": "milestone", "helpers": ["bo"], "estimate": 2},'
                + '{"name": "m3", "kind": "milestone", "approver": "bo", "done": true}',
        ),
    );
    assert has_problem(problems, "item m1: a milestone has nobody assigned");
    assert has_problem(problems, "item m2: a milestone has nobody assigned");
    assert has_problem(problems, "item m2: a milestone takes no time");
    assert has_problem(problems, "item m3: a milestone has nobody assigned");
    assert has_problem(problems, "item m3: a milestone cannot be marked done by hand");
}

test "names that do not exist are reported where they are used" {
    problems = check_plan(
        plan_text(
            '{"name": "a", "kind": "task", "estimate": 1, "lead": "zed", "helpers": ["yan"], '
            '"waits": [{"on": "nowhere"}]},'
                + '{"name": "ok", "kind": "approval", "approver": "xi"}',
        ),
    );
    assert has_problem(problems, "item a: lead 'zed' is not a person in the plan");
    assert has_problem(problems, "item a: helper 'yan' is not a person in the plan");
    assert has_problem(problems, "item a: waits for 'nowhere', which is not an item in the plan");
    assert has_problem(problems, "item ok: approver 'xi' is not a person in the plan");
    doc: dict[str, any] = plan_text("");
    doc["teams"] = [{"name": "eng", "members": ["ghost"]}];
    assert check_plan(doc) == ["team eng: member 'ghost' is not a person in the plan"];
}

test "bad values and shapes are reported, never raised" {
    problems = check_plan(
        plan_text(
            '{"name": "a", "kind": "task", "estimate": -1, "done": "yes", "waits": [{"on": "b", '
            '"gap": -2}]},'
                + '{"name": "b", "kind": "chore"},'
                + '{"name": "a", "kind": "task", "estimate": 1},'
                + '{"kind": "task"}, 7, {"name": "c", "kind": "task", "estimate": 1, "waits": "a"}',
        ),
    );
    assert has_problem(problems, "item a: a task needs an estimate of 0 or more");
    assert has_problem(problems, "item a: done should be true or false");
    assert has_problem(problems, "the gap after 'b' should be 0 or more");
    assert has_problem(problems, "item b: kind 'chore' is not");
    assert has_problem(problems, "item a: there are two items with this name");
    assert has_problem(problems, "an item has no name");
    assert has_problem(problems, "item 7 should be an object");
    assert has_problem(problems, "item c: 'waits' should be a list");
    assert check_plan([1, 2]) == ["the plan is not a JSON object"];
    empty: dict[str, any] = {};
    assert check_plan(empty) == [
        "the plan has no project name",
        "the plan's start date None is not a date (YYYY-MM-DD)",
    ];
}

test "a long chain is checked without running out of stack" {
    parts: list[str] = [];
    for i in range(5000) {
        on = f'[{{"on": "t{i + 1}"}}]' if i < 4999 else '[{"on": "t0"}]';
        parts.append(f'{{"name": "t{i}", "kind": "task", "estimate": 1, "waits": {on}}}');
    }
    problems = check_plan(plan_text(",".join(parts)));
    assert len(problems) == 1 and problems[0].startswith("loop: t0 waits for t1 waits for t2");
}
