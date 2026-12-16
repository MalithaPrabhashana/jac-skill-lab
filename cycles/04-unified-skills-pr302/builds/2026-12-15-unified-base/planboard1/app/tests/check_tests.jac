"""Tests of the check of hand-edited plans: loops, approvals, milestones and names that do not exist."""

def problems_of(items: list[any]) -> list[str];

def has_problem(found: list[str], part: str) -> bool;

test "a sound plan has no problems" {
    found = problems_of([
        {"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
        {
            "name": "ok",
            "kind": "approval",
            "approver": "ann",
            "waits": [{"on": "a", "gap": 1, "reason": "dry"}],
        },
        {"name": "m", "kind": "milestone", "waits": [{"on": "ok"}]},
    ]);
    assert found == [], f"got {found}";
}

test "every loop is found and named, each once" {
    found = problems_of([
        {"name": "a", "kind": "task", "estimate": 1, "waits": [{"on": "c"}]},
        {"name": "b", "kind": "task", "estimate": 1, "waits": [{"on": "a"}]},
        {"name": "c", "kind": "task", "estimate": 1, "waits": [{"on": "b"}]},
        {"name": "s", "kind": "task", "estimate": 1, "waits": [{"on": "s"}]},
        {"name": "x", "kind": "task", "estimate": 1, "waits": [{"on": "y"}, {"on": "a"}]},
        {"name": "y", "kind": "task", "estimate": 1, "waits": [{"on": "x"}]},
    ]);
    loops = [p for p in found if p.startswith("loop:")];
    assert loops == [
        "loop: a waits for c, c waits for b, b waits for a",
        "loop: s waits for s",
        "loop: x waits for y, y waits for x",
    ], f"got {loops}";
    assert len(found) == 3;
}

test "find_loops on a long chain with many paths finds none" {
    links: dict[str, list[str]] = {};
    for i in range(300) {
        links[f"n{i}"] = [f"n{j}" for j in range(max(0, i - 3), i)];
    }
    assert find_loops(links) == [];
    links["n0"] = ["n299"];
    found = find_loops(links);
    assert len(found) == 1 and found[0][0] == found[0][-1];
}

test "approvals need one approver and no estimate" {
    found = problems_of([
        {"name": "p", "kind": "approval"},
        {"name": "q", "kind": "approval", "approver": "ann", "estimate": 2},
        {"name": "r", "kind": "approval", "approver": "nobody"},
    ]);
    assert has_problem(found, "approval p has no approver");
    assert has_problem(found, "approval q has an estimate");
    assert has_problem(found, "the approver of approval r is 'nobody', who is not a person");
}

test "milestones have nobody and are never done by hand" {
    found = problems_of([
        {"name": "m", "kind": "milestone", "lead": "ann"},
        {"name": "n", "kind": "milestone", "helpers": ["ann"], "done": True},
    ]);
    assert has_problem(found, "milestone m has people on it");
    assert has_problem(found, "milestone n has people on it");
    assert has_problem(found, "milestone n is marked done by hand");
}

test "names that do not exist are reported" {
    found = check_plan({
        "project": "t",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [{"name": "eng", "members": ["ghost"]}],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 1,
                "lead": "zed",
                "helpers": ["amy"],
                "waits": [{"on": "nope"}],
            },
        ],
    }).problems;
    assert has_problem(found, "a member of team eng is 'ghost'");
    assert has_problem(found, "the lead of task a is 'zed'");
    assert has_problem(found, "a helper of task a is 'amy'");
    assert has_problem(found, "task a waits for 'nope', which is not an item");
}

test "bad values and shapes are reported, not crashed on" {
    found = check_plan({
        "project": 5,
        "start": "soon",
        "holidays": "none",
        "people": "ann",
        "items": [
            3,
            {"kind": "task"},
            {"name": "t", "kind": "chore"},
            {"name": "u", "estimate": "lots"},
        ],
    }).problems;
    assert has_problem(found, "no project name");
    assert has_problem(found, "start date");
    assert has_problem(found, "\"holidays\" is not a list");
    assert has_problem(found, "\"people\" is not a list");
    assert has_problem(found, "an item is 3");
    assert has_problem(found, "an item has no name");
    assert has_problem(found, "not task, approval or milestone");
    assert has_problem(found, "task u has estimate \"lots\"");
    assert check_plan([1, 2]).problems == ["the plan is not a JSON object"];
}
