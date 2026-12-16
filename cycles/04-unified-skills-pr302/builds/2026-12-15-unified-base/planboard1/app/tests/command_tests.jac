"""Tests of the commands end to end: what they print, what they save, and their exit status."""
import os;
import json;

glob plan_path: str = "";

def run(words: list[str]) -> Outcome;

def ok(words: list[str]) -> list[str];

def fresh_plan;

def write_plan(doc: dict[str, any]);

test "help explains the tool and each command" {
    result = execute(["--help"]);
    assert result.code == 0 and "Commands:" in result.out;
    result = execute(["schedule", "--help"]);
    assert result.code == 0 and result.out[0].startswith("Usage: planboard [--file PLAN] schedule");
}

test "a wrong command line exits 2" {
    fresh_plan();
    assert run(["frobnicate"]).code == 2;
    assert run([]).code == 2;
    assert run(["show"]).code == 2;
    assert run(["add-task", "x", "many"]).code == 2;
    assert run(["schedule", "--when", "now"]).code == 2;
    assert run(["schedule", "--if", "build"]).code == 2;
    assert run(["assign", "build", "ann", "--as", "boss"]).code == 2;
}

test "a wrong plan or name exits 1" {
    fresh_plan();
    assert run(["show", "nothing"]).code == 1;
    assert run(["add-person", "ann"]).code == 1;
    assert run(["done", "launch"]).code == 1;
    assert run(["assign", "launch", "ann"]).code == 1;
    assert run(["init", "Again"]).code == 1;
    result = execute(["--file", plan_path + ".missing", "items"]);
    assert result.code == 1 and "no plan" in result.err[0];
}

test "the plan is saved and read back with everything in it" {
    fresh_plan();
    shown = ok(["show", "build"]);
    assert "  spec  gap 2d  (needs 2 days to cure)  [open]" in shown, f"got {shown}";
    assert "  signoff  [open]" in shown;
    assert ok(["person", "ann"]) == [
        "ann",
        "teams: eng",
        "open items (1):",
        "  spec                 task      lead",
    ];
    assert ok(["team", "eng"]) == [
        "eng",
        "members (1):",
        "  ann                  leads 1 open item",
    ];
    assert len(ok(["items"])) == 4;
}

test "a milestone is done when what it waits for is done" {
    fresh_plan();
    for called in ["spec", "build", "signoff"] {
        ok(["done", called]);
    }
    assert "launch: milestone, done" in ok(["show", "launch"]);
}

test "a wait that would make a loop is refused, and the loop named" {
    fresh_plan();
    result = run(["wait", "spec", "launch"]);
    assert result.code == 1;
    assert "spec waits for launch, launch waits for signoff, signoff waits for build, build waits "
        "for spec"
        in result.err[0], result.err[0];
    assert run(["wait", "spec", "spec"]).code == 1;
    assert "spec" not in "".join(ok(["show", "launch"])[3:]);
}

test "chain commands answer from the saved plan" {
    fresh_plan();
    assert [l.split()[2] for l in ok(["blocked-by", "launch"])] == ["signoff", "build", "spec"];
    assert [l.split()[0] for l in ok(["blocked-by", "launch"])] == ["1", "2", "3"];
    assert [l.split()[2] for l in ok(["impact", "spec"])] == ["build", "signoff", "launch"];
    assert [l.split()[0] for l in ok(["ready"])] == ["spec"];
    assert ok(["unowned", "launch"])[0].split()[2] == "build";
}

test "schedule and what-if from the command line" {
    fresh_plan();
    out = ok(["schedule"]);
    assert out[-2].startswith("Finish: 2027-01-13 Wed"), f"got {out}";
    assert all([l.startswith("*") for l in out[1:-2]]);
    out = ok(["schedule", "--if", "spec+2"]);
    assert "The finish moves 2 working days later, from 2027-01-13 to 2027-01-15."
        in out, f"got {out}";
}

test "no command hangs or crashes on a hand-edited plan with a loop" {
    fresh_plan();
    write_plan({
        "project": "Loop",
        "start": "2027-01-04",
        "people": ["ann"],
        "teams": [],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits": [{"on": "b"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits": [{"on": "a"}]},
            {"name": "m", "kind": "milestone", "waits": [{"on": "n"}]},
            {"name": "n", "kind": "milestone", "waits": [{"on": "m"}]},
        ],
    });
    for words in [
        ["items"],
        ["ready"],
        ["blocked-by", "a"],
        ["impact", "a"],
        ["unowned", "a"],
        ["show", "m"],
        ["person", "ann"],
        ["blocked-by", "m"],
    ] {
        assert run(words).code == 0, f"{words}";
    }
    result = run(["schedule"]);
    assert result.code == 1 and "a waits for b, b waits for a" in result.err[0];
    result = run(["check"]);
    assert result.code == 1;
    assert result.out == [
        "loop: a waits for b, b waits for a",
        "loop: m waits for n, n waits for m",
    ], f"got {result.out}";
    assert run(["wait", "b", "m"]).code == 0;
}

test "check passes a sound plan and reports a broken one" {
    fresh_plan();
    assert run(["check"]).code == 0;
    with open(plan_path, "w") as f {
        f.write("{ not json");
    }
    result = run(["check"]);
    assert result.code == 1 and "not valid JSON" in result.out[0];
    assert run(["items"]).code == 1;
}
