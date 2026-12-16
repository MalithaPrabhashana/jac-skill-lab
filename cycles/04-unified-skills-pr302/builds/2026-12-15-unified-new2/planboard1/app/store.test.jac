def doc_with(items: list[any], waits: list[any] = []) -> dict[str, any] {
    return {
        "project": "t",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "teams": [],
        "items": items,
        "waits": waits,
    };
}

def has_problem(found: list[str], text: str) -> bool {
    return any(text in p for p in found);
}

test "a good plan has no problems" {
    loaded = build_plan(
        doc_with(
            [
                {"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
                {"name": "ok", "kind": "approval", "approver": "ann"},
                {"name": "m", "kind": "milestone"},
            ],
            [{"item": "ok", "on": "a"}, {"item": "m", "on": "ok", "gap": 1, "reason": "why"}],
        ),
    );
    assert loaded.problems == [];
}

test "approvals with no approver or with an estimate are problems" {
    found = build_plan(
        doc_with([
            {"name": "ok", "kind": "approval"},
            {"name": "ok2", "kind": "approval", "approver": "ann", "estimate": 3},
        ]),
    ).problems;
    assert has_problem(found, "item 'ok': approval has no approver");
    assert has_problem(found, "item 'ok2': an approval has no estimate");
}

test "milestones with people, an estimate or a done mark are problems" {
    found = build_plan(
        doc_with([
            {"name": "m", "kind": "milestone", "lead": "ann"},
            {"name": "n", "kind": "milestone", "estimate": 2, "done": True},
        ]),
    ).problems;
    assert has_problem(found, "item 'm': a milestone has nobody assigned");
    assert has_problem(found, "item 'n': a milestone takes no time");
    assert has_problem(found, "item 'n': a milestone cannot be marked done by hand");
}

test "names that do not exist are problems" {
    doc = doc_with(
        [
            {"name": "a", "kind": "task", "estimate": 1, "lead": "zed", "helpers": ["ghost"]},
            {"name": "ok", "kind": "approval", "approver": "nobody"},
        ],
        [{"item": "a", "on": "nowhere"}, {"item": "elsewhere", "on": "a"}],
    );
    doc["teams"] = [{"name": "eng", "members": ["ann", "yan"]}];
    found = build_plan(doc).problems;
    assert has_problem(found, "lead 'zed' does not exist");
    assert has_problem(found, "helper 'ghost' does not exist");
    assert has_problem(found, "approver 'nobody' does not exist");
    assert has_problem(found, "item 'nowhere' does not exist");
    assert has_problem(found, "item 'elsewhere' does not exist");
    assert has_problem(found, "member 'yan' does not exist");
    assert len(found) == 6, str(found);
}

test "wrong shapes, kinds, dates and duplicates are problems, not crashes" {
    doc: dict[str, any] = {
        "project": 5,
        "start": "someday",
        "holidays": ["2027-02-30"],
        "people": [{"name": "ann"}, {"name": "ann"}, "bob"],
        "items": [
            {"name": "a", "kind": "task"},
            {"name": "a", "kind": "task", "estimate": 1},
            {"name": "w", "kind": "widget"},
            {"name": "x", "kind": "task", "estimate": "two"},
        ],
        "waits": "none",
    };
    found = build_plan(doc).problems;
    for text in [
        "'project' should be text",
        "start date 'someday' is not a date",
        "holiday '2027-02-30' is not a date",
        "person 'ann' is listed twice",
        "people entry 3 should be an object",
        "item 'a': task has no estimate",
        "item 'a' is listed twice",
        "kind should be task, approval or milestone",
        "'estimate' should be a whole number",
        "'waits' should be a list",
    ] {
        assert has_problem(found, text), f"missing: {text} in {found}";
    }
}

test "a plan written out reads back the same" {
    loaded = build_plan(
        doc_with(
            [
                {"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "done": True},
                {"name": "ok", "kind": "approval", "approver": "ann", "title": "Sign it"},
                {"name": "m", "kind": "milestone"},
            ],
            [{"item": "m", "on": "ok", "gap": 2, "reason": "needs 2 days to cure"}],
        ),
    );
    first = plan_doc(loaded.plan);
    again = build_plan(first);
    assert again.problems == [];
    assert plan_doc(again.plan) == first;
    waits_out: list[any] = first["waits"];
    assert waits_out == [{"item": "m", "on": "ok", "gap": 2, "reason": "needs 2 days to cure"}];
}
