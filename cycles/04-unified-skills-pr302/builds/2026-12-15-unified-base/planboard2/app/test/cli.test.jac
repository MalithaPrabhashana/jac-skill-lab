import os;

glob plan_file: str = os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), "plan.json");

with entry {
    if os.path.exists(plan_file) {
        os.remove(plan_file);
    }
}

def pb(words: list[str]) -> Outcome {
    return run(["--file", plan_file] + words);
}

def ok(words: list[str]) -> str {
    o = pb(words);
    assert o.status == 0, f"{words} ended {o.status}: {o.err}";
    return o.out;
}

def started {
    ok(["init", "Apollo", "--start", "2027-01-04"]);
}

test "init starts a plan once" {
    assert "started plan Apollo" in ok(["init", "Apollo", "--start", "2027-01-04"]);
    again = pb(["init", "Apollo", "--start", "2027-01-04"]);
    assert again.status == 1;
    assert "will not replace" in again.err;
}

test "a missing plan is a plan error" {
    o = pb(["items"]);
    assert o.status == 1;
    assert "no plan" in o.err;
}

test "a wrong command line exits 2" {
    started();
    assert pb(["frobnicate"]).status == 2;
    assert pb(["add-task", "x"]).status == 2;
    assert pb(["add-task", "x", "--estimate", "0"]).status == 2;
    assert pb(["add-task", "x", "--estimate", "two"]).status == 2;
    assert pb(["init", "P", "--start", "2027-13-01"]).status == 2;
    assert pb([]).status == 2;
}

test "help exits 0" {
    assert pb(["--help"]).status == 0;
    assert pb(["add-task", "--help"]).status == 0;
}

test "people join teams, and a person can be in several" {
    started();
    ok(["add-person", "ann"]);
    ok(["add-person", "bo"]);
    ok(["add-team", "eng"]);
    ok(["add-team", "ops"]);
    ok(["join", "ann", "eng"]);
    ok(["join", "ann", "ops"]);
    ok(["join", "bo", "eng"]);
    assert ok(["people"]) == "ann  eng, ops\nbo   eng";
    assert ok(["teams"]) == "eng  2 members\nops  1 member";
    assert pb(["add-person", "ann"]).status == 1;
    assert pb(["join", "zed", "eng"]).status == 1;
    assert pb(["join", "ann", "qa"]).status == 1;
}

test "three kinds of item" {
    started();
    ok(["add-person", "bo"]);
    ok(["add-task", "design", "--estimate", "3"]);
    ok(["add-approval", "signoff", "--approver", "bo"]);
    ok(["add-milestone", "launch"]);
    lines = ok(["items"]).split("\n");
    assert lines[0] == "design   task, 3 working days, open";
    assert lines[1] == "signoff  approval, 1 working day, open  approver bo";
    assert lines[2] == "launch   milestone, reached";
    assert pb(["add-task", "design", "--estimate", "1"]).status == 1;
    assert pb(["add-approval", "other", "--approver", "nobody"]).status == 1;
}

test "done marks tasks and approvals, never milestones" {
    started();
    ok(["add-person", "bo"]);
    ok(["add-task", "design", "--estimate", "3"]);
    ok(["add-approval", "signoff", "--approver", "bo"]);
    ok(["add-milestone", "launch"]);
    ok(["done", "design"]);
    ok(["done", "signoff"]);
    refused = pb(["done", "launch"]);
    assert refused.status == 1;
    assert "milestone" in refused.err;
    assert "design   task, 3 working days, done" in ok(["items"]);
    assert pb(["done", "nothing"]).status == 1;
}

test "the plan file keeps what was added" {
    started();
    ok(["add-person", "ann"]);
    ok(["add-team", "eng"]);
    ok(["join", "ann", "eng"]);
    ok(["add-task", "design", "--estimate", "2"]);
    loaded = read_plan(plan_file);
    assert loaded.problems == [];
    plan = loaded.plan;
    assert plan.project == "Apollo" and plan.start == "2027-01-04";
    assert [p.name for p in plan.team("eng").members()] == ["ann"];
    assert plan.item("design").days() == 2;
}

