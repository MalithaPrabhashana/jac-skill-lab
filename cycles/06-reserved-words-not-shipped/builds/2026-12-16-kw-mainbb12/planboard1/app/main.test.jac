import os;
import json;
import tempfile;

glob scratch: str = "";

def at(called: str) -> str {
    if not scratch {
        scratch = tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]);
    }
    return os.path.join(scratch, called);
}

def pb(path: str, args: list[str]) -> Outcome {
    return execute(["--file", path] + args);
}

def ok(path: str, args: list[str]) -> list[str] {
    got = pb(path, args);
    assert got.status == 0, f"{args}: {got.err}";
    return got.out;
}

def write_json(path: str, data: dict[str, any]) {
    with open(path, "w") as f {
        f.write(json.dumps(data));
    }
}

def shed(path: str) {
    ok(path, ["init", "Shed", "2027-01-04"]);
    for who in ["ann", "bo", "cy"] {
        ok(path, ["add-person", who]);
    }
    ok(path, ["add-team", "build"]);
    ok(path, ["join", "ann", "build"]);
    ok(path, ["join", "bo", "build"]);
    ok(path, ["add-task", "dig", "--estimate", "3"]);
    ok(path, ["add-task", "pour", "--estimate", "2"]);
    ok(path, ["add-task", "walls", "--estimate", "4"]);
    ok(path, ["add-approval", "permit", "--approver", "cy"]);
    ok(path, ["add-milestone", "handover"]);
    ok(path, ["assign", "dig", "ann", "--as", "lead"]);
    ok(path, ["assign", "dig", "bo"]);
    ok(path, ["wait", "dig", "permit"]);
    ok(path, ["wait", "pour", "dig"]);
    ok(path, ["wait", "walls", "pour", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(path, ["wait", "handover", "walls"]);
}

test "help explains itself and exits 0" {
    assert execute(["--help"]).status == 0;
    assert execute(["schedule", "--help"]).status == 0;
}

test "a wrong command line exits 2" {
    assert execute([]).status == 2;
    assert execute(["frobnicate"]).status == 2;
    assert execute(["add-task", "x"]).status == 2;
    assert execute(["add-task", "x", "--estimate", "many"]).status == 2;
    path = at("plan.json");
    shed(path);
    assert pb(path, ["schedule", "--if", "dig"]).status == 2;
}

test "a wrong plan or name exits 1" {
    path = at("plan.json");
    assert pb(path, ["items"]).status == 1;
    shed(path);
    assert pb(path, ["init", "Again", "2027-01-04"]).status == 1;
    assert pb(path, ["show", "nothing"]).status == 1;
    assert pb(path, ["add-person", "ann"]).status == 1;
    assert pb(path, ["assign", "dig", "cy", "--as", "lead"]).status == 1;
    assert pb(path, ["assign", "permit", "ann"]).status == 1;
    assert pb(path, ["assign", "handover", "ann"]).status == 1;
    assert pb(path, ["done", "handover"]).status == 1;
    assert pb(path, ["add-approval", "sign", "--approver", "nobody"]).status == 1;
    assert pb(path, ["holiday", "someday"]).status == 1;
}

test "the plan keeps what was added" {
    path = at("plan.json");
    shed(path);
    items = ok(path, ["items"]);
    assert len(items) == 5;
    assert items[0].split() == ["dig", "task", "3d", "open", "lead", "ann"];
    shown = "\n".join(ok(path, ["show", "walls"]));
    assert "pour (task, open), gap 2 working days: needs 2 days to cure" in shown;
    assert "handover (milestone, open)" in shown;
    person = "\n".join(ok(path, ["person", "bo"]));
    assert "teams: build" in person and "dig" in person and "helper" in person;
    team = ok(path, ["team", "build"]);
    assert team[-2].split() == ["ann", "leads", "1", "open", "item"];
    assert team[-1].split() == ["bo", "leads", "0", "open", "items"];
}

test "the chain commands answer from the command line" {
    path = at("plan.json");
    shed(path);
    blocked = ok(path, ["blocked-by", "handover"]);
    assert [line.split()[2] for line in blocked[1:]] == ["walls", "pour", "dig", "permit"];
    impact = ok(path, ["impact", "permit"]);
    assert [line.split()[2] for line in impact[1:]] == ["dig", "pour", "walls", "handover"];
    assert [line.split()[0] for line in ok(path, ["ready"])] == ["permit"];
    assert ok(path, ["unowned", "handover"])[0].startswith("walls ");
    ok(path, ["done", "permit"]);
    assert [line.split()[0] for line in ok(path, ["ready"])] == ["dig"];
}

test "schedule and schedule --if" {
    path = at("plan.json");
    shed(path);
    out = ok(path, ["schedule"]);
    assert out[-1] == "The project finishes Tue 2027-01-19";
    marked = [line.split()[1] for line in out if line.startswith("*  ")];
    assert marked == ["permit", "dig", "pour", "walls", "handover"];
    moved = ok(path, ["schedule", "--if", "pour+2"]);
    assert moved[-1]
        == "The project finishes Thu 2027-01-21 instead of Tue 2027-01-19: 2 working days later";
    ok(path, ["holiday", "2027-01-05"]);
    assert ok(path, ["schedule"])[-1] == "The project finishes Wed 2027-01-20";
}

test "a wait that would make a loop is refused and the loop is named" {
    path = at("plan.json");
    shed(path);
    got = pb(path, ["wait", "permit", "handover"]);
    assert got.status == 1;
    assert "permit -> handover -> walls -> pour -> dig -> permit" in got.err[0];
    selfish = pb(path, ["wait", "dig", "dig"]);
    assert selfish.status == 1 and "dig -> dig" in selfish.err[0];
    assert ok(path, ["check"])[0].endswith("no problems (5 items, 3 people, 1 team)");
}

test "check reports every problem in a hand-edited plan" {
    path = at("bad.json");
    write_json(
        path,
        {
            "project": "Bad",
            "start": "2027-01-04",
            "people": ["ann"],
            "teams": [{"name": "t", "members": ["ann", "ghost"]}],
            "items": [
                {
                    "name": "a",
                    "kind": "task",
                    "estimate": 2,
                    "lead": "nobody",
                    "waits_for": [{"item": "b"}],
                },
                {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
                {"name": "c", "kind": "approval", "estimate": 3},
                {"name": "d", "kind": "approval", "approver": "ann", "estimate": 1},
                {"name": "m", "kind": "milestone", "lead": "ann", "waits_for": [{"item": "zz"}]},
            ],
        },
    );
    got = pb(path, ["check"]);
    assert got.status == 1;
    findings = "\n".join(got.out);
    assert "loop: a -> b -> a" in findings;
    assert "approval 'c' has no approver" in findings;
    assert "approval 'c' has an estimate" in findings;
    assert "approval 'd' has an estimate" in findings;
    assert "milestone 'm' has people on it (ann)" in findings;
    assert "'nobody' as lead, who is not in the plan" in findings;
    assert "'ghost', who is not in the plan" in findings;
    assert "waits for 'zz', which is not in the plan" in findings;
    assert got.out[-1].endswith("8 problems");
}

test "no command hangs or crashes on a plan with loops" {
    path = at("loop.json");
    write_json(
        path,
        {
            "project": "Loop",
            "start": "2027-01-04",
            "people": ["ann"],
            "items": [
                {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "c"}]},
                {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
                {"name": "c", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
                {"name": "m", "kind": "milestone", "waits_for": [{"item": "m"}, {"item": "c"}]},
                {"name": "z", "kind": "task", "estimate": 1, "waits_for": [{"item": "m"}]},
            ],
        },
    );
    for args in [
        ["items"],
        ["show", "m"],
        ["blocked-by", "z"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "z"],
        ["person", "ann"],
    ] {
        got = pb(path, args);
        assert got.status == 0, f"{args}: {got.err}";
        assert "check" in got.err[0];
    }
    blocked = ok(path, ["blocked-by", "z"]);
    assert [line.split()[2] for line in blocked[1:]] == ["m", "c", "b", "a"];
    schedule = pb(path, ["schedule"]);
    assert schedule.status == 1 and "a -> c -> b -> a" in schedule.err[-1];
    assert pb(path, ["add-person", "bo"]).status == 1;
    findings = pb(path, ["check"]);
    assert findings.status == 1;
    assert findings.out[:2] == [
        "loop: a -> c -> b -> a (each waits for the next)",
        "loop: m waits for itself (m -> m)",
    ];
}

test "a file that is not a plan is reported, not crashed on" {
    path = at("junk.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    assert pb(path, ["check"]).status == 1;
    assert pb(path, ["items"]).status == 1;
    write_json(path, {"items": "lots", "people": [1, 2], "start": "soon"});
    got = pb(path, ["check"]);
    assert got.status == 1 and len(got.out) == 6;
    assert pb(path, ["schedule"]).status == 1;
}
