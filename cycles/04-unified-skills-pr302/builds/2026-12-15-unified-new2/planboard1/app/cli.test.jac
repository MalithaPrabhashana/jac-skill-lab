import json;

def fresh_file(called: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], called);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def pb(path: str, words: str) -> Reply {
    return run_cli(["--file", path] + words.split());
}

def ok(path: str, words: str) -> list[str] {
    r = pb(path, words);
    assert r.code == 0, f"{words}: {r.code} {r.out} {r.err}";
    return r.out;
}

def small_plan(called: str) -> str {
    path = fresh_file(called);
    for words in [
        "init Web --start 2027-01-04",
        "add person ann",
        "add person bob",
        "add team eng",
        "join ann eng",
        "join bob eng",
        "add task spec --estimate 2",
        "add task build --estimate 3",
        "add approval signoff --approver bob",
        "add milestone launch",
        "assign spec ann",
        "assign build bob --as helper",
        "wait build spec --gap 1",
        "wait signoff build",
        "wait launch signoff",
    ] {
        ok(path, words);
    }
    return path;
}

test "help explains the program and each command, with status 0" {
    r = run_cli(["--help"]);
    assert r.code == 0;
    assert any("blocked-by" in line for line in r.out);
    r = run_cli(["schedule", "--help"]);
    assert r.code == 0;
    assert any("--if ITEM+N" in line for line in r.out);
}

test "a wrong command line is status 2" {
    assert run_cli([]).code == 2;
    assert run_cli(["frobnicate"]).code == 2;
    path = small_plan("usage.json");
    assert pb(path, "add task x").code == 2;
    assert pb(path, "add task x --estimate 0").code == 2;
    assert pb(path, "add task bad/name --estimate 1").code == 2;
    assert pb(path, "wait build spec --gap -1").code == 2;
    assert pb(path, "schedule --if build").code == 2;
    assert pb(path, "holiday add 2027-02-30").code == 2;
}

test "a wrong name or plan is status 1" {
    path = small_plan("names.json");
    assert pb(path, "show item ghost").code == 1;
    assert pb(path, "assign spec nobody").code == 1;
    assert pb(path, "assign spec bob").code == 1;
    assert pb(path, "done launch").code == 1;
    assert pb(path, "assign launch ann").code == 1;
    assert pb(path, "init Again --start 2027-01-04").code == 1;
    assert pb(fresh_file("missing.json"), "list items").code == 1;
}

test "the plan keeps what each command says" {
    path = small_plan("keeps.json");
    assert ok(path, "show item build") == [
        "build: task, 3 working days, open",
        "lead: nobody",
        "helpers: bob",
        "waits for:",
        "  spec  task  open  gap 1",
        "waited on by:",
        "  signoff  approval  open  no gap",
    ];
    assert ok(path, "show person bob") == [
        "bob",
        "teams: eng",
        "open items:",
        "  build    task      helper",
        "  signoff  approval  approver",
    ];
    assert ok(path, "show team eng") == [
        "eng",
        "members:",
        "  ann  leads 1 open item",
        "  bob  leads 0 open items",
    ];
}

test "chain questions answer one item a line" {
    path = small_plan("chains.json");
    assert ok(path, "blocked-by launch") == [
        "signoff  approval  open  1 step",
        "build    task      open  2 steps",
        "spec     task      open  3 steps",
    ];
    assert ok(path, "impact build") == [
        "signoff  approval   open  1 step",
        "launch   milestone  open  2 steps",
    ];
    assert ok(path, "ready") == ["spec  task  2d  lead ann"];
    assert ok(path, "unowned launch") == ["build  task  open  2 steps  no lead"];
    ok(path, "done spec");
    assert ok(path, "ready") == ["build  task  3d  no lead"];
}

test "schedule and what-if from the command line" {
    path = small_plan("sched.json");
    out = ok(path, "schedule");
    assert "project finishes Tue 2027-01-12, after 7 working days" in out, str(out);
    out = ok(path, "schedule --if build+2");
    assert any("the finish moves by 2 working days" in line for line in out), str(out);
    assert pb(path, "schedule --if launch+1").code == 1;
}

test "a wait that would make a loop is refused, and names the loop" {
    path = small_plan("loop.json");
    r = pb(path, "wait spec launch");
    assert r.code == 1;
    assert any("spec -> launch -> signoff -> build -> spec" in line for line in r.err), str(r.err);
    assert pb(path, "wait spec spec").code == 1;
    assert ok(path, "check") == [f"{path}: no problems found"];
}

test "check reports every problem in a plan edited by hand, and nothing hangs on its loop" {
    path = fresh_file("hand.json");
    with open(path, "w") as f {
        f.write(
            json.dumps({
                "project": "Hand",
                "start": "2027-01-04",
                "people": [{"name": "ann"}],
                "items": [
                    {"name": "a", "kind": "task", "estimate": 1},
                    {"name": "b", "kind": "task", "estimate": 1},
                    {"name": "ok", "kind": "approval", "estimate": 2},
                    {"name": "m", "kind": "milestone", "lead": "ann"},
                ],
                "waits": [
                    {"item": "a", "on": "b"},
                    {"item": "b", "on": "a"},
                    {"item": "m", "on": "a"},
                    {"item": "m", "on": "ghost"},
                ],
            }),
        );
    }
    r = pb(path, "check");
    assert r.code == 1;
    assert r.out == [
        "item 'ok': an approval has no estimate (it always takes 1 working day)",
        "item 'ok': approval has no approver",
        "item 'm': a milestone has nobody assigned",
        "wait 'm' on 'ghost': item 'ghost' does not exist",
        "loop: a -> b -> a (each waits for the next)",
    ], str(r.out);
    for words in ["blocked-by m", "impact a", "ready", "unowned m", "list items", "show item a"] {
        assert pb(path, words).code == 0, words;
    }
    assert pb(path, "schedule").code == 1;
    assert pb(path, "add person bob").code == 1;
}
