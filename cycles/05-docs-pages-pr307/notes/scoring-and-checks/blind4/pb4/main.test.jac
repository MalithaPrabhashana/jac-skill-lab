test "exit status: 0 when it worked, 1 for a wrong plan or name, 2 for a wrong command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "status.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    assert run(["--file", path, "init", "Status", "--start", "2027-01-04"]) == 0;
    assert run(["--file", path, "add", "task", "a", "--estimate", "2"]) == 0;
    assert run(["add", "task", "b", "--estimate", "1", "--file", path]) == 0;
    assert run(["--file", path, "wait", "b", "a", "--gap", "1", "--reason", "settle"]) == 0;
    assert run(["--file", path, "blocked-by", "b"]) == 0;
    assert run(["--file", path, "schedule", "--if", "a+2"]) == 0;
    assert run(["--file", path, "check"]) == 0;
    assert run(["--file", path, "blocked-by", "nothing"]) == 1;
    assert run(["--file", path, "wait", "a", "b"]) == 1;
    assert run(["--file", path, "init", "Again", "--start", "2027-01-04"]) == 1;
    assert run(["--file", path, "schedule", "--if", "nothing+2"]) == 1;
    assert run(["--file", path, "schedule", "--if", "a"]) == 2;
    for argv in [
        ["frobnicate"],
        ["add", "task", "c"],
        ["add", "task", "c", "--estimate", "many"],
        [],
    ] {
        try {
            run(["--file", path] + argv);
            assert False, f"{argv} was accepted";
        } except SystemExit as e {
            assert e.code == 2, f"{argv} exited {e.code}";
        }
    }
}

test "check exits 1 on a hand-edited plan with a loop, and changes are refused" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "looped.json");
    with open(path, "w") as f {
        f.write(
            '{"project": "L", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
            '"estimate": 1, "waits_for": [{"item": "b"}]}, {"name": "b", "kind": "task", '
            '"estimate": 1, "waits_for": [{"item": "a"}]}]}',
        );
    }
    assert check_file(path) == ["loop: a -> b -> a"];
    assert run(["--file", path, "check"]) == 1;
    assert run(["--file", path, "add", "task", "c", "--estimate", "1"]) == 1;
    for argv in [
        ["blocked-by", "a"],
        ["impact", "a"],
        ["ready"],
        ["unowned", "a"],
        ["list"],
        ["show", "item", "a"],
    ] {
        assert run(["--file", path] + argv) == 0, f"{argv} failed";
    }
    assert run(["--file", path, "schedule"]) == 1;
}
