glob SMALL: str = '{"project": {"name": "P", "start": "2027-01-04"}, "people": ["ann", "bo"], '
    '"teams": [{"name": "eng", "members": ["ann"]}], "items": [{"name": "a", "kind": "task", '
    '"estimate": 2, "lead": "ann", "helpers": ["bo"]}, {"name": "b", "kind": "approval", '
    '"approver": "bo", "waits_for": [{"item": "a", "gap": 2, "reason": "cure"}]}, {"name": "m", '
    '"kind": "milestone", "waits_for": ["b"]}]}';

test "a plan written by the tool reads back the same" {
    assert load_text(SMALL) == [];
    first = plan_doc();
    assert load_text(json.dumps(first)) == [];
    assert plan_doc() == first;
    e = waits_of(item("b"))[0];
    assert e.gap == 2 and e.reason == "cure";
    assert lead_of(item("a")).name == "ann";
    assert [p.name for p in helpers_of(item("a"))] == ["bo"];
}

test "a milestone is done exactly when everything it waits for is done" {
    load_text(SMALL);
    assert not done_map()["m"];
    set_done("a", True);
    assert not done_map()["m"];
    set_done("b", True);
    assert done_map()["m"];
}

test "a milestone cannot be marked done by hand" {
    load_text(SMALL);
    try {
        set_done("m", True);
        assert False, "no error";
    } except PlanError {}
}

test "loops_in finds no loop in a plan without one" {
    assert loops_in({"a": ["b", "c"], "b": ["c"], "c": []}) == [];
}

test "loops_in names a self wait and each loop of a tangle once" {
    loops = loops_in({"d": ["d"], "x": ["y"], "y": ["z"], "z": ["x", "w"], "w": ["z"]});
    assert ["d"] in loops;
    assert ["x", "y", "z"] in loops;
    assert ["w", "z"] in loops;
    assert len(loops) == 3;
    assert loop_text(["x", "y", "z"]) == "x waits for y, y waits for z, z waits for x";
}

test "a wait that would close a loop is refused and the loop is named" {
    load_text(SMALL);
    try {
        add_wait("a", "m", 0, "");
        assert False, "no error";
    } except PlanError as e {
        assert "a waits for m, m waits for b, b waits for a" in str(e);
    }
    try {
        add_wait("a", "a", 0, "");
        assert False, "no error";
    } except PlanError as e {
        assert "itself" in str(e);
    }
    assert [wait_target(e).name for e in waits_of(item("a"))] == [];
}

test "a wait said again keeps what is not given" {
    load_text(SMALL);
    add_wait("b", "a", 5, None);
    e = waits_of(item("b"))[0];
    assert e.gap == 5 and e.reason == "cure";
    assert len(waits_of(item("b"))) == 1;
}

test "check reports every kind of problem in a hand-edited plan" {
    text = '{"project": {"name": "B", "start": "2027-01-04"}, "people": ["ann"], "teams": '
        '[{"name": "eng", "members": ["ghost"]}], "items": [{"name": "a", "kind": "task", '
        '"estimate": 1, "waits_for": ["b"]}, {"name": "b", "kind": "task", "estimate": 1, '
        '"waits_for": ["a", "nope"]}, {"name": "ok", "kind": "approval", "estimate": 3}, {"name": '
        '"m", "kind": "milestone", "lead": "ann"}, {"name": "t", "kind": "task", "estimate": 1, '
        '"lead": "bob"}]}';
    texts = [p.text for p in load_text(text)];
    def mentions(part: str) -> bool {
        return any(part in t for t in texts);
    }
    assert mentions("loop: a waits for b, b waits for a");
    assert mentions("approval 'ok' has no approver");
    assert mentions("approval 'ok' has an estimate");
    assert mentions("milestone 'm' has people on it");
    assert mentions("'ghost', who is not a person");
    assert mentions("'nope', which is not an item");
    assert mentions("lead 'bob', who is not a person");
    fatal = [p for p in load_text(text) if p.fatal];
    assert len(fatal) == 3;
}

test "a plan that is not JSON is one fatal problem" {
    problems = load_text("{oops");
    assert len(problems) == 1 and problems[0].fatal;
}

test "a task cannot have an approver and an approval cannot have a lead" {
    load_text(SMALL);
    try {
        assign("b", "ann", "lead");
        assert False, "no error";
    } except PlanError {}
    try {
        assign("a", "bo", "lead");
        assert False, "no error";
    } except PlanError {}
    assert assign("b", "ann", "approver") == "ann is now the approver of b";
    assert [p.name for p in approvers_of(item("b"))] == ["ann"];
}
