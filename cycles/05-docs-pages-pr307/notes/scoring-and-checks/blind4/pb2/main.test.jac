test "exit status is 0 when it worked, 1 for a wrong plan or name, 2 for a wrong command line" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "status.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    f = ["--file", path];
    assert main(f + ["show", "item", "x"]) == 1;
    assert main(f + ["init", "Shed", "--start", "2027-01-04"]) == 0;
    assert main(f + ["init", "Shed", "--start", "2027-01-04"]) == 1;
    assert main(f + ["add", "task", "a", "--days", "2"]) == 0;
    assert main(f + ["show", "item", "nope"]) == 1;
    assert main(f + ["done", "nope"]) == 1;
    assert main(f + ["add", "approval", "ok", "--approver", "nobody"]) == 1;
    for bad in [
        ["frob"],
        ["add", "task", "b"],
        ["add", "task", "b", "--days", "x"],
        ["schedule", "--if"],
        [],
    ] {
        code: any = None;
        try {
            main(f + bad);
        } except SystemExit as e {
            code = e.code;
        }
        assert code == 2, f"{bad} gave {code}";
    }
}

test "a session on the command line, from init to schedule" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "session.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    p = build_parser();
    def run(args: list[str]) -> list[str] {
        return execute(p.parse_args(["--file", path] + args));
    }
    run(["init", "Shed", "--start", "2027-01-04"]);
    run(["add", "person", "ann"]);
    run(["add", "person", "cy"]);
    run(["add", "team", "build"]);
    run(["join", "ann", "build"]);
    run(["add", "task", "pour", "--days", "1"]);
    run(["add", "task", "frame", "--days", "2"]);
    run(["add", "approval", "inspect", "--approver", "cy"]);
    run(["add", "milestone", "done"]);
    run(["assign", "ann", "pour"]);
    run(["wait", "frame", "pour", "--gap", "2", "--reason", "needs 2 days to cure"]);
    run(["wait", "inspect", "frame"]);
    run(["wait", "done", "inspect"]);
    shown = run(["show", "item", "frame"]);
    assert "  pour  open  (gap 2 days, needs 2 days to cure)" in shown, str(shown);
    assert run(["show", "team", "build"])[-1] == "  ann  leads 1 open item";
    assert "  pour  task  lead" in run(["show", "person", "ann"]);
    assert run(["ready"]) == ["pour  task  1 day  lead ann"];
    assert run(["unowned", "done"]) == ["frame: task, 2 steps back, open, no lead"];
    up = run(["blocked-by", "done"]);
    assert up[1:] == [
        "  1 step   inspect  approval  open",
        "  2 steps  frame    task      open",
        "  3 steps  pour     task      open",
    ], str(up);
    sched = run(["schedule"]);
    assert sched[0] == "Shed: starts Mon 2027-01-04, finishes Mon 2027-01-11 (6 working days)", str(
        sched
    );
    moved = run(["schedule", "--if", "frame+1"]);
    assert moved[-1].startswith("the project finish moves 1 working day later"), str(moved);
    try {
        run(["wait", "pour", "done"]);
        assert False, "a loop was accepted";
    } except PlanError as e {
        assert "pour -> done -> inspect -> frame -> pour" in str(e), str(e);
    }
    run(["done", "pour"]);
    assert run(["ready"]) == ["frame  task  2 days  no lead"];
}

test "check names every problem of a hand-edited file and exits 1" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "edited.json");
    with open(path, "w") as out {
        out.write(
            '{"project": "Bad", "start": "2027-01-04", "people": ["ann"], "items": ['
                + '{"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},'
                + '{"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},'
                + '{"name": "ok", "kind": "approval", "estimate": 3},'
                + '{"name": "m", "kind": "milestone", "lead": "ann"}]}',
        );
    }
    lines = execute(build_parser().parse_args(["--file", path, "check"]));
    text = "\n".join(lines);
    assert lines[0].endswith("4 problems"), text;
    assert "loop: a -> b -> a" in text
        and "'ok': an approval needs exactly one approver" in text, text;
    assert main(["--file", path, "check"]) == 1;
    for args in [
        ["ready"],
        ["blocked-by", "a"],
        ["impact", "b"],
        ["unowned", "a"],
        ["list", "items"],
        ["show", "item", "a"],
    ] {
        assert main(["--file", path] + args) == 0, f"{args}";
    }
    assert main(["--file", path, "schedule"]) == 1;
    assert main(["--file", path, "add", "person", "bob"]) == 1;
}

test "a file that is no plan is refused with status 1" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "junk.json");
    with open(path, "w") as out {
        out.write("{not json");
    }
    assert main(["--file", path, "list", "items"]) == 1;
    with open(path, "w") as out {
        out.write("[1, 2]");
    }
    assert main(["--file", path, "check"]) == 1;
}
