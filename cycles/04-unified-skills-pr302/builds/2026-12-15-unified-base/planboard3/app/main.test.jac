glob DIAMOND: str = '{"project": {"name": "D", "start": "2027-01-04"}, "people": ["ann", "bo"], '
    '"items": [{"name": "spec", "kind": "task", "estimate": 2, "lead": "ann"}, {"name": "design", '
    '"kind": "task", "estimate": 3, "waits_for": ["spec"]}, {"name": "backend", "kind": "task", '
    '"estimate": 5, "lead": "ann", "waits_for": ["design"]}, {"name": "frontend", "kind": "task", '
    '"estimate": 4, "lead": "bo", "waits_for": [{"item": "design", "gap": 2}]}, {"name": "docs", '
    '"kind": "task", "estimate": 1, "waits_for": ["spec"]}, {"name": "qa", "kind": "task", '
    '"estimate": 2, "lead": "bo", "waits_for": ["backend", "frontend"]}, {"name": "review", '
    '"kind": "approval", "approver": "bo", "waits_for": ["qa", "docs"]}, {"name": "launch", '
    '"kind": "milestone", "waits_for": ["review", "docs"]}]}';

glob LOOPY: str = '{"project": {"name": "L", "start": "2027-01-04"}, "items": [{"name": "x", '
    '"kind": "task", "estimate": 1, "waits_for": ["y"]}, {"name": "y", "kind": "task", "estimate": '
    '1, "waits_for": ["z"]}, {"name": "z", "kind": "milestone", "waits_for": ["x", "w"]}, {"name": '
    '"w", "kind": "task", "estimate": 1, "waits_for": ["z"]}]}';

test "blocked-by lists every item upstream once, nearest first, at its nearest distance" {
    load_text(DIAMOND);
    got = [(s.it.name, s.steps) for s in blocked_by("launch")];
    assert got == [
        ("docs", 1),
        ("review", 1),
        ("qa", 2),
        ("spec", 2),
        ("backend", 3),
        ("frontend", 3),
        ("design", 4),
    ];
    assert blocked_by("spec") == [];
}

test "impact lists every open item downstream once, however far" {
    load_text(DIAMOND);
    got = [(s.it.name, s.steps) for s in impact("spec")];
    assert got == [
        ("design", 1),
        ("docs", 1),
        ("backend", 2),
        ("frontend", 2),
        ("launch", 2),
        ("review", 2),
        ("qa", 3),
    ];
    assert impact("launch") == [];
}

test "ready lists open items whose waits are all done" {
    load_text(DIAMOND);
    assert [it.name for it in ready()] == ["spec"];
    set_done("spec", True);
    assert [it.name for it in ready()] == ["design", "docs"];
}

test "unowned finds the nearest open item with no lead and stops there" {
    load_text(DIAMOND);
    hit = unowned("launch");
    assert hit is not None and hit.it.name == "docs" and hit.steps == 1;
    hit2 = unowned("qa");
    assert hit2 is not None and hit2.it.name == "design" and hit2.steps == 2;
    assert unowned("spec") is None;
}

test "unowned passes done items and milestones by" {
    load_text(DIAMOND);
    set_done("spec", True);
    set_done("docs", True);
    hit = unowned("launch");
    assert hit is not None and hit.it.name == "design" and hit.steps == 4;
}

test "chain questions end on a plan with loops" {
    load_text(LOOPY);
    assert [s.it.name for s in blocked_by("x")] == ["y", "z", "w"];
    assert sorted([s.it.name for s in impact("x")]) == ["w", "y", "z"];
    assert [s.it.name for s in blocked_by("z")] == ["w", "x", "y"];
    hit = unowned("x");
    assert hit is not None and hit.it.name == "y";
    assert ready() == [];
}

glob DATED: str = '{"project": {"name": "D", "start": "2027-01-04"}, "holidays": ["2027-01-11"], '
    '"people": ["bo"], "items": [{"name": "spec", "kind": "task", "estimate": 2}, {"name": '
    '"design", "kind": "task", "estimate": 3, "waits_for": ["spec"]}, {"name": "backend", "kind": '
    '"task", "estimate": 5, "waits_for": ["design"]}, {"name": "frontend", "kind": "task", '
    '"estimate": 4, "waits_for": [{"item": "design", "gap": 2, "reason": "cure"}]}, {"name": '
    '"docs", "kind": "task", "estimate": 1, "waits_for": ["spec"]}, {"name": "qa", "kind": "task", '
    '"estimate": 2, "waits_for": ["backend", "frontend"]}, {"name": "review", "kind": "approval", '
    '"approver": "bo", "waits_for": ["qa", "docs"]}, {"name": "launch", "kind": "milestone", '
    '"waits_for": ["review", "docs"]}]}';

test "the calendar skips weekends and holidays" {
    load_text(
        '{"project": {"name": "C", "start": "2027-01-02"}, "holidays": ["2027-01-05"], "items": '
        '[{"name": "a", "kind": "task", "estimate": 2}, {"name": "b", "kind": "task", "estimate": '
        '4, "waits_for": ["a"]}]}',
    );
    plan = make_schedule({});
    a = plan.slot("a");
    b = plan.slot("b");
    assert a is not None and b is not None;
    assert plan.start_day(a) == date(2027, 1, 4);
    assert plan.finish_day(a) == date(2027, 1, 6);
    assert plan.start_day(b) == date(2027, 1, 7);
    assert plan.finish_day(b) == date(2027, 1, 12);
}

