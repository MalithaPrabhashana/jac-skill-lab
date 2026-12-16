import json;
import os;
import tempfile;

glob scratch: str = "";

def at(name: str) -> str {
    if not scratch {
        scratch = tempfile.mkdtemp(dir=os.environ["NEOJAC_TEST_DIR"]);
    }
    return os.path.join(scratch, name);
}

def pb(path: str, *args: str) -> Outcome {
    return run_command(["--file", path] + args);
}

def ok(o: Outcome) -> Outcome {
    assert o.status == 0, f"status {o.status}: {o.err}";
    return o;
}

def shed(path: str) {
    ok(pb(path, "init", "Shed", "--start", "2026-01-05"));
    ok(pb(path, "add-person", "ann"));
    ok(pb(path, "add-person", "bob"));
    ok(pb(path, "add-task", "pour", "--estimate", "2"));
    ok(pb(path, "add-task", "frame", "--estimate", "3"));
    ok(pb(path, "add-approval", "permit", "--approver", "bob"));
    ok(pb(path, "add-milestone", "built"));
    ok(pb(path, "wait", "pour", "permit"));
    ok(pb(path, "wait", "frame", "pour", "--gap", "2", "--reason", "needs 2 days to cure"));
    ok(pb(path, "wait", "built", "frame"));
    ok(pb(path, "assign", "ann", "pour", "--as", "lead"));
}

