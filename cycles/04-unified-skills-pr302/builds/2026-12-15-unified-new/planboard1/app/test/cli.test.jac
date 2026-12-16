import json;
import os;

glob plan_file: str = "";

def pb(args: list[str]) -> tuple[int, str, str] {
    if not plan_file {
        plan_file = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "plan.json");
        if os.path.exists(plan_file) {
            os.remove(plan_file);
        }
    }
    return run_captured(["--file", plan_file] + args);
}

def ok(args: list[str]) -> list[str] {
    (code, out, err) = pb(args);
    assert code == 0, f"{args} exited {code}: {err}";
    return out.splitlines();
}

def fails(args: list[str], status: int) -> str {
    (code, out, err) = pb(args);
    assert code == status, f"{args} exited {code}, not {status}: {out} {err}";
    return err;
}

def write_plan(doc: dict[str, any]) {
    pb(["init", "Hand", "--start", "2027-01-04", "--force"]);
    with open(plan_file, "w") as f {
        f.write(json.dumps(doc));
    }
}

def plan_text -> str {
    with open(plan_file) as f {
        return f.read();
    }
}

def rows(lines: list[str]) -> list[list[str]] {
    return [line.split() for line in lines];
}

def diamond {
    ok(["init", "Apollo", "--start", "2027-01-04"]);
    ok(["add", "person", "ann"]);
    ok(["add", "person", "cy"]);
    ok(["add", "task", "spec", "--estimate", "2"]);
    ok(["add", "task", "design", "--estimate", "3"]);
    ok(["add", "task", "api", "--estimate", "4"]);
    ok(["add", "task", "ui", "--estimate", "3"]);
    ok(["add", "task", "build", "--estimate", "5"]);
    ok(["add", "task", "docs", "--estimate", "1"]);
    ok(["add", "approval", "signoff", "--approver", "cy"]);
    ok(["add", "milestone", "launch"]);
    ok(["wait", "design", "spec"]);
    ok(["wait", "api", "design"]);
    ok(["wait", "ui", "design"]);
    ok(["wait", "build", "api"]);
    ok(["wait", "build", "ui", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(["wait", "signoff", "build"]);
    ok(["wait", "launch", "signoff"]);
    ok(["wait", "launch", "docs"]);
    ok(["wait", "docs", "spec"]);
    ok(["assign", "spec", "ann", "--as", "lead"]);
    ok(["assign", "ui", "ann", "--as", "lead"]);
}

def lattice {
    layers: list[list[str]] = [["s"]];
    for k in range(1, 6) {
        layers.append([f"n{k}a", f"n{k}b", f"n{k}c"]);
    }
    layers.append(["f"]);
    items: list[dict[str, any]] = [];
    for (k, layer) in enumerate(layers) {
        for name in layer {
            waits = layers[k - 1] if k > 0 else [];
            items.append({"name": name, "kind": "task", "estimate": 1, "waits_for": waits});
        }
    }
    write_plan({"project": "Lattice", "start": "2027-01-04", "items": items});
}

test "init, add and list a plan" {
    diamond();
    ok(["add", "team", "eng"]);
    ok(["join", "ann", "eng"]);
    ok(["join", "cy", "eng"]);
    assert ok(["list", "people"]) == ["ann  teams: eng", "cy   teams: eng"];
    assert ok(["list", "teams"]) == ["eng  2 members  ann, cy"];
    items = rows(ok(["list", "items"]));
    assert [r[0] for r in items] == [
        "api",
        "build",
        "design",
        "docs",
        "launch",
        "signoff",
        "spec",
        "ui",
    ];
    assert ["signoff", "approval", "open", "1d", "approver", "cy"] in items;
    fails(["add", "person", "ann"], 1);
    fails(["add", "task", "x"], 2);
    fails(["add", "approval", "x", "--approver", "nobody"], 1);
}

test "a milestone is never marked done by hand, and is done when what it waits for is done" {
    diamond();
    assert "milestone" in fails(["done", "launch"], 1);
    for name in ["spec", "design", "api", "ui", "build", "docs", "signoff"] {
        ok(["done", name]);
    }
    assert ok(["show", "launch"])[0] == "launch: milestone, done";
}

test "show an item, a person and a team" {
    diamond();
    ok(["add", "team", "eng"]);
    ok(["join", "ann", "eng"]);
    ok(["assign", "build", "ann", "--as", "helper"]);
    lines = ok(["show", "build"]);
    assert lines[0] == "build: task, open";
    assert "  api [open]" in lines;
    assert "  ui (gap 2 working days, \"needs 2 days to cure\") [open]" in lines;
    assert "  signoff [open]" in lines;
    assert "helpers: ann" in lines;
    person = rows(ok(["show", "ann"]));
    assert ["teams:", "eng"] in person;
    assert ["build", "task", "helper"] in person;
    assert ["spec", "task", "lead"] in person;
    assert ok(["show", "eng"]) == ["eng: team", "members:", "  ann  leads 2 open items"];
    ok(["done", "spec"]);
    assert ok(["show", "eng"])[2] == "  ann  leads 1 open item";
}

test "a task has one lead at most, and approvals and milestones take no lead" {
    diamond();
    fails(["assign", "spec", "cy", "--as", "lead"], 1);
    ok(["assign", "spec", "cy", "--as", "helper"]);
    fails(["assign", "launch", "cy", "--as", "helper"], 1);
    fails(["assign", "signoff", "ann", "--as", "lead"], 1);
    ok(["assign", "signoff", "ann", "--as", "approver"]);
    assert "approver: ann" in ok(["show", "signoff"]);
}

test "blocked-by lists everything upstream, nearest first, each once" {
    diamond();
    lines = ok(["blocked-by", "launch"]);
    assert lines[0] == "launch waits for 7 items, 7 still open, nearest first:";
    got = [(r[2], r[0]) for r in rows(lines[1:])];
    assert got == [
        ("docs", "1"),
        ("signoff", "1"),
        ("build", "2"),
        ("spec", "2"),
        ("api", "3"),
        ("ui", "3"),
        ("design", "4"),
    ];
    assert ok(["blocked-by", "spec"]) == ["spec waits for nothing"];
}

test "impact lists everything downstream, nearest first, each once" {
    diamond();
    got = [(r[2], r[0]) for r in rows(ok(["impact", "spec"])[1:])];
    assert got == [
        ("design", "1"),
        ("docs", "1"),
        ("api", "2"),
        ("launch", "2"),
        ("ui", "2"),
        ("build", "3"),
        ("signoff", "4"),
    ];
    assert "nothing else moves" in ok(["impact", "launch"])[0];
}

test "many paths between two items list each item once" {
    lattice();
    lines = ok(["blocked-by", "f"]);
    assert lines[0].startswith("f waits for 16 items");
    names = [r[2] for r in rows(lines[1:])];
    assert len(names) == len(set(names)) == 16;
    assert rows(lines[1:])[-1][:3] == ["6", "steps", "s"];
    down = [r[2] for r in rows(ok(["impact", "s"])[1:])];
    assert len(down) == len(set(down)) == 16;
}

test "ready lists open items whose waits are all done" {
    diamond();
    assert [r[0] for r in rows(ok(["ready"]))] == ["spec"];
    ok(["done", "spec"]);
    assert [r[0] for r in rows(ok(["ready"]))] == ["design", "docs"];
}

test "unowned finds the nearest open item with no lead, and stops there" {
    diamond();
    assert ok(["unowned", "launch"]) == [
        "docs (task, 1 step back from launch) is open and has no lead",
    ];
    assert ok(["unowned", "ui"])[0].startswith("design (task, 1 step back");
    ok(["assign", "design", "ann", "--as", "lead"]);
    ok(["done", "docs"]);
    assert ok(["unowned", "launch"])[0].startswith("build (task, 2 steps back");
    assert ok(["unowned", "spec"]) == ["everything spec waits for is done or has someone on it"];
}

test "schedule counts working days, gaps and holidays, and marks the longest chain" {
    diamond();
    ok(["add", "holiday", "2027-01-11"]);
    lines = ok(["schedule"]);
    sched = {r[1] if r[0] == "*" else r[0]: r for r in rows(lines[1:-2])};
    assert sched["spec"] == [
        "*",
        "spec",
        "task",
        "2027-01-04",
        "Mon",
        "2027-01-05",
        "Tue",
        "2d",
        "on",
        "the",
        "longest",
        "chain",
    ];
    assert sched["design"][3:7] == ["2027-01-06", "Wed", "2027-01-08", "Fri"];
    assert sched["ui"][3:7] == ["2027-01-12", "Tue", "2027-01-14", "Thu"];
    assert sched["api"][:7] == ["api", "task", "2027-01-12", "Tue", "2027-01-15", "Fri", "4d"];
    assert sched["api"][-2:] == ["slack", "1d"];
    assert sched["build"][3:7] == ["2027-01-19", "Tue", "2027-01-25", "Mon"];
    assert sched["signoff"][3:5] == ["2027-01-26", "Tue"];
    assert sched["launch"][:6] == ["*", "launch", "milestone", "2027-01-26", "Tue", "0d"];
    assert sched["docs"][-2:] == ["slack", "13d"];
    assert lines[-2] == "the project finishes on 2027-01-26 Tue, after 16 working days";
}

test "schedule leaves done items out and does not wait on them" {
    diamond();
    ok(["done", "spec"]);
    lines = ok(["schedule"]);
    assert not any([" spec " in line for line in lines]);
    assert any([line.startswith("*  design") and "2027-01-04 Mon" in line for line in lines]);
    assert lines[-2] == "the project finishes on 2027-01-21 Thu, after 14 working days";
}

test "schedule --if shows how far the finish moves" {
    diamond();
    lines = ok(["schedule", "--if", "ui+3"]);
    assert lines[0] == "what if ui took 3 working days more:";
    assert "the project finish moves by 3 working days: from 2027-01-25 Mon to 2027-01-28 Thu"
        in lines;
    lines = ok(["schedule", "--if", "docs+2"]);
    assert "the project finish does not move: it stays 2027-01-25 Mon" in lines;
    lines = ok(["schedule", "--if", "api+3"]);
    assert "the project finish moves by 2 working days: from 2027-01-25 Mon to 2027-01-27 Wed"
        in lines;
    fails(["schedule", "--if", "api"], 2);
    fails(["schedule", "--if", "nothing+2"], 1);
    ok(["done", "spec"]);
    fails(["schedule", "--if", "spec+1"], 1);
}

test "a wait that would make a loop is refused, and the loop named" {
    diamond();
    before = plan_text();
    err = fails(["wait", "spec", "launch"], 1);
    assert "spec -> launch -> " in err and err.strip().endswith("-> spec"), err;
    err = fails(["wait", "design", "build"], 1);
    assert "design -> build -> api -> design" in err, err;
    err = fails(["wait", "spec", "spec"], 1);
    assert "spec -> spec" in err;
    assert plan_text() == before;
}

test "check names every loop in a hand-edited plan, and exits 1" {
    write_plan({
        "project": "Loops",
        "start": "2027-01-04",
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": ["b"]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "c", "gap": 1}]},
            {"name": "c", "kind": "task", "estimate": 1, "waits_for": ["a"]},
            {"name": "d", "kind": "task", "estimate": 1, "waits_for": ["d", "a"]},
            {"name": "m1", "kind": "milestone", "waits_for": ["m2"]},
            {"name": "m2", "kind": "milestone", "waits_for": ["m1"]},
            {"name": "fine", "kind": "task", "estimate": 1},
        ],
    });
    (code, out, err) = pb(["check"]);
    assert code == 1;
    lines = out.splitlines();
    assert "loop: a -> b -> c -> a (each waits for the next)" in lines;
    assert "loop: d -> d (each waits for the next)" in lines;
    assert "loop: m1 -> m2 -> m1 (each waits for the next)" in lines;
    assert lines[-1] == "3 problems found";
}

test "no command hangs or crashes on a plan with a loop" {
    write_plan({
        "project": "Loops",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": ["b"]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": ["c"], "lead": "ann"},
            {"name": "c", "kind": "task", "estimate": 1, "waits_for": ["a"]},
            {"name": "m1", "kind": "milestone", "waits_for": ["m2", "a"]},
            {"name": "m2", "kind": "milestone", "waits_for": ["m1"]},
            {"name": "z", "kind": "task", "estimate": 1, "waits_for": ["m1"]},
        ],
    });
    lines = ok(["blocked-by", "a"]);
    assert [r[2] for r in rows(lines[1:3])] == ["b", "c"];
    assert lines[-1].startswith("note: a is on a loop");
    assert len(ok(["impact", "a"])) == 7;
    assert ok(["blocked-by", "z"])[0] == "z waits for 5 items, 5 still open, nearest first:";
    assert ok(["ready"]) == ["nothing is ready to start"];
    assert ok(["unowned", "b"])[0].startswith("c (task, 1 step back");
    assert ok(["unowned", "m2"])[0].startswith("a (task, 2 steps back");
    assert ok(["show", "m1"])[0] == "m1: milestone, open";
    ok(["list", "items"]);
    ok(["status"]);
    err = fails(["schedule"], 1);
    assert "the plan has a loop, so it has no schedule: a -> b -> c -> a" in err, err;
    fails(["schedule", "--if", "z+1"], 1);
    ok(["unwait", "c", "a"]);
    ok(["unwait", "m2", "m1"]);
    (code, out, err) = pb(["check"]);
    assert code == 0 and out.strip() == "no problems found", out;
    ok(["schedule"]);
}

