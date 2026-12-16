obj Ran {
    has code: int,
        lines: list[str],
        errors: list[str];

    def text -> str {
        return "\n".join(self.lines + self.errors);
    }
}

glob plan_file: str = "plan.json";

def fresh(called: str) {
    plan_file = called + ".json";
    if os.path.exists(plan_path(plan_file)) {
        os.remove(plan_path(plan_file));
    }
}

def plan_path(called: str) -> str {
    return os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), called);
}

def pb(args: list[str]) -> Ran {
    out = Out();
    code = run(["--file", plan_path(plan_file)] + args, out);
    return Ran(code=code, lines=out.lines, errors=out.errors);
}

def ok(args: list[str]) -> Ran {
    r = pb(args);
    assert r.code == 0, f"{args}: exit {r.code}: {r.text()}";
    return r;
}

def demo {
    ok(["init", "Demo", "--start", "2027-01-04"]);
    for who in ["ann", "bob", "cy"] {
        ok(["add-person", who]);
    }
    ok(["add-team", "eng"]);
    ok(["join", "ann", "eng"]);
    ok(["join", "bob", "eng"]);
    ok(["add-task", "spec", "--estimate", "2", "--lead", "ann"]);
    ok(["add-task", "build", "--estimate", "5"]);
    ok(["add-approval", "review", "--approver", "cy"]);
    ok(["add-milestone", "launch"]);
    ok(["wait", "build", "spec", "--gap", "2", "--reason", "needs 2 days to cure"]);
    ok(["wait", "review", "build"]);
    ok(["wait", "launch", "review"]);
    ok(["wait", "launch", "spec"]);
}

def write_plan(text: str) {
    with open(plan_path(plan_file), "w") as f {
        f.write(text);
    }
}

glob LOOPED: str = """{"project": "L", "start": "2027-01-04", "people": ["ann"],
  "items": [
    {"name": "a", "kind": "task", "estimate": 1, "lead": "ann"},
    {"name": "b", "kind": "task", "estimate": 1},
    {"name": "c", "kind": "task", "estimate": 1},
    {"name": "m", "kind": "milestone"}
  ],
  "waits": [
    {"item": "a", "waits_for": "b"}, {"item": "b", "waits_for": "c"},
    {"item": "c", "waits_for": "a"}, {"item": "m", "waits_for": "c"}
  ]}""";

test "help explains the commands and each one, with status 0" {
    fresh("t1");
    r = ok(["--help"]);
    assert "blocked-by ITEM" in r.text() and "schedule [--if ITEM+N]" in r.text();
    r = ok(["wait", "--help"]);
    assert r.lines[0]
        == "usage: planboard [--file PATH] wait ITEM OTHER [--gap DAYS] [--reason TEXT]";
    assert ok(["help", "check"]).lines[0] == "usage: planboard [--file PATH] check";
}

test "a wrong command line exits 2" {
    fresh("t2");
    demo();
    for args in [
        [],
        ["frobnicate"],
        ["show"],
        ["show", "spec", "extra"],
        ["add-task", "x"],
        ["add-task", "x", "--estimate", "two"],
        ["add-task", "x", "--estimate", "0"],
        ["wait", "build", "spec", "--gap", "-1"],
        ["assign", "build", "bob"],
        ["schedule", "--if", "build"],
        ["schedule", "--if", "build+many"],
        ["items", "--colour"],
        ["init", "X", "--start", "2027-13-01"],
    ] {
        r = pb(args);
        assert r.code == 2, f"{args}: exit {r.code}: {r.text()}";
    }
}

test "a wrong plan or name exits 1" {
    fresh("t3");
    assert pb(["items"]).code == 1;
    demo();
    for args in [
        ["init", "Again"],
        ["show", "nothing"],
        ["person", "zed"],
        ["team", "ops"],
        ["add-person", "ann"],
        ["assign", "build", "zed", "--lead"],
        ["assign", "review", "ann", "--lead"],
        ["assign", "launch", "ann", "--helper"],
        ["done", "launch"],
        ["blocked-by", "nothing"],
        ["schedule", "--if", "nothing+2"],
    ] {
        r = pb(args);
        assert r.code == 1, f"{args}: exit {r.code}: {r.text()}";
    }
}

test "show tells what an item waits for, what waits for it, and who is on it" {
    fresh("t4");
    demo();
    ok(["assign", "build", "bob", "--lead"]);
    ok(["assign", "build", "ann", "--helper"]);
    assert ok(["show", "build"]).lines == [
        "build: task, 5 working days, open",
        "lead: bob",
        "helpers: ann",
        "waits for:",
        "  spec  [open]  (gap 2 working days: needs 2 days to cure)",
        "waited on by:",
        "  review  [open]",
    ];
    assert ok(["person", "bob"]).lines == [
        "bob",
        "teams: eng",
        "open items:",
        "  build  task  lead",
    ];
    assert ok(["team", "eng"]).lines == [
        "eng: 2 members",
        "  ann  leads 1 open item",
        "  bob  leads 1 open item",
    ];
}