def write_loopy(path: str) {
    plan_items = [
        {"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "waits_for": [{"item": "c"}]},
        {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a", "gap": 2}]},
        {"name": "c", "kind": "task", "estimate": 3, "waits_for": [{"item": "b"}]},
        {"name": "m1", "kind": "milestone", "waits_for": [{"item": "m2"}]},
        {"name": "m2", "kind": "milestone", "waits_for": [{"item": "m1"}]},
        {"name": "ap", "kind": "approval", "estimate": 2},
        {"name": "ok", "kind": "task", "estimate": 2, "waits_for": [{"item": "b"}]},
    ];
    data = {"project": "Loops", "start": "2026-01-05", "people": ["ann"], "items": plan_items};
    with open(path, "w") as f {
        f.write(json.dumps(data));
    }
}

def read_text(path: str) -> str {
    with open(path) as f {
        return f.read();
    }
}

test "a plan is started, filled and listed" {
    p = at("plan.json");
    shed(p);
    o = ok(pb(p, "items"));
    assert len(o.out) == 4;
    assert o.out[0].split() == ["pour", "task,", "2", "working", "days", "open", "lead", "ann"];
    assert ok(pb(p, "show", "frame")).out[4].split() == [
        "pour",
        "open",
        "gap",
        "2",
        "working",
        "days",
        "(needs",
        "2",
        "days",
        "to",
        "cure)",
    ];
    assert "  pour  lead" in ok(pb(p, "person", "ann")).out;
}

test "exit status is 1 when the plan or a name is wrong" {
    p = at("plan.json");
    assert pb(p, "items").status == 1;
    shed(p);
    assert pb(p, "show", "nope").status == 1;
    assert pb(p, "init", "Again", "--start", "2026-01-05").status == 1;
    assert pb(p, "done", "built").status == 1;
    assert pb(p, "assign", "ann", "permit").status == 1;
}

test "exit status is 2 when the command line is wrong" {
    p = at("plan.json");
    shed(p);
    assert run_command([]).status == 2;
    assert pb(p, "frobnicate").status == 2;
    assert pb(p, "add-task", "x").status == 2;
    assert pb(p, "add-task", "x", "--estimate", "many").status == 2;
    assert pb(p, "assign", "ann", "pour", "--as", "boss").status == 2;
    assert pb(p, "schedule", "--if", "pour").status == 2;
    assert pb(p, "schedule", "--if", "pour+x").status == 2;
}

test "help explains itself and exits 0" {
    assert run_command(["--help"]).status == 0;
    assert run_command(["schedule", "--help"]).status == 0;
}

test "the chain commands answer from the command line" {
    p = at("plan.json");
    shed(p);
    assert ok(pb(p, "blocked-by", "built")).out == [
        "frame   1 step   open",
        "pour    2 steps  open",
        "permit  3 steps  open",
    ];
    assert ok(pb(p, "impact", "permit")).out == [
        "pour   1 step   open",
        "frame  2 steps  open",
        "built  3 steps  open",
    ];
    assert [l.split()[0] for l in ok(pb(p, "ready")).out] == ["permit"];
    assert ok(pb(p, "unowned", "built")).out[0].startswith(
        "frame  task, open, no lead, 1 step back"
    );
}

test "the schedule prints dates, the longest chain and what a slip moves" {
    p = at("plan.json");
    shed(p);
    o = ok(pb(p, "schedule"));
    assert o.out[0]
        == "Shed: starts Mon 2026-01-05, finishes Wed 2026-01-14, after 8 working days", o.out[0];
    assert o.out[1].split() == [
        "permit",
        "approval",
        "start",
        "Mon",
        "2026-01-05",
        "finish",
        "Mon",
        "2026-01-05",
        "*",
        "longest",
        "chain",
    ];
    assert o.out[3].split()[0:8] == [
        "frame",
        "task",
        "start",
        "Mon",
        "2026-01-12",
        "finish",
        "Wed",
        "2026-01-14",
    ];
    o = ok(pb(p, "schedule", "--if", "pour+2"));
    assert o.out[-1]
        == "the project finish moves 2 working days later, from Wed 2026-01-14 to Fri 2026-01-16", o.out[-1];
}

test "a wait that makes a loop is refused, named, and the file is left as it was" {
    p = at("plan.json");
    shed(p);
    before = read_text(p);
    o = pb(p, "wait", "permit", "built");
    assert o.status == 1;
    assert "permit -> built -> frame -> pour -> permit" in o.err[0], o.err[0];
    assert read_text(p) == before;
}

test "check finds nothing wrong in a sound plan" {
    p = at("plan.json");
    shed(p);
    assert ok(pb(p, "check")).out == [f"{p}: no problems"];
}

test "check reports every problem of a hand-edited plan, loops included" {
    p = at("loopy.json");
    write_loopy(p);
    o = pb(p, "check");
    assert o.status == 1;
    assert "approval 'ap' has an estimate: an approval always takes 1 working day" in o.out;
    assert "approval 'ap' has no approver" in o.out;
    assert "loop of waits, each waiting for the next: a -> c -> b -> a" in o.out;
    assert "loop of waits, each waiting for the next: m1 -> m2 -> m1" in o.out;
    assert len(o.out) == 4, f"got {o.out}";
}

test "check reports a file that is not JSON" {
    p = at("broken.json");
    with open(p, "w") as f {
        f.write("{\"project\": ");
    }
    o = pb(p, "check");
    assert o.status == 1 and "not valid JSON" in o.err[0];
}

test "no command hangs or crashes on a plan with loops" {
    p = at("loopy.json");
    write_loopy(p);
    for args in [
        ["items"],
        ["people"],
        ["ready"],
        ["show", "a"],
        ["show", "m1"],
        ["blocked-by", "ok"],
        ["blocked-by", "a"],
        ["impact", "a"],
        ["unowned", "ok"],
        ["unowned", "m1"],
        ["person", "ann"],
    ] {
        o = pb(p, *args);
        assert o.status == 0, f"{args}: {o.err}";
    }
    assert ok(pb(p, "blocked-by", "ok")).out == [
        "b  1 step   open",
        "a  2 steps  open",
        "c  3 steps  open",
    ];
    o = pb(p, "schedule");
    assert o.status == 1 and "a -> c -> b -> a" in o.err[-1] and "m1 -> m2 -> m1" in o.err[-1];
    assert pb(p, "schedule", "--if", "ok+1").status == 1;
    before = read_text(p);
    assert pb(p, "add-person", "bob").status == 1;
    assert read_text(p) == before;
}
