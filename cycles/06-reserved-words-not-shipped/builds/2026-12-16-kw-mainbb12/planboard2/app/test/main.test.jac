import json;

def plan_path -> str {
    return os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
}

def board(words: str) -> int {
    return run(["--file", plan_path()] + words.split(" "));
}

def plan_text -> str {
    with open(plan_path(), encoding="utf-8") as handle {
        return handle.read();
    }
}

def write_plan(doc: dict[str, any]) {
    with open(plan_path(), "w", encoding="utf-8") as handle {
        handle.write(json.dumps(doc));
    }
}

def small_house {
    assert board("init House --start 2027-01-04") == 0;
    for line in [
        "add person ann",
        "add task dig --estimate 3",
        "add task pour --estimate 2",
        "add approval permit --approver ann",
        "add milestone slab",
        "wait pour --for dig --gap 2",
        "wait pour --for permit",
        "wait slab --for pour",
    ] {
        assert board(line) == 0, line;
    }
}

test "exit status 2 when the command line is wrong" {
    assert run([]) == 2;
    assert run(["nonsense"]) == 2;
    assert run(["add", "task", "x"]) == 2;
    assert run(["add", "task", "x", "--estimate", "many"]) == 2;
    assert run(["init", "x", "--start", "2027-02-30"]) == 2;
    assert run(["schedule", "--if", "dig"]) == 2;
}

test "help exits 0" {
    assert run(["--help"]) == 0;
    assert run(["schedule", "--help"]) == 0;
    assert run(["add", "task", "--help"]) == 0;
}

test "exit status 1 when the plan or a name is wrong" {
    assert board("list items") == 1;
    small_house();
    assert board("show nothing") == 1;
    assert board("done slab") == 1;
    assert board("assign dig nobody") == 1;
    assert board("add task dig --estimate 1") == 1;
    assert board("schedule --if nothing+2") == 1;
    assert board("init Again --start 2027-01-04") == 1;
}

test "a plan made from the command line is kept in the file and checks clean" {
    small_house();
    assert board("done dig") == 0;
    doc: dict[str, any] = json.loads(plan_text());
    assert doc["project"] == "House";
    assert [i["name"] for i in doc["items"]] == ["dig", "pour", "permit", "slab"];
    assert board("check") == 0;
    for line in [
        "blocked-by slab",
        "impact dig",
        "ready",
        "unowned slab",
        "schedule",
        "schedule --if permit+4",
        "show pour",
        "person ann",
        "list items",
    ] {
        assert board(line) == 0, line;
    }
}

test "a wait that would make a loop is refused and the file is left as it was" {
    small_house();
    before = plan_text();
    assert board("wait dig --for slab") == 1;
    assert board("wait dig --for dig") == 1;
    assert plan_text() == before;
}

test "check reports a hand-edited plan's problems and loops with status 1" {
    write_plan({
        "project": "x",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": ["b"]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": ["a"]},
            {"name": "ok", "kind": "approval"},
        ],
    });
    assert board("check") == 1;
    assert board("add person bob") == 1;
}

test "no command hangs or crashes on a plan with loops" {
    write_plan({
        "project": "x",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": ["b"]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": ["m"]},
            {"name": "m", "kind": "milestone", "waits_for": ["a"]},
            {"name": "s", "kind": "task", "estimate": 1, "waits_for": ["s"]},
            {"name": "end", "kind": "milestone", "waits_for": ["m", "s"]},
        ],
    });
    for line in [
        "list items",
        "show m",
        "blocked-by end",
        "impact a",
        "ready",
        "unowned end",
        "person ann",
        "list teams",
    ] {
        assert board(line) == 0, line;
    }
    assert board("schedule") == 1;
    assert board("schedule --if a+1") == 1;
    assert board("check") == 1;
}

test "a file that is not a plan is an error, not a crash" {
    with open(plan_path(), "w", encoding="utf-8") as handle {
        handle.write("{ not json");
    }
    assert board("check") == 1;
    assert board("list items") == 1;
    with open(plan_path(), "w", encoding="utf-8") as handle {
        handle.write("[1, 2]");
    }
    assert board("schedule") == 1;
}