test "the chain questions answer through the command line" {
    fresh("t5");
    demo();
    assert ok(["blocked-by", "launch"]).lines == [
        "'launch' waits for 3 items, 3 still open, nearest first:",
        "  1 step   review  approval  open",
        "  1 step   spec    task      open",
        "  2 steps  build   task      open",
    ];
    assert ok(["impact", "spec"]).lines == [
        "if 'spec' slips, 3 items move, nearest first:",
        "  1 step   build   task       open",
        "  1 step   launch  milestone  open",
        "  2 steps  review  approval   open",
    ];
    assert ok(["ready"]).lines == [
        "1 item could start today:",
        "  spec  task  2 working days  lead ann",
    ];
    assert ok(["unowned", "launch"]).lines == [
        "build  (task, 2 steps back from 'launch') is open and has no lead",
    ];
    ok(["done", "spec"]);
    assert ok(["ready"]).lines[1].startswith("  build");
}

test "a wait that would make a loop is refused, the loop named, the plan unchanged" {
    fresh("t6");
    demo();
    before = open(plan_path(plan_file)).read();
    r = pb(["wait", "spec", "launch"]);
    assert r.code == 1;
    assert "would make a loop: 'spec' waits for 'launch', which waits for 'spec'"
        in r.text(), r.text();
    r = pb(["wait", "spec", "review"]);
    assert r.code == 1;
    assert "'spec' waits for 'review', which waits for 'build', which waits for 'spec'"
        in r.text(), r.text();
    assert pb(["wait", "spec", "spec"]).code == 1;
    assert open(plan_path(plan_file)).read() == before;
}

test "schedule gives dates, the longest chain, and what a slip would do" {
    fresh("t7");
    demo();
    lines = ok(["schedule"]).lines;
    assert lines[0]
        == "Demo: starts Mon 2027-01-04, finishes Fri 2027-01-15 (10 working days)", lines[0];
    assert lines[2].split() == ["*", "spec", "task", "Mon", "2027-01-04", "Tue", "2027-01-05", "0"];
    assert lines[3].split() == [
        "*",
        "build",
        "task",
        "Fri",
        "2027-01-08",
        "Thu",
        "2027-01-14",
        "0",
    ];
    assert lines[4].split() == [
        "*",
        "review",
        "approval",
        "Fri",
        "2027-01-15",
        "Fri",
        "2027-01-15",
        "0",
    ];
    r = ok(["schedule", "--if", "build+3"]);
    assert r.lines[-1]
        == "the project finish moves from Fri 2027-01-15 to Wed 2027-01-20: 3 working days later", r.lines[-1];
    ok(["add-holiday", "2027-01-11"]);
    assert ok(["schedule"]).lines[0].endswith("finishes Mon 2027-01-18 (10 working days)");
}

test "check reports every problem in a hand-edited plan and exits 1" {
    fresh("t8");
    write_plan("""{"project": "H", "start": "2027-01-04", "people": ["ann"],
        "items": [{"name": "ok", "kind": "approval", "estimate": 2},
                  {"name": "m", "kind": "milestone", "lead": "ann"},
                  {"name": "a", "kind": "task", "estimate": 1, "lead": "zed"},
                  {"name": "b", "kind": "task", "estimate": 1}],
        "waits": [{"item": "a", "waits_for": "b"}, {"item": "b", "waits_for": "a"},
                  {"item": "m", "waits_for": "nope"}]}""");
    r = pb(["check"]);
    assert r.code == 1;
    assert r.lines == [
        "approval 'ok' has an estimate; an approval always takes 1 working day",
        "approval 'ok' has no approver",
        "milestone 'm' has a lead; a milestone has nobody assigned",
        "task 'a': lead \"zed\" is no person in the plan",
        "wait {\"item\": \"m\", \"waits_for\": \"nope\"}: waits_for \"nope\" is no item in the plan",
        "loop: 'a' waits for 'b', which waits for 'a'",
    ], "\n".join(r.lines);
    demo_path = plan_path(plan_file);
    assert pb(["add-person", "bob"]).code == 1;
    assert "ok" in open(demo_path).read();
}

test "check passes a clean plan" {
    fresh("t9");
    demo();
    assert ok(["check"]).lines == [f"{plan_path(plan_file)}: no problems found"];
}

test "no command hangs or crashes on a plan with a loop" {
    fresh("t10");
    write_plan(LOOPED);
    for args in [
        ["items"],
        ["people"],
        ["teams"],
        ["show", "a"],
        ["show", "m"],
        ["person", "ann"],
        ["blocked-by", "a"],
        ["blocked-by", "m"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "m"],
        ["schedule"],
        ["schedule", "--if", "a+1"],
        ["check"],
        ["done", "a"],
        ["wait", "m", "a"],
    ] {
        r = pb(args);
        assert r.code in [0, 1], f"{args}: exit {r.code}: {r.text()}";
        assert "something went wrong" not in r.text(), r.text();
    }
    assert ok(["blocked-by", "m"]).lines[1:] == [
        "  1 step   c  task  open",
        "  2 steps  a  task  open",
        "  3 steps  b  task  open",
    ];
    r = pb(["schedule"]);
    assert r.code == 1
        and "loop: 'a' waits for 'b', which waits for 'c', which waits for 'a'"
            in r.text(), r.text();
    assert pb(["check"]).lines == [
        "loop: 'a' waits for 'b', which waits for 'c', which waits for 'a'",
    ];
}
