import io;
import os;
import sys;

obj Said {
    has status: int,
        out: str,
        err: str;
}

def plan_path -> str;

def say(*words: str) -> Said;

def must(*words: str) -> str;

def start_house;

test "a plan is built, shown and worked through" {
    start_house();
    shown = must("show", "Pour");
    assert "Dig" in shown
        and "gap 2 working days (needs 2 days to cure)" in shown
        and "Ground" in shown;
    assert "Dig  task  lead" in must("person", "Ann");
    assert "Inspect  approval  approver" in must("person", "Bob");
    assert "Ann  leads 1 open item" in must("team", "Core");
    must("done", "Dig");
    assert "leads 0 open items" in must("team", "Core");
    assert '"Ground" is done' in must("done", "Pour");
    assert "nothing holds it up" in must("blocked-by", "Ground");
}

test "what the plan does not allow ends with status 1 and changes nothing" {
    start_house();
    with open(plan_path()) as f {
        before = f.read();
    }
    refused = [
        ["init", "Again", "--start", "2026-01-05"],
        ["add-person", "Ann"],
        ["add-task", "Dig", "--estimate", "1"],
        ["add-approval", "X", "--approver", "Nobody"],
        ["assign", "Dig", "Bob", "--as", "lead"],
        ["assign", "Inspect", "Ann", "--as", "lead"],
        ["assign", "Ground", "Ann", "--as", "helper"],
        ["done", "Ground"],
        ["show", "Nothing"],
        ["wait", "Dig", "Nothing"],
        ["wait", "Dig", "Dig"],
        ["wait", "Dig", "Ground"],
        ["schedule", "--if", "Nothing+2"],
    ];
    for words in refused {
        said = say(*words);
        assert said.status == 1 and said.err and not said.out, " ".join(words);
    }
    with open(plan_path()) as f {
        assert f.read() == before;
    }
    assert '"Dig" waits for "Ground", which waits for "Pour", which waits for "Dig"'
        in say("wait", "Dig", "Ground").err;
}

test "a wrong command line ends with status 2" {
    for words in [
        [],
        ["bogus"],
        ["show"],
        ["init", "X"],
        ["init", "X", "--start", "soon"],
        ["add-task", "X"],
        ["add-task", "X", "--estimate", "0"],
        ["add-approval", "X"],
        ["schedule", "--if", "Dig"],
        ["schedule", "--if", "Dig+-1"],
    ] {
        assert say(*words).status == 2, " ".join(words);
    }
}

test "help explains every command with status 0" {
    listed = must("--help");
    for name in ["init", "done", "blocked-by", "impact", "ready", "unowned", "schedule", "check"] {
        assert name in listed;
        assert must(name, "--help").startswith(f"usage: planboard {name}");
    }
}

test "what-if says how far the finish moves" {
    start_house();
    assert "finishes on Mon 2026-01-12\n" in must("schedule");
    assert "it moves 2 working days" in must("schedule", "--if", "Dig+2");
    assert "it moves 0 working days" in must("schedule", "--if", "Inspect+2");
}

test "every command ends on a plan with a loop, and names it" {
    with open(plan_path(), "w") as f {
        f.write(
            '{"name": "L", "start": "2026-01-05", "items": ['
            '{"name": "A", "kind": "task", "estimate": 1, "waits_for": [{"item": "B"}]},'
            '{"name": "B", "kind": "milestone", "waits_for": [{"item": "A"}]}]}',
        );
    }
    loop = '"A" waits for "B", which waits for "A"';
    said = say("check");
    assert said.status == 1 and loop in said.out;
    for words in [
        ["items"],
        ["show", "A"],
        ["blocked-by", "A"],
        ["impact", "A"],
        ["ready"],
        ["unowned", "A"],
        ["schedule"],
        ["schedule", "--if", "A+1"],
        ["done", "A"],
    ] {
        said = say(*words);
        assert said.status == 1 and loop in said.err, " ".join(words);
    }
}
