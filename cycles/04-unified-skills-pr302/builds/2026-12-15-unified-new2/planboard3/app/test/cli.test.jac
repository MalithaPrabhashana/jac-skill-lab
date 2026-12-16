def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def pb(path: str, words: list[str]) -> int {
    return run(["--file", path] + words);
}

test "exit status is 0 when it worked, 1 for a wrong name, 2 for a wrong command line" {
    path = fresh("status.json");
    assert pb(path, ["init", "Demo", "--start", "2027-01-04"]) == 0;
    assert pb(path, ["init", "Demo", "--start", "2027-01-04"]) == 1;
    assert pb(path, ["add-person", "ann"]) == 0;
    assert pb(path, ["add-task", "a", "--estimate", "2"]) == 0;
    assert pb(path, ["add-task", "z", "--estimate", "0"]) == 2;
    assert pb(path, ["add-task", "z"]) == 2;
    assert pb(path, ["assign", "a", "nobody", "--lead"]) == 1;
    assert pb(path, ["assign", "a", "ann"]) == 2;
    assert pb(path, ["assign", "a", "ann", "--lead"]) == 0;
    assert pb(path, ["show", "nope"]) == 1;
    assert pb(path, ["frobnicate"]) == 2;
    assert pb(path, ["--help"]) == 0;
    assert pb(path, ["schedule", "--if", "a3"]) == 2;
    assert pb(path, ["schedule", "--if", "a+3"]) == 0;
    assert run(["--file", fresh("none.json"), "list", "items"]) == 1;
}

test "a wait that would make a loop is refused and the plan is unchanged" {
    path = fresh("loop.json");
    assert pb(path, ["init", "Demo", "--start", "2027-01-04"]) == 0;
    for name in ["a", "b", "c"] {
        assert pb(path, ["add-task", name, "--estimate", "1"]) == 0;
    }
    assert pb(path, ["wait", "b", "a"]) == 0;
    assert pb(path, ["wait", "c", "b", "--gap", "2", "--reason", "cure"]) == 0;
    assert pb(path, ["wait", "a", "c"]) == 1;
    assert pb(path, ["wait", "a", "a"]) == 1;
    with open(path) as f {
        text = f.read();
    }
    assert '"for": "c"' not in text.split('"name": "b"')[0];
    assert pb(path, ["check"]) == 0;
}

test "a milestone cannot be marked done, and approvals have no lead" {
    path = fresh("kinds.json");
    assert pb(path, ["init", "Demo", "--start", "2027-01-04"]) == 0;
    assert pb(path, ["add-person", "ann"]) == 0;
    assert pb(path, ["add-milestone", "m"]) == 0;
    assert pb(path, ["add-approval", "ok", "--approver", "ann"]) == 0;
    assert pb(path, ["done", "m"]) == 1;
    assert pb(path, ["assign", "ok", "ann", "--lead"]) == 1;
    assert pb(path, ["done", "ok"]) == 0;
}

test "check exits 1 on a plan edited by hand into a loop" {
    path = fresh("edited.json");
    with open(path, "w") as f {
        f.write(
            '{"project": "p", "start": "2027-01-04", "items": [{"name": "a", "kind": "task", '
            '"estimate": 1, "waits": [{"for": "b"}]}, {"name": "b", "kind": "task", "estimate": 1, '
            '"waits": [{"for": "a"}]}]}',
        );
    }
    assert pb(path, ["check"]) == 1;
    assert pb(path, ["schedule"]) == 1;
    assert pb(path, ["blocked-by", "a"]) == 0;
    assert pb(path, ["impact", "a"]) == 0;
    assert pb(path, ["ready"]) == 0;
    assert pb(path, ["unowned", "a"]) == 0;
    assert pb(path, ["unwait", "a", "b"]) == 0;
    assert pb(path, ["check"]) == 0;
}
