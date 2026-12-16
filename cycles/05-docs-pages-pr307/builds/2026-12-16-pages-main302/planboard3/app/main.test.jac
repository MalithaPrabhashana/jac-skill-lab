def plan_file(called: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], called);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def ok(path: str, words: list[str]) -> list[str] {
    (code, lines) = run(words + ["--file", path]);
    assert code == 0, f"{words}: status {code}";
    return lines;
}

def refused(path: str, words: list[str]) -> str {
    try {
        run(words + ["--file", path]);
    } except PlanError as e {
        return str(e);
    }
    raise AssertionError(f"{words} was not refused");
}

def usage_status(words: list[str]) -> int {
    try {
        run(words);
    } except SystemExit as e {
        return int(e.code);
    }
    return 0;
}

def house(path: str) {
    ok(path, ["init", "House", "--start", "2027-01-04"]);
    for who in ["ann", "bo"] {
        ok(path, ["add", "person", who]);
    }
    ok(path, ["add", "task", "plaster", "--days", "3"]);
    ok(path, ["add", "task", "paint", "--days", "2"]);
    ok(path, ["add", "approval", "inspect", "--approver", "bo"]);
    ok(path, ["add", "milestone", "moved-in"]);
    ok(path, ["assign", "plaster", "ann"]);
    ok(path, ["wait", "paint", "plaster", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(path, ["wait", "inspect", "paint"]);
    ok(path, ["wait", "moved-in", "inspect"]);
}

test "a plan is kept in its file between commands" {
    path = plan_file("main-kept.json");
    house(path);
    lines = ok(path, ["show", "paint"]);
    assert "  plaster  task       open  (gap 2 working days, \"needs 2 days to cure\")" in lines;
    assert ok(path, ["blocked-by", "moved-in"]) == [
        "moved-in waits on 3 items (3 open), nearest first:",
        "    1 step  inspect  approval   open  approver bo",
        "   2 steps  paint    task       open  no lead",
        "   3 steps  plaster  task       open  lead ann",
    ];
    assert ok(path, ["unowned", "moved-in"])[0].startswith("paint (task, 2 steps back)");
}

test "the schedule and a what-if come from the file" {
    path = plan_file("main-schedule.json");
    house(path);
    lines = ok(path, ["schedule"]);
    assert lines[-2] == "project finishes Wed 2027-01-13, after 8 working days";
    lines = ok(path, ["schedule", "--if", "paint+2"]);
    assert lines[-2].endswith("2 working days later (2 calendar days)"), lines[-2];
}

test "a wait that makes a loop is refused, and the file is unchanged" {
    path = plan_file("main-loop.json");
    house(path);
    with open(path) as f {
        before = f.read();
    }
    message = refused(path, ["wait", "plaster", "moved-in"]);
    assert "plaster -> moved-in -> inspect -> paint -> plaster" in message, message;
    with open(path) as f {
        assert f.read() == before;
    }
}

test "wrong names are refused with status 1" {
    path = plan_file("main-names.json");
    house(path);
    assert "no item named 'nope'" in refused(path, ["show", "nope"]);
    assert "no person named 'zed'" in refused(path, ["assign", "paint", "zed"]);
    assert "milestone" in refused(path, ["done", "moved-in"]);
    assert main(["show", "nope", "--file", path]) == 1;
    assert main(["items", "--file", plan_file("main-none.json")]) == 1;
}

test "a wrong command line ends with status 2" {
    assert usage_status([]) == 2;
    assert usage_status(["fly"]) == 2;
    assert usage_status(["add", "task", "x"]) == 2;
    assert usage_status(["add", "task", "x", "--days", "zero"]) == 2;
    assert usage_status(["schedule", "--if", "paint"]) == 2;
    assert usage_status(["init", "P", "--start", "2027-02-30"]) == 2;
    assert usage_status(["--help"]) == 0;
}

test "check reports every problem of a hand-edited plan, loops included" {
    path = plan_file("main-check.json");
    with open(path, "w") as f {
        f.write(
            '{"project": "P", "start": "2027-01-04", "people": ["ann"], "items": ['
                + '{"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]}, '
                + '{"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]}, '
                + '{"name": "ok", "kind": "approval"}, '
                + '{"name": "m", "kind": "milestone", "lead": "ann", "waits_for": [{"item": '
                    '"ghost"}]}]}',
        );
    }
    (code, lines) = run(["check", "--file", path]);
    assert code == 1;
    assert lines[1:] == [
        "  approval 'ok': has no approver: an approval has exactly one",
        "  milestone 'm': has people (lead ann): a milestone has nobody assigned",
        "  milestone 'm': waits for 'ghost', which is no item",
        "  loop: a -> b -> a (each waits for the next)",
    ];
}

test "every command finishes on a plan with a loop" {
    path = plan_file("main-loopy.json");
    with open(path, "w") as f {
        f.write(
            '{"project": "P", "start": "2027-01-04", "people": ["ann"], "items": ['
                + '{"name": "a", "kind": "task", "estimate": 1, "lead": "ann", "waits_for": '
                    '[{"item": "c"}]}, '
                + '{"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]}, '
                + '{"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}, '
                    '{"item": "m"}]}, '
                + '{"name": "m", "kind": "milestone", "waits_for": [{"item": "n"}]}, '
                + '{"name": "n", "kind": "milestone", "waits_for": [{"item": "m"}]}]}',
        );
    }
    for words in [
        ["items"],
        ["show", "a"],
        ["show", "m"],
        ["blocked-by", "a"],
        ["impact", "a"],
        ["impact", "m"],
        ["ready"],
        ["unowned", "a"],
        ["person", "ann"],
    ] {
        ok(path, words);
    }
    assert "loop" in refused(path, ["schedule"]);
    (code, lines) = run(["check", "--file", path]);
    assert code == 1 and len(lines) == 3;
}
