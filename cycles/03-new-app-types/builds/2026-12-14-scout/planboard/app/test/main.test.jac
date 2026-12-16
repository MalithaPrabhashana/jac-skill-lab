import io;
import json;

glob plan_file: str = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "plan.json");

glob said: str = "";

glob status: int = 0;

with entry {
    if os.path.exists(plan_file) {
        os.remove(plan_file);
    }
}

def cli(argv: list[str]) -> int {
    buffer = io.StringIO();
    sys.stdout = buffer;
    sys.stderr = buffer;
    try {
        status = run(["--file", plan_file] + argv);
    } finally {
        sys.stdout = sys.__stdout__;
        sys.stderr = sys.__stderr__;
    }
    said = buffer.getvalue();
    return status;
}

test "init, add and list, with exit status 0" {
    assert cli(["init", "Apollo", "--start", "2027-01-04"]) == 0;
    assert "Started plan 'Apollo'" in said;
    assert cli(["add", "person", "ann"]) == 0;
    assert cli(["add", "task", "pour", "--estimate", "2"]) == 0;
    assert cli(["add", "approval", "sign", "--approver", "ann"]) == 0;
    assert cli(["add", "milestone", "open"]) == 0;
    assert cli(["list"]) == 0;
    lines = said.strip().splitlines();
    assert len(lines) == 3, said;
    assert lines[0].split() == ["pour", "task", "2d", "open", "no", "lead"], said;
    assert lines[1].split() == ["sign", "approval", "1d", "open", "approver", "ann"], said;
}

test "a wrong command line exits 2" {
    assert cli(["init", "X", "--start", "2027-01-04"]) == 0;
    for argv in [
        [],
        ["frobnicate"],
        ["add", "task", "t"],
        ["add", "task", "t", "--estimate", "soon"],
        ["add", "gizmo", "g"],
        ["ready", "now"],
        ["wait", "a"],
        ["wait", "a", "b", "--gap", "-1"],
        ["schedule", "--if", "nothing"],
        ["list", "--colour", "red"],
        ["init", "Y", "--start", "tomorrow", "--force"],
    ] {
        assert cli(argv) == 2, f"{argv} exited {status}";
    }
}

test "a wrong plan or name exits 1" {
    assert cli(["blocked-by", "a"]) == 1, "no plan file yet";
    assert cli(["init", "X", "--start", "2027-01-04"]) == 0;
    assert cli(["init", "X", "--start", "2027-01-04"]) == 1;
    assert cli(["add", "person", "ann"]) == 0;
    assert cli(["add", "milestone", "m"]) == 0;
    for argv in [
        ["add", "person", "ann"],
        ["add", "approval", "a", "--approver", "zed"],
        ["show", "ghost"],
        ["blocked-by", "ghost"],
        ["done", "m"],
        ["assign", "m", "ann", "--lead"],
        ["join", "ann", "nowhere"],
    ] {
        assert cli(argv) == 1, f"{argv} exited {status}";
    }
}

test "help explains the program and each command" {
    assert cli(["--help"]) == 0;
    assert "blocked-by" in said and "Exit status" in said;
    for name in [
        "init",
        "add",
        "wait",
        "blocked-by",
        "impact",
        "ready",
        "unowned",
        "schedule",
        "check",
    ] {
        assert cli([name, "--help"]) == 0, name;
        assert said.startswith("Usage: planboard"), said;
    }
}

test "a wait that would make a loop is refused and the loop named" {
    assert cli(["init", "L", "--start", "2027-01-04"]) == 0;
    for name in ["a", "b", "c"] {
        assert cli(["add", "task", name, "--estimate", "1"]) == 0;
    }
    assert cli(["wait", "b", "a"]) == 0;
    assert cli(["wait", "c", "b", "--gap", "2", "--reason", "needs 2 days to cure"]) == 0;
    assert cli(["wait", "a", "c"]) == 1;
    assert "a -> c -> b -> a" in said, said;
    assert cli(["wait", "a", "a"]) == 1;
    assert "a -> a" in said, said;
    assert cli(["check"]) == 0;
}

