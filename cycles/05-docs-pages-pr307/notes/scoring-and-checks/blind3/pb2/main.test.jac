def fresh(name: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], name);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def pb(path: str, words: str) -> int {
    return run(["--file", path] + words.split());
}

def written(path: str, text: str) -> str {
    with open(path, "w") as f {
        f.write(text);
    }
    return path;
}

test "a plan is built up from the command line, and each step says it worked" {
    path = fresh("build.json");
    assert pb(path, "init Rocket --start 2027-01-04") == 0;
    for words in [
        "add-person ann",
        "add-person bob",
        "add-team eng",
        "join ann eng",
        "add-task design --days 3",
        "add-task build --days 5",
        "add-approval ok --approver bob",
        "add-milestone launch",
        "assign build ann",
        "assign build bob --as helper",
        "wait build design --gap 2",
        "wait ok build",
        "wait launch ok",
        "done design",
        "items",
        "show build",
        "person ann",
        "team eng",
        "blocked-by launch",
        "impact design",
        "ready",
        "unowned launch",
        "schedule",
        "schedule --if build+2",
        "holiday 2027-01-08",
        "check",
    ] {
        assert pb(path, words) == 0, words;
    }
    load_plan(path);
    assert is_done(item("design"));
    assert lead_of(item("build")).name == "ann";
    s = make_schedule({});
    assert s.finish_day().isoformat() == "2027-01-14";
}

test "a wrong name or a wrong plan is status 1, a wrong command line status 2" {
    path = fresh("status.json");
    assert pb(path, "items") == 1;
    assert pb(path, "init Rocket --start 2027-02-30") == 1;
    assert pb(path, "init Rocket --start 2027-01-04") == 0;
    assert pb(path, "init Again --start 2027-01-04") == 1;
    assert pb(path, "add-task a --days 1") == 0;
    assert pb(path, "add-task a --days 1") == 1;
    assert pb(path, "show nothing") == 1;
    assert pb(path, "add-approval ok --approver nobody") == 1;
    assert pb(path, "add-milestone m") == 0;
    assert pb(path, "done m") == 1;
    assert pb(path, "assign m a") == 1;
    assert pb(path, "frobnicate") == 2;
    assert pb(path, "add-task b --days many") == 2;
    assert pb(path, "add-task b") == 2;
    assert pb(path, "add-task b --days -1") == 2;
    assert pb(path, "wait a m --gap -2") == 2;
    assert pb(path, "schedule --if a") == 2;
    assert pb(path, "schedule --if a+x") == 2;
    assert pb(path, "schedule --if zz+1") == 1;
    assert run([]) == 2;
    assert run(["--help"]) == 0;
    assert run(["schedule", "--help"]) == 0;
}

test "a wait that would make a loop is refused, at any distance, and the plan is left as it was" {
    path = fresh("loop.json");
    pb(path, "init Rocket --start 2027-01-04");
    for name in ["a", "b", "c", "d"] {
        pb(path, f"add-task {name} --days 1");
    }
    assert pb(path, "wait b a") == 0;
    assert pb(path, "wait c b") == 0;
    assert pb(path, "wait d c") == 0;
    with open(path) as f {
        before = f.read();
    }
    assert pb(path, "wait a d") == 1;
    assert pb(path, "wait a a") == 1;
    with open(path) as f {
        assert f.read() == before;
    }
    load_plan(path);
    assert loop_if_waits(item("a"), item("d")) == [
        item("a"),
        item("d"),
        item("c"),
        item("b"),
        item("a"),
    ];
    assert pb(path, "check") == 0;
}

test "check reports every problem of a plan edited by hand, and other commands refuse it" {
    path = written(fresh("hand.json"), """{"project": "p", "start": "2027-01-04", "people": ["ann"],
           "items": [{"name": "ok", "kind": "approval", "estimate": 2},
                     {"name": "m", "kind": "milestone", "lead": "ann"},
                     {"name": "t", "kind": "task", "estimate": 1, "lead": "ghost"}],
           "waits": [{"item": "t", "on": "nowhere"}]}""");
    problems = load_plan(path) + rule_problems();
    assert len(problems) == 5, f"{problems}";
    assert pb(path, "check") == 1;
    assert pb(path, "items") == 1;
    assert pb(path, "schedule") == 1;
}

test "no command hangs or fails on a plan with loops, and the schedule names them" {
    path = written(
        fresh("loops.json"), """{"project": "p", "start": "2027-01-04", "people": ["ann"],
           "items": [{"name": "a", "kind": "task", "estimate": 1},
                     {"name": "b", "kind": "task", "estimate": 1, "lead": "ann"},
                     {"name": "c", "kind": "task", "estimate": 1},
                     {"name": "m", "kind": "milestone"}],
           "waits": [{"item": "a", "on": "b"}, {"item": "b", "on": "c"}, {"item": "c", "on": "a"},
                     {"item": "m", "on": "a"}, {"item": "m", "on": "m"}]}"""
    );
    for words in [
        "items",
        "show a",
        "show m",
        "person ann",
        "blocked-by m",
        "impact a",
        "ready",
        "unowned m",
        "done a",
    ] {
        assert pb(path, words) == 0, words;
    }
    assert pb(path, "check") == 1;
    assert pb(path, "schedule") == 1;
    load_plan(path);
    try {
        make_schedule({});
        assert False, "no error";
    } except PlanError as e {
        assert "a -> b -> c -> a" in str(e) and "m -> m" in str(e), str(e);
    }
    assert pb(path, "unwait c a") == 0;
    assert pb(path, "unwait m m") == 0;
    assert pb(path, "check") == 0;
    assert pb(path, "schedule") == 0;
}
