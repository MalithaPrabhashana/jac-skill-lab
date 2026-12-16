import os;

def plan_file(called: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], called);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def run(path: str, words: list[str]) -> int {
    return main(["--file", path] + words);
}

test "commands that work exit 0, a wrong name 1, a wrong command line 2" {
    path = plan_file("exits.json");
    assert run(path, ["init", "P", "--start", "2027-01-04"]) == 0;
    assert run(path, ["add-person", "ann"]) == 0;
    assert run(path, ["add-task", "a", "2"]) == 0;
    assert run(path, ["add-task", "b", "1"]) == 0;
    assert run(path, ["wait", "b", "a", "--gap", "1", "--reason", "dry"]) == 0;
    assert run(path, ["assign", "a", "ann"]) == 0;
    assert run(path, ["schedule"]) == 0;
    assert run(path, ["schedule", "--if", "a+2"]) == 0;
    assert run(path, ["blocked-by", "b"]) == 0;
    assert run(path, ["check"]) == 0;
    assert run(path, ["show", "nope"]) == 1;
    assert run(path, ["assign", "a", "nobody"]) == 1;
    assert run(path, ["schedule", "--if", "a"]) == 2;
    assert run(path, ["add-task", "c", "many"]) == 2;
    assert run(path, ["frobnicate"]) == 2;
    assert run(path, []) == 2;
    assert run(path, ["--help"]) == 0;
    assert run(path, ["schedule", "--help"]) == 0;
}

test "a wait that would make a loop is refused and the plan is unchanged" {
    path = plan_file("loop.json");
    run(path, ["init", "P", "--start", "2027-01-04"]);
    for nm in ["a", "b", "c"] {
        run(path, ["add-task", nm, "1"]);
    }
    run(path, ["wait", "b", "a"]);
    run(path, ["wait", "c", "b"]);
    before = open(path).read();
    assert run(path, ["wait", "a", "c"]) == 1;
    assert run(path, ["wait", "a", "a"]) == 1;
    assert open(path).read() == before;
    assert run(path, ["check"]) == 0;
}

test "a plan with a loop made by hand: check fails, reads end, changes are refused" {
    path = plan_file("handloop.json");
    with open(path, "w") as f {
        f.write(
            "{\"project\": \"P\", \"start\": \"2027-01-04\", \"people\": [], \"teams\": [], "
            "\"items\": [{\"name\": \"a\", \"kind\": \"task\", \"estimate\": 1, \"waits_for\": "
            "[{\"item\": \"b\"}]}, {\"name\": \"b\", \"kind\": \"task\", \"estimate\": 1, "
            "\"waits_for\": [{\"item\": \"a\"}]}]}",
        );
    }
    assert run(path, ["check"]) == 1;
    assert run(path, ["schedule"]) == 1;
    assert run(path, ["blocked-by", "a"]) == 0;
    assert run(path, ["impact", "a"]) == 0;
    assert run(path, ["unowned", "a"]) == 0;
    assert run(path, ["ready"]) == 0;
    assert run(path, ["show", "a"]) == 0;
    assert run(path, ["add-task", "c", "1"]) == 1;
}

test "a milestone cannot be marked done by hand" {
    path = plan_file("milestone.json");
    run(path, ["init", "P", "--start", "2027-01-04"]);
    run(path, ["add-milestone", "m"]);
    assert run(path, ["done", "m"]) == 1;
}
