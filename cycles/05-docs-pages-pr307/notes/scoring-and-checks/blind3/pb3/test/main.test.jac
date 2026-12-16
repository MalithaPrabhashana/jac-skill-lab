import json;

obj Result {
    has code: int,
        out: list[str],
        err: list[str];
}

def fresh(called: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], called);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def pb(path: str, args: list[str]) -> Result {
    out: list[str] = [];
    err: list[str] = [];
    code = run(["--file", path] + args, out, err);
    return Result(code=code, out=out, err=err);
}

def ok(path: str, args: list[str]) -> list[str] {
    r = pb(path, args);
    assert r.code == 0, f"{args}: exit {r.code}: {r.err}";
    return r.out;
}

def started(called: str) -> str {
    path = fresh(called);
    ok(path, ["init", "Deck", "--start", "2027-01-04"]);
    for p in ["ann", "bo"] {
        ok(path, ["add-person", p]);
    }
    ok(path, ["add-task", "pour", "2"]);
    ok(path, ["add-task", "frame", "3"]);
    ok(path, ["add-approval", "inspect", "bo"]);
    ok(path, ["add-milestone", "open"]);
    ok(path, ["wait", "frame", "pour", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(path, ["wait", "inspect", "frame"]);
    ok(path, ["wait", "open", "inspect"]);
    return path;
}

test "a plan made from the command line is kept and read back" {
    path = started("made.json");
    ok(path, ["add-team", "crew"]);
    ok(path, ["join", "ann", "crew"]);
    ok(path, ["assign", "pour", "ann", "--lead"]);
    ok(path, ["assign", "pour", "bo", "--helper"]);
    with open(path) as f {
        doc: dict[str, any] = json.load(f);
    }
    assert doc["project"] == "Deck" and doc["start"] == "2027-01-04";
    assert len(doc["items"]) == 4;
    out = ok(path, ["show", "frame"]);
    assert "  pour  [task, open]  (gap 2 working days; needs 2 days to cure)" in out;
    assert "  inspect  [approval, open]" in out;
    assert ok(path, ["person", "ann"])[1:] == ["teams: crew", "open items:", "  pour  task  lead"];
    assert ok(path, ["team", "crew"])[2] == "  ann  leads 1 open item";
}

test "exit status is 1 for a wrong plan or name and 2 for a wrong command line" {
    path = started("codes.json");
    assert pb(path, ["show", "nothing"]).code == 1;
    assert pb(path, ["add-task", "pour", "1"]).code == 1;
    assert pb(path, ["done", "open"]).code == 1;
    assert pb(path, ["assign", "inspect", "ann", "--lead"]).code == 1;
    assert pb(fresh("missing.json"), ["items"]).code == 1;
    assert pb(path, ["frobnicate"]).code == 2;
    assert pb(path, ["add-task", "x", "many"]).code == 2;
    assert pb(path, ["add-task", "x", "-1"]).code == 2;
    assert pb(path, ["assign", "pour", "ann"]).code == 2;
    assert pb(path, ["schedule", "--if", "pour"]).code == 2;
    assert pb(path, ["holiday", "2027-02-30"]).code == 2;
    assert pb(path, ["--help"]).code == 0;
    assert pb(path, ["schedule", "--help"]).code == 0;
}

test "a wait that would make a loop is refused, named, and not saved" {
    path = started("loop.json");
    with open(path) as f {
        before = f.read();
    }
    r = pb(path, ["wait", "pour", "open"]);
    assert r.code == 1;
    assert r.err == [
        "planboard: refused: if pour waited for open, the plan would loop: pour waits for open "
        "waits for inspect waits for frame waits for pour",
    ], f"{r.err}";
    assert pb(path, ["wait", "pour", "pour"]).code == 1;
    with open(path) as f {
        assert f.read() == before;
    }
}

test "chain questions answer from the command line" {
    path = started("chains.json");
    assert ok(path, ["blocked-by", "open"]) == [
        "inspect  1 step   approval  open",
        "frame    2 steps  task      open",
        "pour     3 steps  task      open",
    ];
    assert [line.split()[0] for line in ok(path, ["impact", "pour"])] == [
        "frame",
        "inspect",
        "open",
    ];
    assert [line.split()[0] for line in ok(path, ["ready"])] == ["pour"];
    assert ok(path, ["unowned", "open"])[0].startswith("frame  2 steps");
    ok(path, ["done", "pour"]);
    assert [line.split()[0] for line in ok(path, ["ready"])] == ["frame"];
}

test "schedule and a what-if from the command line" {
    path = started("sched.json");
    out = ok(path, ["schedule"]);
    assert out[0]
        == "Deck: starts Mon 2027-01-04, finishes Wed 2027-01-13, 8 working days", f"{out}";
    assert out[-1] == "* on the longest chain: no room to slip";
    out = ok(path, ["schedule", "--if", "pour+3"]);
    assert out[-1]
        == "the project finish moves 3 working days (5 calendar days), from Wed 2027-01-13 to Mon "
            "2027-01-18", f"{out}";
}

test "check reports a hand-edited plan's problems, and changes are refused until it is fixed" {
    path = started("hand.json");
    with open(path) as f {
        doc: dict[str, any] = json.load(f);
    }
    items: list[any] = doc["items"];
    pour: dict[str, any] = items[0];
    pour["waits"] = [{"on": "open", "gap": 0, "reason": ""}];
    gate: dict[str, any] = items[3];
    gate["lead"] = "ann";
    with open(path, "w") as f {
        f.write(json.dumps(doc));
    }
    r = pb(path, ["check"]);
    assert r.code == 1;
    assert "item open: a milestone has nobody assigned, and this one has people" in r.out;
    assert "loop: frame waits for pour waits for open waits for inspect waits for frame"
        in r.out, f"{r.out}";
    assert pb(path, ["add-person", "cy"]).code == 1;
    for args in [
        ["blocked-by", "open"],
        ["impact", "pour"],
        ["unowned", "open"],
        ["ready"],
        ["show", "pour"],
        ["items"],
    ] {
        r = pb(path, args);
        assert r.code == 0, f"{args}";
        assert "warning" in r.err[0];
    }
    r = pb(path, ["schedule"]);
    assert r.code == 1 and "loop" in r.err[-1], f"{r.err}";
}

test "check on a file that is not JSON says so" {
    path = fresh("broken.json");
    with open(path, "w") as f {
        f.write("{\"project\": ");
    }
    r = pb(path, ["check"]);
    assert r.code == 1 and "is not valid JSON" in r.err[0];
}
