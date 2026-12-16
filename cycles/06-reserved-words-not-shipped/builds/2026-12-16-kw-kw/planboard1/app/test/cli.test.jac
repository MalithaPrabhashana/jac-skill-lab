test "a plan is made, changed and read back through the command line" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan-0-{os.getpid()}.json");
    if os.path.exists(f) {
        os.remove(f);
    }
    steps = [
        ["init", "Rocket", "--start", "2027-01-04"],
        ["add", "person", "ann"],
        ["add", "person", "cy"],
        ["add", "team", "eng"],
        ["join", "ann", "eng"],
        ["add", "task", "design", "--estimate", "3"],
        ["add", "task", "build", "--estimate", "5"],
        ["add", "approval", "signoff", "--approver", "cy"],
        ["add", "milestone", "launch"],
        ["assign", "ann", "design", "--lead"],
        ["wait", "build", "design", "--gap", "2", "--reason", "needs 2 days to cure"],
        ["wait", "signoff", "build"],
        ["wait", "launch", "signoff"],
        ["holiday", "add", "2027-01-06"],
    ];
    for args in steps {
        r = run(["--file", f] + args);
        assert r.status == 0, f"{args}: {r.err}";
    }
    r = run(["--file", f, "show", "build"]);
    assert r.status == 0;
    text = "\n".join(r.out);
    assert "design (task, open), gap 2 working days, reason: needs 2 days to cure" in text, text;
    assert "signoff (approval, open)" in text, text;
    r = run(["--file", f, "person", "ann"]);
    assert r.out == ["ann", "teams: eng", "open items:", "  design  task  lead"], str(r.out);
    r = run(["--file", f, "team", "eng"]);
    assert r.out == ["eng", "members:", "  ann  leads 1 open item"], str(r.out);
    r = run(["--file", f, "blocked-by", "launch"]);
    assert r.out[1:] == [
        "  1 step   signoff  approval  open",
        "  2 steps  build    task      open",
        "  3 steps  design   task      open",
    ], str(r.out);
    r = run(["--file", f, "unowned", "launch"]);
    assert r.out[0].startswith("build:"), str(r.out);
    r = run(["--file", f, "ready"]);
    assert len(r.out) == 1 and r.out[0].startswith("design"), str(r.out);
    r = run(["--file", f, "schedule"]);
    assert r.status == 0;
    assert r.out[0]
        == "Rocket: starts Mon 2027-01-04, finishes Tue 2027-01-19, 11 working days", r.out[0];
    r = run(["--file", f, "schedule", "--if", "design+2"]);
    assert r.out[-1].startswith("the project finish moves 2 working days later"), r.out[-1];
    r = run(["--file", f, "check"]);
    assert r.status == 0 and r.out == [f"{f}: no problems found"], str(r.out);
}

test "exit status 2 for a wrong command line, 1 for a wrong plan or name" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan-1-{os.getpid()}.json");
    if os.path.exists(f) {
        os.remove(f);
    }
    assert run(["--file", f, "list", "items"]).status == 1;
    assert run(["--file", f, "init", "P"]).status == 2;
    assert run(["--file", f, "init", "P", "--start", "tomorrow"]).status == 2;
    assert run(["--file", f, "init", "P", "--start", "2027-01-04"]).status == 0;
    assert run(["--file", f, "init", "P", "--start", "2027-01-04"]).status == 1;
    assert run(["--file", f, "frobnicate"]).status == 2;
    assert run(["--file", f]).status == 2;
    assert run(["--file", f, "add", "task", "x"]).status == 2;
    assert run(["--file", f, "add", "task", "x", "--estimate", "two"]).status == 2;
    assert run(["--file", f, "add", "task", "x", "--estimate", "2", "--loud"]).status == 2;
    assert run(["--file", f, "show"]).status == 2;
    assert run(["--file", f, "show", "nothing"]).status == 1;
    assert run(["--file", f, "add", "approval", "a", "--approver", "nobody"]).status == 1;
    assert run(["--file", f, "add", "milestone", "m"]).status == 0;
    assert run(["--file", f, "done", "m"]).status == 1;
    assert run(["--file", f, "schedule", "--if", "m"]).status == 2;
    assert run(["--file", f, "schedule", "--if", "ghost+1"]).status == 1;
}

test "help for planboard and for each command" {
    r = run(["--help"]);
    assert r.status == 0 and r.out[0].startswith("planboard");
    for c in commands() {
        assert c.name in "\n".join(r.out), c.name;
        h = run([c.name, "--help"]);
        assert h.status == 0 and h.out[0].startswith("usage: planboard " + c.name), str(h.out);
    }
}

test "a refused loop leaves the plan file as it was" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan-2-{os.getpid()}.json");
    if os.path.exists(f) {
        os.remove(f);
    }
    for args in [
        ["init", "P", "--start", "2027-01-04"],
        ["add", "task", "a", "--estimate", "1"],
        ["add", "task", "b", "--estimate", "1"],
        ["add", "task", "c", "--estimate", "1"],
        ["wait", "a", "b"],
        ["wait", "b", "c"],
    ] {
        assert run(["--file", f] + args).status == 0;
    }
    before = "";
    with open(f) as fh {
        before = fh.read();
    }
    r = run(["--file", f, "wait", "c", "a"]);
    assert r.status == 1;
    assert "c -> a -> b -> c" in r.err[0], str(r.err);
    with open(f) as fh {
        assert fh.read() == before;
    }
}

test "a hand-edited plan with problems: check reports, questions answer, changes are refused" {
    f = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan-3-{os.getpid()}.json");
    if os.path.exists(f) {
        os.remove(f);
    }
    with open(f, "w") as fh {
        fh.write(
            '{"project": "P", "start": "2027-01-04", "people": [{"name": "ann"}],'
                + ' "items": [{"name": "a", "kind": "task", "estimate": 1}, {"name": "b", "kind": '
                    '"task", "estimate": 1},'
                + ' {"name": "s", "kind": "approval", "estimate": 2}, {"name": "m", "kind": '
                    '"milestone", "lead": "ann"}],'
                + ' "waits": [{"item": "a", "on": "b"}, {"item": "b", "on": "a"}, {"item": "m", '
                    '"on": "x"}]}',
        );
    }
    r = run(["--file", f, "check"]);
    assert r.status == 1;
    assert r.out[0] == f"{f}: 5 problems", str(r.out);
    for args in [
        ["blocked-by", "a"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "a"],
        ["list", "items"],
        ["show", "a"],
    ] {
        q = run(["--file", f] + args);
        assert q.status == 0, f"{args}: {q.err}";
        assert "warning" in q.err[0];
    }
    assert run(["--file", f, "schedule"]).status == 1;
    assert run(["--file", f, "add", "person", "bob"]).status == 1;
    with open(f, "w") as fh {
        fh.write("{ not json");
    }
    assert run(["--file", f, "check"]).status == 1;
    assert run(["--file", f, "ready"]).status == 1;
}
