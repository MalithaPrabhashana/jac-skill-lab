import os;

glob LOOPED: str = """
{"project": {"name": "Looped", "start": "2027-01-04"},
 "people": ["ann"],
 "teams": [{"name": "eng", "members": ["ann"]}],
 "items": [
  {"name": "a", "kind": "task", "estimate": 1, "lead": "ann", "waits_for": [{"item": "c"}]},
  {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
  {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
  {"name": "m", "kind": "milestone", "waits_for": [{"item": "c"}]}
 ]}
""";

test "a small plan from the command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "small.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    assert execute(["init", "Small", "--start", "2027-01-04"] + f).code == 0;
    assert execute(["init", "Small", "--start", "2027-01-04"] + f).code
        == 1, "init overwrote a plan";
    for argv in [
        ["add-person", "ann"],
        ["add-team", "eng"],
        ["join", "ann", "eng"],
        ["add-task", "design", "--estimate", "2"],
        ["add-task", "build", "--estimate", "3"],
        ["add-approval", "ok", "--approver", "ann"],
        ["add-milestone", "launch"],
        ["assign", "design", "ann", "--as", "lead"],
        ["wait", "build", "design", "--gap", "1", "--reason", "needs 1 day to cure"],
        ["wait", "ok", "build"],
        ["wait", "launch", "ok"],
    ] {
        r = execute(argv + f);
        assert r.code == 0, f"{argv}: {r.err}";
    }
    r = execute(["blocked-by", "launch"] + f);
    assert r.code == 0 and len(r.out) == 3;
    assert r.out[0].startswith("ok ") and "1 step away" in r.out[0];
    assert r.out[2].startswith("design ") and "3 steps away" in r.out[2];
    r = execute(["schedule"] + f);
    assert r.code == 0;
    assert "project finishes Tue 2027-01-12, after 7 working days" in r.out, f"{r.out}";
    r = execute(["schedule", "--if", "design+2"] + f);
    assert r.code == 0;
    assert r.out[-1].startswith("the project finish moves by 2 working days"), r.out[-1];
    r = execute(["team", "eng"] + f);
    assert "leads 1 open item" in r.out[-1];
    r = execute(["unowned", "launch"] + f);
    assert r.out[0].startswith("build "), f"{r.out}";
}

test "exit statuses: 0 worked, 1 wrong plan or name, 2 wrong command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "status.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    assert execute(["items"] + f).code == 1, "a missing plan is a wrong plan";
    assert execute(["init", "S", "--start", "2027-01-04"] + f).code == 0;
    assert execute(["init", "S", "--start", "someday", "--force"] + f).code == 1;
    assert execute(["show", "nope"] + f).code == 1;
    assert execute(["done", "nope"] + f).code == 1;
    assert execute([]).code == 2;
    assert execute(["frobnicate"]).code == 2;
    assert execute(["add-task", "t"] + f).code == 2, "a task needs --estimate";
    assert execute(["add-task", "t", "--estimate", "-1"] + f).code == 2;
    assert execute(["schedule", "--if", "nothing-to-add"] + f).code == 2;
    assert execute(["--help"]).code == 0;
    assert execute(["schedule", "--help"]).code == 0;
}

test "a milestone cannot be marked done and takes nobody" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "milestone.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    execute(["init", "M", "--start", "2027-01-04"] + f);
    execute(["add-person", "ann"] + f);
    execute(["add-milestone", "launch"] + f);
    assert execute(["done", "launch"] + f).code == 1;
    assert execute(["assign", "launch", "ann", "--as", "lead"] + f).code == 1;
}

test "a wait that would make a loop is refused and named" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "refuse.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    execute(["init", "R", "--start", "2027-01-04"] + f);
    for n in ["a", "b", "c"] {
        execute(["add-task", n, "--estimate", "1"] + f);
    }
    assert execute(["wait", "b", "a"] + f).code == 0;
    assert execute(["wait", "c", "b"] + f).code == 0;
    r = execute(["wait", "a", "c"] + f);
    assert r.code == 1;
    assert "a -> c -> b -> a" in r.err[0], f"{r.err}";
    r = execute(["wait", "a", "a"] + f);
    assert r.code == 1 and "a -> a" in r.err[0];
    assert execute(["check"] + f).code == 0, "the refused wait was saved";
}

test "check reports every problem of a hand-edited plan" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "edited.json");
    with open(path, "w") as out {
        out.write(LOOPED.replace("\"lead\": \"ann\"", "\"lead\": \"ghost\""));
    }
    r = execute(["check", "--file", path]);
    assert r.code == 1;
    text = "\n".join(r.out);
    assert "lead 'ghost' is no person" in text, text;
    assert "loop: a -> c -> b -> a" in text, text;
    assert r.out[-1].endswith("2 problems"), text;
}

test "no command hangs or crashes on a plan with a loop" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "looped.json");
    with open(path, "w") as out {
        out.write(LOOPED);
    }
    f = ["--file", path];
    for argv in [
        ["items"],
        ["people"],
        ["teams"],
        ["show", "a"],
        ["person", "ann"],
        ["team", "eng"],
        ["blocked-by", "a"],
        ["blocked-by", "m"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "m"],
        ["check"],
    ] {
        r = execute(argv + f);
        assert r.code in [0, 1], f"{argv}: {r.code} {r.err}";
        assert not [e for e in r.err if "could not" in e], f"{argv} crashed: {r.err}";
    }
    r = execute(["schedule"] + f);
    assert r.code == 1 and "a -> c -> b -> a" in r.err[-1], f"{r.err}";
    r = execute(["blocked-by", "m"] + f);
    assert sorted([line.split()[0] for line in r.out]) == ["a", "b", "c"];
    assert execute(["unwait", "a", "c"] + f).code == 0, "the loop can be undone";
    assert execute(["check"] + f).code == 0;
    assert execute(["schedule"] + f).code == 0;
}