test "check reports approvals, milestones and names that break the rules" {
    write_plan({
        "project": "Broken",
        "start": "2027-01-04",
        "people": [{"name": "ann"}, {"name": "bo"}],
        "teams": [{"name": "eng", "members": ["ann", "ghost"]}],
        "items": [
            {"name": "noone", "kind": "approval"},
            {"name": "sized", "kind": "approval", "approver": "bo", "estimate": 3},
            {"name": "m", "kind": "milestone", "lead": "ann", "helpers": ["bo"]},
            {"name": "t", "kind": "task", "estimate": 2, "lead": "zed", "waits_for": ["nowhere"]},
            {"name": "ann", "kind": "task", "estimate": 1},
        ],
    });
    (code, out, err) = pb(["check"]);
    assert code == 1;
    lines = out.splitlines();
    assert "approval 'noone' has no approver" in lines;
    assert any([l.startswith("approval 'sized' has an estimate (3)") for l in lines]);
    assert any([l.startswith("milestone 'm' has people assigned (ann, bo)") for l in lines]);
    assert "team 'eng' has a member that does not exist: \"ghost\"" in lines;
    assert "item 't' names a lead that does not exist: \"zed\"" in lines;
    assert "item 't' waits for an item that does not exist: \"nowhere\"" in lines;
    assert "the name 'ann' is used twice (a person and a task)" in lines;
    assert lines[-1] == "7 problems found";
    before = plan_text();
    fails(["add", "person", "cy"], 1);
    assert plan_text() == before;
}

test "exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line "
    "is wrong" {
    assert run_captured(["--help"])[0] == 0;
    assert run_captured(["schedule", "--help"])[0] == 0;
    assert run_captured([])[0] == 2;
    assert run_captured(["frobnicate"])[0] == 2;
    fails(["list", "items"], 1);
    diamond();
    fails(["show", "nobody"], 1);
    fails(["blocked-by"], 2);
    fails(["add", "task", "bad name", "--estimate", "1"], 2);
    fails(["init", "X", "--start", "2027-02-30", "--force"], 2);
    with open(plan_file, "w") as f {
        f.write("{not json");
    }
    fails(["check"], 1);
}