test "the schedule gives the earliest dates, with gaps and holidays" {
    load_text(DATED);
    plan = make_schedule({});
    def span(called: str) -> tuple[str, str] {
        s = plan.slot(called);
        assert s is not None;
        return (plan.start_day(s).isoformat(), plan.finish_day(s).isoformat());
    }
    assert span("spec") == ("2027-01-04", "2027-01-05");
    assert span("design") == ("2027-01-06", "2027-01-08");
    assert span("backend") == ("2027-01-12", "2027-01-18");
    assert span("frontend") == ("2027-01-14", "2027-01-19");
    assert span("qa") == ("2027-01-20", "2027-01-21");
    assert span("review") == ("2027-01-22", "2027-01-22");
    assert span("launch") == ("2027-01-22", "2027-01-22");
    assert plan.end_day() == date(2027, 1, 22);
}

test "the longest chain is marked and the rest have slack" {
    load_text(DATED);
    plan = make_schedule({});
    critical = [s.it.name for s in plan.slots if s.critical()];
    assert critical == ["spec", "design", "frontend", "qa", "review", "launch"];
    assert plan.slot("backend").slack() == 1;
    assert plan.slot("docs").slack() == 10;
}

test "a slip that fits in the slack does not move the finish" {
    load_text(DATED);
    base = make_schedule({});
    after = make_schedule({"backend": 1});
    assert after.finish == base.finish;
    assert after.slot("backend").critical();
}

test "a slip past the slack moves the finish by what is left" {
    load_text(DATED);
    base = make_schedule({});
    after = make_schedule({"backend": 3});
    assert after.finish - base.finish == 2;
    assert after.end_day() == date(2027, 1, 26);
    assert not after.slot("frontend").critical();
}

test "done items are left out and hold nothing up" {
    load_text(DATED);
    set_done("spec", True);
    set_done("design", True);
    plan = make_schedule({});
    assert plan.slot("spec") is None;
    s = plan.slot("backend");
    assert s is not None and plan.start_day(s) == date(2027, 1, 4);
    assert plan.end_day() == date(2027, 1, 14);
}

test "a plan with a loop is refused, with the loop named, and does not hang" {
    load_text(
        '{"project": {"name": "L", "start": "2027-01-04"}, "items": [{"name": "a", "kind": "task", '
        '"estimate": 1, "waits_for": ["b"]}, {"name": "b", "kind": "task", "estimate": 1, '
        '"waits_for": ["a"]}, {"name": "c", "kind": "task", "estimate": 1}]}',
    );
    try {
        make_schedule({});
        assert False, "no error";
    } except PlanError as e {
        assert "a waits for b, b waits for a" in str(e);
    }
}

test "an empty plan has no finish" {
    load_text('{"project": {"name": "E", "start": "2027-01-04"}}');
    plan = make_schedule({});
    assert plan.slots == [] and plan.end_day() is None;
}

glob CLI_PLAN: str = '{"project": {"name": "C", "start": "2027-01-04"}, "people": ["ann"], '
    '"items": [{"name": "a", "kind": "task", "estimate": 1}, {"name": "b", "kind": "task", '
    '"estimate": 1, "waits_for": ["a"]}, {"name": "m", "kind": "milestone", "waits_for": ["b"]}]}';

test "the command line answers 0, 1 for a wrong plan or name, 2 for a wrong command line" {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "plan.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    assert run(["--file", path, "items"]) == 1;
    assert run(["--file", path, "init", "T", "2027-01-04"]) == 0;
    assert run(["--file", path, "init", "T", "2027-01-04"]) == 1;
    assert run(["--file", path, "add-task", "a", "--estimate", "2"]) == 0;
    assert run(["--file", path, "add-task", "b", "--estimate", "nope"]) == 2;
    assert run(["--file", path, "add-task", "b"]) == 2;
    assert run(["--file", path, "done", "zzz"]) == 1;
    assert run(["--file", path, "frobnicate"]) == 2;
    assert run(["--help"]) == 0;
    assert run(["schedule", "--help"]) == 0;
    assert run(["--file", path, "schedule", "--if", "a+2"]) == 0;
    assert run(["--file", path, "schedule", "--if", "a"]) == 2;
    assert run(["--file", path, "schedule", "--if", "zzz+2"]) == 1;
}

test "the command line refuses a loop and keeps the plan as it was" {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "loop.json");
    with open(path, "w") as f {
        f.write(CLI_PLAN);
    }
    assert run(["--file", path, "wait", "a", "m"]) == 1;
    assert run(["--file", path, "check"]) == 0;
    assert run(["--file", path, "done", "m"]) == 1;
    assert run(["--file", path, "assign", "m", "ann", "--lead"]) == 1;
}

test "every command ends on a plan file with a loop" {
    path = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "looped.json");
    with open(path, "w") as f {
        f.write(
            CLI_PLAN.replace(
                '"estimate": 1}, {"name": "b"', '"estimate": 1, "waits_for": ["m"]}, {"name": "b"'
            ),
        );
    }
    assert run(["--file", path, "check"]) == 1;
    for cmd in [
        ["items"],
        ["ready"],
        ["blocked-by", "a"],
        ["impact", "a"],
        ["unowned", "a"],
        ["show", "m"],
    ] {
        assert run(["--file", path] + cmd) == 0, " ".join(cmd);
    }
    assert run(["--file", path, "schedule"]) == 1;
}