def house {
    started();
    for who in ["ann", "bo", "cy"] {
        ok(["add-person", who]);
    }
    ok(["add-team", "crew"]);
    ok(["join", "ann", "crew"]);
    ok(["join", "bo", "crew"]);
    ok(["add-task", "plaster", "--estimate", "3"]);
    ok(["add-task", "paint", "--estimate", "2"]);
    ok(["add-approval", "inspect", "--approver", "cy"]);
    ok(["add-milestone", "handover"]);
    ok(["assign", "plaster", "ann", "--as", "lead"]);
    ok(["assign", "plaster", "bo", "--as", "helper"]);
    ok(["assign", "paint", "bo", "--as", "lead"]);
    ok(["wait", "paint", "plaster", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(["wait", "inspect", "paint"]);
    ok(["wait", "handover", "inspect"]);
}

test "a task has one lead at most and any number of helpers" {
    house();
    refused = pb(["assign", "plaster", "bo", "--as", "lead"]);
    assert refused.status == 1;
    assert "already has a lead, ann" in refused.err;
    ok(["assign", "plaster", "cy", "--as", "helper"]);
    assert "helpers: bo, cy" in ok(["show", "plaster"]);
    assert "no longer leads" in ok(["assign", "paint", "bo", "--as", "helper"]);
    assert "lead: none" in ok(["show", "paint"]);
}

test "approvals have one approver and milestones nobody" {
    house();
    assert pb(["assign", "inspect", "ann", "--as", "lead"]).status == 1;
    assert "in place of cy" in ok(["assign", "inspect", "ann", "--as", "approver"]);
    assert "approver: ann" in ok(["show", "inspect"]);
    assert pb(["assign", "handover", "ann", "--as", "helper"]).status == 1;
    assert pb(["assign", "paint", "ann", "--as", "approver"]).status == 1;
    assert pb(["assign", "paint", "zed", "--as", "lead"]).status == 1;
    assert pb(["assign", "paint", "ann", "--as", "boss"]).status == 2;
}

test "show an item: both directions of waiting, with gap and reason" {
    house();
    assert ok(["show", "paint"])
        == "\n".join([
            "paint  (task, 2 working days, open)",
            "lead: bo",
            "helpers: none",
            "waits for:",
            "  plaster  (task, open, gap 2 working days: needs 2 days to cure)",
            "waited on by:",
            "  inspect  (approval, open, no gap)",
        ]);
    assert "people: nobody" in ok(["show", "handover"]);
    assert "waited on by: nothing" in ok(["show", "handover"]);
}

test "a wait to the same item again updates its gap" {
    house();
    assert "now gap 1 working day" in ok(["wait", "paint", "plaster", "--gap", "1"]);
    plan = read_plan(plan_file).plan;
    assert len(plan.item("paint").waits_on()) == 1;
    assert pb(["wait", "paint", "nothing"]).status == 1;
    assert pb(["wait", "paint", "plaster", "--gap", "-1"]).status == 2;
}

test "show a person: teams, and open items with role" {
    house();
    assert ok(["person", "bo"]) == "bo\nteams: crew\nopen items:\n  plaster  helper\n  paint  lead";
    assert ok(["person", "cy"]) == "cy\nteams: none\nopen items:\n  inspect  approver";
    ok(["done", "plaster"]);
    assert ok(["person", "bo"]) == "bo\nteams: crew\nopen items:\n  paint  lead";
}

test "show a team: members and the open items each leads" {
    house();
    assert ok(["team", "crew"])
        == "crew  (2 members)\n  ann  leads 1 open item\n  bo   leads 1 open item";
    ok(["done", "plaster"]);
    assert "ann  leads 0 open items" in ok(["team", "crew"]);
    assert pb(["team", "nobody"]).status == 1;
}

test "chain commands print one item a line" {
    house();
    assert ok(["blocked-by", "handover"])
        == "\n".join([
            "before handover can start, 3 items must finish (nearest first):",
            "  inspect  1 step    approval, open",
            "  paint    2 steps   task, open",
            "  plaster  3 steps   task, open",
        ]);
    assert ok(["impact", "plaster"]).split("\n")[1:] == [
        "  paint     1 step    task, open",
        "  inspect   2 steps   approval, open",
        "  handover  3 steps   milestone, open",
    ];
    assert "waits for nothing" in ok(["blocked-by", "plaster"]);
    assert "nothing else moves" in ok(["impact", "handover"]);
    assert pb(["impact", "nothing"]).status == 1;
}

test "ready and unowned from the command line" {
    house();
    assert ok(["ready"]) == "plaster  task, open  lead ann";
    ok(["done", "plaster"]);
    assert ok(["ready"]) == "paint  task, open  lead bo";
    assert "has someone leading it" in ok(["unowned", "handover"]);
    ok(["assign", "paint", "bo", "--as", "helper"]);
    assert ok(["unowned", "handover"])
        == "paint  (task, open, 2 steps before handover) has no lead";
}

def building {
    started();
    for t in [
        ("survey", "2"),
        ("design", "3"),
        ("frame", "5"),
        ("wire", "2"),
        ("plumb", "3"),
        ("drywall", "4"),
    ] {
        ok(["add-task", t[0], "--estimate", t[1]]);
    }
    ok(["add-person", "ann"]);
    ok(["add-approval", "permit", "--approver", "ann"]);
    ok(["add-milestone", "shell"]);
    ok(["add-milestone", "handover"]);
    for w in [
        ("design", "survey"),
        ("permit", "design"),
        ("frame", "permit"),
        ("wire", "frame"),
        ("plumb", "frame"),
        ("shell", "wire"),
        ("shell", "plumb"),
        ("handover", "drywall"),
        ("handover", "wire"),
    ] {
        ok(["wait", w[0], w[1]]);
    }
    ok(["wait", "drywall", "shell", "--gap", "1", "--reason", "let it settle"]);
}

test "schedule prints dates on working days and marks the longest chain" {
    building();
    ok(["holiday", "2027-01-15", "--name", "site closed"]);
    assert ok(["holidays"]) == "Fri 2027-01-15  site closed";
    assert ok(["schedule"])
        == "\n".join([
            "Apollo: work starts Mon 2027-01-04",
            "   item      kind       start           finish          slack",
            "*  survey    task       Mon 2027-01-04  Tue 2027-01-05  0",
            "*  design    task       Wed 2027-01-06  Fri 2027-01-08  0",
            "*  permit    approval   Mon 2027-01-11  Mon 2027-01-11  0",
            "*  frame     task       Tue 2027-01-12  Tue 2027-01-19  0",
            "   wire      task       Wed 2027-01-20  Thu 2027-01-21  1",
            "*  plumb     task       Wed 2027-01-20  Fri 2027-01-22  0",
            "*  shell     milestone  Fri 2027-01-22  Fri 2027-01-22  0",
            "*  drywall   task       Tue 2027-01-26  Fri 2027-01-29  0",
            "*  handover  milestone  Fri 2027-01-29  Fri 2027-01-29  0",
            "the project finishes Fri 2027-01-29",
            "* marks the longest chain: those items have no room to slip",
        ]);
}

test "schedule --if says how far the finish moves" {
    building();
    out = ok(["schedule", "--if", "wire+1"]);
    assert out.startswith("as if wire took 1 more working day:");
    assert out.endswith("the finish does not move: wire had room to slip");
    out = ok(["schedule", "--if", "frame+2"]);
    assert out.endswith(
        "the finish moves 2 working days later, from Thu 2027-01-28 to Mon 2027-02-01"
    );
    assert pb(["schedule", "--if", "nothing+2"]).status == 1;
    assert pb(["schedule", "--if", "frame"]).status == 2;
    assert pb(["schedule", "--if", "frame+0"]).status == 2;
    assert pb(["schedule", "--if", "frame+x"]).status == 2;
    ok(["done", "survey"]);
    assert pb(["schedule", "--if", "survey+1"]).status == 1;
}

test "a holiday is added once" {
    started();
    assert "weekend" in ok(["holiday", "2027-01-16"]);
    assert pb(["holiday", "2027-01-16"]).status == 1;
    assert pb(["holiday", "tomorrow"]).status == 2;
}

test "a wait that would make a loop is refused and the loop named" {
    building();
    refused = pb(["wait", "survey", "handover"]);
    assert refused.status == 1;
    assert "would make a loop: survey waits for handover, which waits for wire, which waits for "
        "frame, which waits for permit, which waits for design, which waits for survey"
        in refused.err;
    assert pb(["wait", "survey", "survey"]).status == 1;
    assert ok(["check"]).endswith("has no problems");
    assert "handover" not in ok(["blocked-by", "survey"]);
}

glob tangled: str = '{"project": "T", "start": "2027-01-04", "people": ["ann"], "teams": [{"name": '
    '"eng", "members": ["ann"]}], "items": [{"name": "a", "kind": "task", "estimate": 2, "lead": '
    '"ann"}, {"name": "b", "kind": "task", "estimate": 1}, {"name": "c", "kind": "milestone"}, '
    '{"name": "d", "kind": "approval", "approver": "ann"}, {"name": "e", "kind": "task", '
    '"estimate": 1}], "waits": [{"item": "a", "on": "b"}, {"item": "b", "on": "c"}, {"item": "c", '
    '"on": "a"}, {"item": "d", "on": "c"}, {"item": "e", "on": "d"}]}';

def write_file(text: str) {
    with open(plan_file, "w") as f {
        f.write(text);
    }
}

test "check reports every problem of a hand-edited plan and exits 1" {
    write_file(
        '{"project": "P", "start": "2027-01-04", "people": ["ann"], "items": [{"name": "s", '
        '"kind": "approval", "estimate": 1}, {"name": "m", "kind": "milestone", "lead": "ann"}, '
        '{"name": "t", "kind": "task", "estimate": 1, "lead": "zed"}], "waits": [{"item": "t", '
        '"on": "t"}]}',
    );
    o = pb(["check"]);
    assert o.status == 1;
    assert o.out.split("\n") == [
        f"{plan_file} has 5 problems:",
        "  approval 's' has an estimate; an approval always takes 1 working day",
        "  approval 's' has no approver",
        "  milestone 'm' has people ('lead'); a milestone has nobody on it",
        "  task 't' has lead \"zed\", who is not a person in the plan",
        "  loop: t waits for itself",
    ];
}

test "check on a file that is not JSON is a plan error" {
    write_file("{\"project\": ");
    o = pb(["check"]);
    assert o.status == 1;
    assert "not valid JSON" in o.err;
}

test "no command hangs or crashes on a plan with a loop" {
    write_file(tangled);
    assert "loop: a waits for b, which waits for c, which waits for a" in pb(["check"]).out;
    for words in [
        ["items"],
        ["people"],
        ["teams"],
        ["holidays"],
        ["show", "a"],
        ["show", "c"],
        ["person", "ann"],
        ["team", "eng"],
        ["blocked-by", "e"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "e"],
    ] {
        o = pb(words);
        assert o.status == 0, f"{words}: {o.err}";
        assert "1 problem" in o.err;
    }
    assert [line.split()[0] for line in ok(["blocked-by", "e"]).split("\n")[1:]] == [
        "d",
        "c",
        "a",
        "b",
    ];
    assert ok(["ready"]) == "nothing is ready to start";
    for words in [["schedule"], ["schedule", "--if", "a+2"]] {
        o = pb(words);
        assert o.status == 1;
        assert "cannot be scheduled: a waits for b, which waits for c, which waits for a" in o.err;
    }
    for words in [["add-person", "bo"], ["done", "b"], ["wait", "e", "b"]] {
        o = pb(words);
        assert o.status == 1;
        assert "fix the file first" in o.err;
    }
}
