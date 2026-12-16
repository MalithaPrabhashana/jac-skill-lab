glob DIR: str = os.environ.get("NEOJAC_TEST_DIR", ".");

def fresh_plan(called: str) -> str {
    path = os.path.join(DIR, called);
    if os.path.exists(path) {
        os.remove(path);
    }
    assert main(["init", "t", "--start", "2027-01-04", "--file", path]) == 0;
    return path;
}

def status_of(argv: list[str]) -> int {
    try {
        return main(argv);
    } except SystemExit as e {
        code: int = e.code;
        return code;
    }
}

test "commands that work exit 0" {
    path = fresh_plan("ok.json");
    for argv in [
        ["add-person", "ann"],
        ["add-task", "a", "2"],
        ["add-task", "b", "1"],
        ["add-milestone", "m"],
        ["wait", "b", "a", "--gap", "1", "--reason", "dry"],
        ["wait", "m", "b"],
        ["assign", "ann", "a", "--lead"],
        ["blocked-by", "m"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "m"],
        ["schedule"],
        ["schedule", "--if", "a+2"],
        ["check"],
    ] {
        assert status_of(argv + ["--file", path]) == 0, f"{argv}";
    }
}

test "a wrong plan or name exits 1" {
    path = fresh_plan("names.json");
    main(["add-task", "a", "1", "--file", path]);
    main(["add-task", "b", "1", "--file", path]);
    main(["wait", "b", "a", "--file", path]);
    assert status_of(["show", "nope", "--file", path]) == 1;
    assert status_of(["wait", "a", "b", "--file", path]) == 1, "a loop is refused";
    assert status_of(["wait", "a", "a", "--file", path]) == 1, "a wait on itself is refused";
    assert status_of(["items", "--file", os.path.join(DIR, "missing.json")]) == 1;
}

test "a wrong command line exits 2" {
    path = fresh_plan("usage.json");
    assert status_of(["frobnicate"]) == 2;
    assert status_of(["add-task", "a", "many", "--file", path]) == 2;
    assert status_of(["schedule", "--if", "a", "--file", path]) == 2;
    assert status_of(["assign", "ann", "a", "--file", path]) == 2;
}

test "check reports a loop in a hand-edited plan and exits 1, and nothing hangs" {
    path = os.path.join(DIR, "loop.json");
    with open(path, "w") as fh {
        fh.write(
            '{"project": "l", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
            '"estimate": 1, "waits": [{"on": "b"}]}, {"name": "b", "kind": "task", "estimate": 1, '
            '"waits": [{"on": "a"}]}]}',
        );
    }
    assert status_of(["check", "--file", path]) == 1;
    assert status_of(["schedule", "--file", path]) == 1;
    for argv in [
        ["blocked-by", "a"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "a"],
        ["show", "a"],
        ["items"],
    ] {
        assert status_of(argv + ["--file", path]) == 0, f"{argv}";
    }
}
