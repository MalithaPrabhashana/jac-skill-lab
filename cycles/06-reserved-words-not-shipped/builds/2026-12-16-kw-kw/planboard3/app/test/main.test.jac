import os;
import json;
import tempfile;

test "a plan is built from the command line, with the right exit statuses" {
    path = os.path.join(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "plan.json");
    f = ["--file", path];
    assert run(f + ["items"]) == 1;
    assert run(f + ["init", "Apollo", "2027-01-04"]) == 0;
    assert run(f + ["init", "Apollo", "2027-01-04"]) == 1;
    assert run(f + ["add-person", "ann"]) == 0;
    assert run(f + ["add-task", "spec", "--estimate", "2"]) == 0;
    assert run(f + ["add-task", "build", "--estimate", "3"]) == 0;
    assert run(f + ["add-milestone", "launch"]) == 0;
    assert run(f + ["assign", "spec", "ann", "--as", "lead"]) == 0;
    assert run(f + ["wait", "build", "spec", "--gap", "2", "--reason", "cure"]) == 0;
    assert run(f + ["wait", "launch", "build"]) == 0;
    assert run(f + ["wait", "spec", "launch"]) == 1;
    assert run(f + ["done", "launch"]) == 1;
    assert run(f + ["show", "ghost"]) == 1;
    assert run(f + ["add-task", "x"]) == 2;
    assert run(f + ["add-task", "x", "--estimate", "many"]) == 2;
    assert run(f + ["frobnicate"]) == 2;
    assert run(f + ["schedule", "--if", "spec"]) == 2;
    assert run(f + ["init", "Other", "tomorrow"]) == 2;
    assert run(f + ["schedule", "--if", "spec+2"]) == 0;
    assert run(f + ["check"]) == 0;
    assert run(f + ["--help"]) == 0;
    assert run(f + ["schedule", "--help"]) == 0;
    doc: dict[str, any] = json.loads(open(path).read());
    rows: list[dict[str, any]] = doc["items"];
    assert [r["name"] for r in rows] == ["spec", "build", "launch"];
    assert rows[1]["waits_for"] == [{"item": "spec", "gap": 2, "reason": "cure"}];
}

test "no command hangs or crashes on a plan with a loop" {
    path = os.path.join(tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]), "loop.json");
    looped: dict[str, any] = {
        "project": "Loop",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [{"name": "eng", "members": ["ann"]}],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 1,
                "lead": "ann",
                "waits_for": [{"item": "c"}],
            },
            {"name": "b", "kind": "task", "estimate": 2, "waits_for": [{"item": "a"}]},
            {"name": "c", "kind": "task", "estimate": 3, "waits_for": [{"item": "b"}]},
            {"name": "m", "kind": "milestone", "waits_for": [{"item": "c"}, {"item": "n"}]},
            {"name": "n", "kind": "milestone", "waits_for": [{"item": "m"}]},
        ],
    };
    with open(path, "w") as out {
        out.write(json.dumps(looped));
    }
    f = ["--file", path];
    for args in [
        ["items"],
        ["people"],
        ["teams"],
        ["show", "a"],
        ["person", "ann"],
        ["team", "eng"],
        ["blocked-by", "m"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "m"],
    ] {
        assert run(f + args) == 0, f"{args} failed";
    }
    assert run(f + ["schedule"]) == 1;
    assert run(f + ["schedule", "--if", "a+1"]) == 1;
    assert run(f + ["check"]) == 1;
    assert run(f + ["wait", "a", "b"]) == 1;
    assert run(f + ["done", "a"]) == 0;
}
