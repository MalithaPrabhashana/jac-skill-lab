import os;

test "a plan is built and questioned through the command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "flow.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    steps = [
        ["init", "Site", "--start", "2027-01-04"],
        ["add", "person", "ann"],
        ["add", "person", "cy"],
        ["add", "team", "web"],
        ["join", "ann", "web"],
        ["add", "holiday", "2027-01-06"],
        ["add", "task", "design", "--estimate", "3"],
        ["add", "task", "pour", "--estimate", "2"],
        ["add", "approval", "sign", "--approver", "cy"],
        ["add", "milestone", "launch"],
        ["assign", "design", "ann", "--lead"],
        ["wait", "pour", "design"],
        ["wait", "sign", "pour", "--gap", "2", "--reason", "needs 2 days to cure"],
        ["wait", "launch", "sign"],
    ];
    for s in steps {
        o = run_cli(f + s);
        assert o.code == 0, f"{s}: {o.err}";
    }
    o = run_cli(f + ["blocked-by", "launch"]);
    assert o.code == 0 and len(o.out) == 3, f"{o.out}";
    assert o.out[0].split() == ["1", "step", "sign", "approval", "open"], f"{o.out}";
    o = run_cli(f + ["unowned", "launch"]);
    assert o.out[0].startswith("pour (task, 2 steps away)"), f"{o.out}";
    o = run_cli(f + ["ready"]);
    assert [line.split()[0] for line in o.out] == ["design"], f"{o.out}";
    o = run_cli(f + ["show", "sign"]);
    text = "\n".join(o.out);
    assert "pour [open], gap 2 working days, reason: needs 2 days to cure" in text, text;
    o = run_cli(f + ["show", "team", "web"]);
    assert "ann  leads 1 open item" in "\n".join(o.out), f"{o.out}";
    o = run_cli(f + ["schedule"]);
    text = "\n".join(o.out);
    assert "Project finishes Thu 2027-01-14, after 8 working days." in text, text;
    o = run_cli(f + ["schedule", "--if", "pour+3"]);
    text = "\n".join(o.out);
    assert "moves 3 working days later: from Thu 2027-01-14 to Tue 2027-01-19" in text, text;
    run_cli(f + ["done", "design"]);
    o = run_cli(f + ["ready"]);
    assert [line.split()[0] for line in o.out] == ["pour"], f"{o.out}";
    o = run_cli(f + ["check"]);
    assert o.code == 0, f"{o.out}";
}

test "exit status is 1 for a wrong plan or name, 2 for a wrong command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "codes.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    assert run_cli(f + ["list"]).code == 1, "no plan yet";
    assert run_cli(f + ["init", "P", "--start", "2027-01-04"]).code == 0;
    assert run_cli(f + ["init", "P", "--start", "2027-01-04"]).code == 1, "plan exists";
    assert run_cli(f + ["add", "milestone", "m"]).code == 0;
    assert run_cli(f + ["show", "nope"]).code == 1;
    assert run_cli(f + ["done", "m"]).code == 1, "a milestone is never marked by hand";
    assert run_cli(f + ["frobnicate"]).code == 2;
    assert run_cli(f + ["add", "task", "t"]).code == 2, "a task needs an estimate";
    assert run_cli(f + ["add", "task", "t", "--estimate", "two"]).code == 2;
    assert run_cli(f + ["show"]).code == 2;
    assert run_cli(f + ["list", "--wat"]).code == 2;
    h = run_cli(f + ["schedule", "--help"]);
    assert h.code == 0 and h.out[0].startswith("Usage: planboard schedule"), f"{h.out}";
    assert run_cli(["--help"]).code == 0;
}

test "a wait that makes a loop is refused and the loop is named" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "loop.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    run_cli(f + ["init", "P", "--start", "2027-01-04"]);
    for n in ["a", "b", "c"] {
        run_cli(f + ["add", "task", n, "--estimate", "1"]);
    }
    run_cli(f + ["wait", "b", "a"]);
    run_cli(f + ["wait", "c", "b"]);
    o = run_cli(f + ["wait", "a", "c"]);
    assert o.code == 1, f"{o.err}";
    assert "a -> c -> b -> a" in "\n".join(o.err), f"{o.err}";
    o = run_cli(f + ["wait", "a", "a"]);
    assert o.code == 1 and "a -> a" in "\n".join(o.err);
    o = run_cli(f + ["impact", "a"]);
    assert len(o.out) == 2, "the refused waits were not saved";
}

test "check reports every problem of a hand-edited plan, and no command hangs on its loop" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "bad.json");
    with open(path, "w") as out {
        out.write(
            '{"project": "Bad", "start": "2027-01-04", "people": ["ann"], "items": [{"name": "x", '
            '"kind": "task", "estimate": 1}, {"name": "y", "kind": "task", "estimate": 1}, '
            '{"name": "ok", "kind": "approval"}, {"name": "ok2", "kind": "approval", "approver": '
            '"ann", "estimate": 1}, {"name": "m", "kind": "milestone", "lead": "ann"}], "waits": '
            '[{"item": "x", "on": "y"}, {"item": "y", "on": "x"}, {"item": "m", "on": "zed"}]}',
        );
    }
    f = ["--file", path];
    o = run_cli(f + ["check"]);
    text = "\n".join(o.out);
    assert o.code == 1, text;
    assert "loop: x -> y -> x" in text, text;
    assert "approval 'ok' has no approver" in text, text;
    assert "approval 'ok2' has an estimate" in text, text;
    assert "milestone 'm' has people" in text, text;
    assert "'zed', which is not in the plan" in text, text;
    for cmd in [
        ["blocked-by", "x"],
        ["impact", "y"],
        ["ready"],
        ["unowned", "x"],
        ["list"],
        ["show", "x"],
    ] {
        assert run_cli(f + cmd).code == 0, f"{cmd}";
    }
    s = run_cli(f + ["schedule"]);
    assert s.code == 1 and "x -> y -> x" in "\n".join(s.err), f"{s.err}";
    assert run_cli(f + ["add", "person", "bo"]).code == 1, "a plan with problems is not changed";
}
