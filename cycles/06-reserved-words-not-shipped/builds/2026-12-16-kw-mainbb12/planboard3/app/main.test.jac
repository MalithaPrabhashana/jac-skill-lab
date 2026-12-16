test "a plan built from the command line answers the chain and schedule questions" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "built.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    steps = [
        ["init", "garage", "--start", "2026-01-05"],
        ["add-person", "ann"],
        ["add-person", "cy"],
        ["add-team", "build"],
        ["join", "ann", "build"],
        ["add-task", "dig", "--estimate", "3"],
        ["add-task", "pour", "--estimate", "2"],
        ["add-approval", "permit", "--approver", "cy"],
        ["add-milestone", "slab"],
        ["add-task", "frame", "--estimate", "4"],
        ["assign", "dig", "ann"],
        ["wait", "pour", "dig", "--gap", "2", "--reason", "needs 2 days to cure"],
        ["wait", "pour", "permit"],
        ["wait", "slab", "pour"],
        ["wait", "frame", "slab"],
        ["add-holiday", "2026-01-12"],
    ];
    for argv in steps {
        out: list[str] = [];
        err: list[str] = [];
        code = run_cli(["--file", path] + argv, out, err);
        assert code == 0, f"{argv}: {code} {err}";
    }
    out: list[str] = [];
    err: list[str] = [];
    assert run_cli(["--file", path, "blocked-by", "frame"], out, err) == 0;
    assert [line.split()[2] for line in out] == ["slab", "pour", "dig", "permit"], f"got {out}";
    out = [];
    assert run_cli(["--file", path, "unowned", "frame"], out, err) == 0;
    assert "pour" in out[0], f"got {out}";
    out = [];
    assert run_cli(["--file", path, "ready"], out, err) == 0;
    assert [line.split()[0] for line in out] == ["dig", "permit"], f"got {out}";
    out = [];
    assert run_cli(["--file", path, "schedule"], out, err) == 0;
    assert out[0]
        == "garage: starts Mon 2026-01-05, finishes Tue 2026-01-20, 11 working days in all", out[0];
    out = [];
    assert run_cli(["--file", path, "schedule", "--if", "dig+1"], out, err) == 0;
    assert out[-1].startswith("the project finish moves 1 working day later"), out[-1];
    out = [];
    assert run_cli(["--file", path, "person", "ann"], out, err) == 0;
    assert out == ["ann", "teams: build", "open items:", "  dig  task  lead"], f"got {out}";
}

test "exit status is 1 for a wrong name and 2 for a wrong command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "status.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    out: list[str] = [];
    err: list[str] = [];
    assert run_cli(["--file", path, "items"], out, err) == 1;
    assert run_cli(["--file", path, "init", "p", "--start", "2026-01-05"], out, err) == 0;
    assert run_cli(["--file", path, "init", "p", "--start", "2026-01-05"], out, err) == 1;
    assert run_cli(["--file", path, "show", "nothing"], out, err) == 1;
    assert run_cli(["--file", path, "add-task", "t"], out, err) == 2;
    assert run_cli(["--file", path, "add-task", "t", "--estimate", "0"], out, err) == 2;
    assert run_cli(["--file", path, "frobnicate"], out, err) == 2;
    assert run_cli(["--file", path, "schedule", "--if", "t"], out, err) == 2;
    assert run_cli(["--file", path, "add-milestone", "m"], out, err) == 0;
    assert run_cli(["--file", path, "done", "m"], out, err) == 1;
    assert run_cli(["--help"], out, err) == 0;
    assert run_cli(["schedule", "--help"], out, err) == 0;
}

test "a wait that would make a loop is refused and named" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "refused.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    out: list[str] = [];
    err: list[str] = [];
    assert run_cli(["--file", path, "init", "p", "--start", "2026-01-05"], out, err) == 0;
    for n in ["a", "b", "c"] {
        assert run_cli(["--file", path, "add-task", n, "--estimate", "1"], out, err) == 0;
    }
    assert run_cli(["--file", path, "wait", "b", "a"], out, err) == 0;
    assert run_cli(["--file", path, "wait", "c", "b"], out, err) == 0;
    err = [];
    assert run_cli(["--file", path, "wait", "a", "c"], out, err) == 1;
    assert err == [
        "planboard: a cannot wait for c: that would make a loop: a -> c -> b -> a",
    ], f"got {err}";
    assert run_cli(["--file", path, "wait", "a", "a"], out, err) == 1;
    out = [];
    assert run_cli(["--file", path, "check"], out, err) == 0;
    assert out == [f"no problems found in {path}"];
}

test "check names every loop in a hand-edited plan, and no command hangs on one" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "looped.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    with open(path, "w") as fh {
        fh.write("""{"project": "p", "start": "2026-01-05", "people": [],
            "items": [{"name": "a", "kind": "task", "estimate": 1, "waits": [{"for": "c"}]},
                      {"name": "b", "kind": "task", "estimate": 1, "waits": [{"for": "a"}]},
                      {"name": "c", "kind": "task", "estimate": 1, "waits": [{"for": "b"}]},
                      {"name": "m", "kind": "milestone", "waits": [{"for": "m"}, {"for": "a"}]},
                      {"name": "ok", "kind": "approval", "estimate": 1}]}""");
    }
    out: list[str] = [];
    err: list[str] = [];
    assert run_cli(["--file", path, "check"], out, err) == 1;
    assert out == [
        "approval 'ok' has an estimate: an approval always takes 1 working day",
        "approval 'ok' has no approver",
        "loop: a -> c -> b -> a (each waits for the next)",
        "loop: m -> m (each waits for the next)",
        f"4 problem(s) found in {path}",
    ], f"got {out}";
    for argv in [
        ["items"],
        ["show", "m"],
        ["blocked-by", "m"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "m"],
        ["person", "x"],
        ["schedule"],
        ["schedule", "--if", "a+1"],
    ] {
        code = run_cli(["--file", path] + argv, [], []);
        assert code in [0, 1], f"{argv}: {code}";
    }
    err = [];
    assert run_cli(["--file", path, "schedule"], [], err) == 1;
    assert "a -> c -> b -> a" in err[-1], f"got {err}";
    assert run_cli(["--file", path, "add-person", "x"], [], []) == 1;
}