test "show gives an item's waits both ways with gap and reason" {
    assert cli(["init", "S", "--start", "2027-01-04"]) == 0;
    assert cli(["add", "person", "ann"]) == 0;
    assert cli(["add", "task", "pour", "--estimate", "1"]) == 0;
    assert cli(["add", "task", "frame", "--estimate", "3"]) == 0;
    assert cli(["assign", "frame", "ann", "--lead"]) == 0;
    assert cli(["wait", "frame", "pour", "--gap", "2", "--reason", "needs 2 days to cure"]) == 0;
    assert cli(["show", "frame"]) == 0;
    assert "lead: ann" in said and "pour" in said and "gap 2 working days" in said, said;
    assert "needs 2 days to cure" in said;
    assert cli(["show", "pour"]) == 0;
    assert "waited on by:" in said and "frame" in said, said;
    assert cli(["show", "ann"]) == 0;
    assert "frame" in said and "lead" in said, said;
}

test "check reports every problem of a hand-edited plan and exits 1" {
    with open(plan_file, "w") as out {
        out.write(
            json.dumps({
                "project": "Bad",
                "start": "2027-01-04",
                "people": ["ann"],
                "items": [
                    {"name": "a", "kind": "task", "estimate": 1},
                    {"name": "b", "kind": "task", "estimate": 1},
                    {"name": "ok", "kind": "approval", "estimate": 1},
                    {"name": "m", "kind": "milestone", "lead": "ann"},
                ],
                "waits": [
                    {"item": "a", "for": "b"},
                    {"item": "b", "for": "a"},
                    {"item": "m", "for": "nope"},
                ],
            }),
        );
    }
    assert cli(["check"]) == 1;
    for expected in [
        "loop: a -> b -> a",
        "approval ok has no approver",
        "approval ok has an estimate",
        "milestone m has people",
        "no item named 'nope'",
    ] {
        assert expected in said, f"missing {expected}: {said}";
    }
    assert said.startswith(f"{plan_file}: 5 problems"), said;
}

test "no command hangs or crashes on a plan with a loop" {
    with open(plan_file, "w") as out {
        out.write(
            json.dumps({
                "project": "Loop",
                "start": "2027-01-04",
                "people": ["ann"],
                "items": [
                    {"name": "a", "kind": "task", "estimate": 1, "lead": "ann"},
                    {"name": "b", "kind": "task", "estimate": 1},
                    {"name": "m", "kind": "milestone"},
                    {"name": "z", "kind": "task", "estimate": 1},
                ],
                "waits": [
                    {"item": "a", "for": "b"},
                    {"item": "b", "for": "m"},
                    {"item": "m", "for": "a"},
                    {"item": "z", "for": "m"},
                ],
            }),
        );
    }
    for argv in [
        ["list"],
        ["show", "a"],
        ["show", "ann"],
        ["blocked-by", "z"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "z"],
    ] {
        assert cli(argv) == 0, f"{argv} exited {status}";
    }
    assert cli(["schedule"]) == 1;
    assert "loop" in said;
    assert cli(["schedule", "--if", "a+1"]) == 1;
    assert cli(["check"]) == 1;
    assert cli(["unwait", "m", "a"]) == 0;
    assert cli(["check"]) == 0;
    assert cli(["schedule"]) == 0;
}

test "schedule and what-if from the command line" {
    assert cli(["init", "W", "--start", "2027-01-04"]) == 0;
    assert cli(["add", "task", "a", "--estimate", "3"]) == 0;
    assert cli(["add", "task", "b", "--estimate", "1"]) == 0;
    assert cli(["add", "task", "c", "--estimate", "2"]) == 0;
    assert cli(["wait", "c", "a"]) == 0;
    assert cli(["wait", "c", "b"]) == 0;
    assert cli(["holiday", "2027-01-05"]) == 0;
    assert cli(["schedule"]) == 0;
    assert "W finishes Mon 2027-01-11." in said, said;
    rows = {line.split()[1]: line for line in said.splitlines() if line.startswith("*  ")};
    assert sorted(rows.keys()) == ["a", "c"], said;
    assert cli(["schedule", "--if", "b+1"]) == 0;
    assert "does not move" in said, said;
    assert cli(["schedule", "--if", "a+2"]) == 0;
    assert "moves 2 working days later" in said and "Wed 2027-01-13" in said, said;
    assert cli(["done", "a"]) == 0;
    assert cli(["schedule", "--if", "a+1"]) == 1;
}
