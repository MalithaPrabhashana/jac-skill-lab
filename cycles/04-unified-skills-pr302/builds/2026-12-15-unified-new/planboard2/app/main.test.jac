import json;

glob cleared: bool = False;

def plan_file -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    if not cleared {
        cleared = True;
        if os.path.exists(path) {
            os.remove(path);
        }
    }
    return path;
}

def pb(words: str) -> Outcome {
    return execute(["--file", plan_file()] + words.split(" "));
}

def ok(words: str) -> list[str] {
    r = pb(words);
    assert r.code == 0, f"{words}: {r.err}";
    return r.out;
}

def rocket {
    for words in [
        "init Rocket --start 2027-01-04",
        "add-person ann",
        "add-person bob",
        "add-person cy",
        "add-team eng",
        "join ann eng",
        "join bob eng",
        "add-holiday 2027-01-08",
        "add-task spec --days 2",
        "add-task pour --days 1",
        "add-task build --days 5",
        "add-task paint --days 1",
        "add-approval review --approver cy",
        "add-milestone launch",
        "wait pour spec",
        "wait build pour --gap 2",
        "wait paint pour",
        "wait review build",
        "wait review paint",
        "wait launch review",
        "wait launch spec",
        "assign spec ann --as lead",
        "assign build ann --as lead",
        "assign build bob --as helper",
    ] {
        ok(words);
    }
}

def write_plan(raw: dict[str, any]) {
    with open(plan_file(), "w") as f {
        f.write(json.dumps(raw));
    }
}

def looped -> dict[str, any] {
    return {
        "project": "Loopy",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [
            {
                "name": "a",
                "kind": "task",
                "estimate": 1,
                "lead": "ann",
                "waits_for": [{"item": "c"}],
            },
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
            {
                "name": "c",
                "kind": "task",
                "estimate": 1,
                "waits_for": [{"item": "b"}, {"item": "d"}],
            },
            {"name": "d", "kind": "task", "estimate": 2},
            {"name": "e", "kind": "milestone", "waits_for": [{"item": "a"}, {"item": "e"}]},
        ],
    };
}

test "init makes an empty plan and will not overwrite one" {
    ok("init Rocket --start 2027-01-04");
    assert ok("list items") == ["no items"];
    assert pb("init Again --start 2027-01-04").code == 1;
    raw: dict[str, any] = json.loads(open(plan_file()).read());
    assert raw["project"] == "Rocket" and raw["start"] == "2027-01-04";
}

test "the command line is checked: exit 2" {
    assert pb("bogus").code == 2;
    assert execute(["--file", plan_file()]).code == 2;
    assert pb("add-task x --days many").code == 2;
    assert pb("init Rocket").code == 2;
    assert pb("assign a b --as boss").code == 2;
    assert pb("schedule --if build").code == 2;
    assert pb("schedule --if build+x").code == 2;
    assert pb("list --help").code == 0;
}

test "a wrong plan or name: exit 1" {
    assert pb("list items").code == 1;
    ok("init Rocket --start 2027-01-04");
    assert pb("show nothing").code == 1;
    assert pb("add-approval ap --approver nobody").code == 1;
    assert pb("add-task t --days -1").code == 1;
    assert pb("init Rocket --start 2027-02-30").code == 1;
    ok("add-person ann");
    assert pb("add-person ann").code == 1;
}

test "three kinds of item, and done" {
    rocket();
    lines = ok("list items");
    assert lines[0].split() == ["spec", "task", "2d", "open", "lead", "ann"];
    assert lines[4].split() == ["review", "approval", "1d", "open", "approver", "cy"];
    assert lines[5].split() == ["launch", "milestone", "-", "open"];
    assert pb("done launch").code == 1;
    ok("done spec");
    assert pb("done spec").code == 1;
    for x in ["pour", "build", "paint", "review"] {
        ok(f"done {x}");
    }
    assert ok("list items")[5].split() == ["launch", "milestone", "-", "done"];
}

test "people and teams" {
    rocket();
    ok("add-team ops");
    ok("join ann ops");
    assert pb("join ann ops").code == 1;
    assert [l.split() for l in ok("list teams")] == [
        ["eng", "members:", "ann,", "bob"],
        ["ops", "members:", "ann"],
    ];
    assert ok("list people")[0].split() == ["ann", "teams:", "eng,", "ops"];
    ok("leave ann ops");
    assert ok("list people")[0].split() == ["ann", "teams:", "eng"];
}

test "one lead at most, any number of helpers, nobody on a milestone" {
    rocket();
    assert pb("assign build cy --as lead").code == 1;
    ok("assign build cy --as helper");
    assert pb("assign launch ann --as lead").code == 1;
    assert pb("assign review ann --as lead").code == 1;
    ok("assign review ann --as approver");
    lines = ok("show build");
    assert "  lead: ann" in lines and "  helpers: bob, cy" in lines;
    assert "  approver: ann" in ok("show review");
    ok("unassign build ann");
    ok("assign build bob --as lead");
    lines = ok("show build");
    assert "  lead: bob" in lines and "  helpers: cy" in lines;
}

test "show an item: its waits both ways, with gap and reason" {
    rocket();
    ok("unwait build pour");
    ok("wait build pour --gap 2 --reason needs-curing");
    lines = ok("show build");
    i = lines.index("  waits for:");
    assert lines[i + 1].split() == [
        "pour",
        "task",
        "open",
        "gap",
        "2",
        "working",
        "days",
        "needs-curing",
    ];
    j = lines.index("  waited on by:");
    assert lines[j + 1].split() == ["review", "approval", "open", "no", "gap"];
}

test "show a person and a team" {
    rocket();
    lines = ok("show-person ann");
    assert lines[1] == "  teams: eng";
    assert [l.split() for l in lines[3:]] == [["spec", "task", "lead"], ["build", "task", "lead"]];
    assert [l.split() for l in ok("show-person bob")[3:]] == [["build", "task", "helper"]];
    ok("done spec");
    lines = ok("show-team eng");
    assert [l.split() for l in lines[2:]] == [
        ["ann", "leads", "1", "open", "item"],
        ["bob", "leads", "0", "open", "items"],
    ];
}

test "blocked-by and impact through the command line" {
    rocket();
    assert [l.split()[:2] for l in ok("blocked-by launch")] == [
        ["review", "1"],
        ["spec", "1"],
        ["build", "2"],
        ["paint", "2"],
        ["pour", "3"],
    ];
    assert [l.split()[:2] for l in ok("impact pour")] == [
        ["build", "1"],
        ["paint", "1"],
        ["review", "2"],
        ["launch", "3"],
    ];
    assert ok("impact launch") == ["nothing waits for launch"];
}

test "ready and unowned through the command line" {
    rocket();
    assert [l.split()[0] for l in ok("ready")] == ["spec"];
    ok("done spec");
    assert [l.split()[0] for l in ok("ready")] == ["pour"];
    assert ok("unowned launch")[0].split()[0:3] == ["paint", "2", "steps"];
    ok("assign paint cy --as lead");
    assert ok("unowned launch")[0].split()[0:3] == ["pour", "3", "steps"];
}

test "the schedule: dates, the longest chain and the finish" {
    rocket();
    lines = ok("schedule");
    spec_line = [l for l in lines if " spec " in l][0];
    assert spec_line.startswith("*") and "Mon 2027-01-04  Tue 2027-01-05" in spec_line;
    assert "Wed 2027-01-06  Wed 2027-01-06" in [l for l in lines if " pour " in l][0];
    build_line = [l for l in lines if " build " in l][0];
    assert build_line.startswith("*")
        and "Tue 2027-01-12" in build_line
        and "Mon 2027-01-18" in build_line;
    paint_line = [l for l in lines if " paint " in l][0];
    assert not paint_line.startswith("*") and "6 working days of room" in paint_line;
    assert "project finishes Tue 2027-01-19, after 11 working days" in lines;
}

test "the schedule as if an item slipped" {
    rocket();
    lines = ok("schedule --if paint+6");
    assert "the finish does not move: it stays Tue 2027-01-19" in lines;
    lines = ok("schedule --if paint+7");
    assert "the finish moves 1 working day later (1 calendar day): from Tue 2027-01-19 to Wed "
        "2027-01-20"
        in lines;
    lines = ok("schedule --if build+3");
    assert "the finish moves 3 working days later (3 calendar days): from Tue 2027-01-19 to Fri "
        "2027-01-22"
        in lines;
    ok("done spec");
    assert pb("schedule --if spec+1").code == 1;
}

test "done items leave the schedule" {
    rocket();
    for x in ["spec", "pour"] {
        ok(f"done {x}");
    }
    lines = ok("schedule");
    assert not [l for l in lines if " spec " in l or " pour " in l];
    assert "project finishes Tue 2027-01-12, after 6 working days" in lines;
    for x in ["build", "paint", "review"] {
        ok(f"done {x}");
    }
    assert "everything is done: nothing is left to schedule" in ok("schedule");
}

test "a wait that makes a loop is refused, and named" {
    rocket();
    r = pb("wait spec launch");
    assert r.code == 1;
    assert "spec -> launch -> spec" in r.err[0], str(r.err);
    r = pb("wait pour review");
    assert r.code == 1 and "pour -> review -> build -> pour" in r.err[0], str(r.err);
    assert pb("wait spec spec").code == 1;
}

test "check names every loop in a plan edited by hand" {
    write_plan(looped());
    r = pb("check");
    assert r.code == 1;
    assert "loop: a -> c -> b -> a (each waits for the next)" in r.out;
    assert "loop: e -> e (each waits for the next)" in r.out;
}

test "no command hangs or crashes on a plan with a loop" {
    write_plan(looped());
    for words in [
        "list items",
        "show a",
        "show e",
        "show-person ann",
        "blocked-by a",
        "blocked-by e",
        "impact d",
        "ready",
        "unowned e",
        "schedule",
        "schedule --if d+2",
        "check",
        "done d",
        "wait d e",
    ] {
        r = pb(words);
        assert r.code in [0, 1], f"{words}: {r.code} {r.err}";
    }
    r = pb("schedule");
    assert r.code == 1 and "a -> c -> b -> a" in r.err[0], str(r.err);
    assert [l.split()[0] for l in ok("blocked-by a")] == ["c", "b", "d"];
    ok("unwait a c");
    ok("unwait e e");
    assert ok("check") == [plan_file() + ": no problems found"];
    assert ok("schedule")[-2] == "project finishes Wed 2027-01-06, after 3 working days";
}

test "a plan with unknown names is refused until it is fixed" {
    raw = looped();
    items: list[any] = raw["items"];
    items.append({"name": "f", "kind": "task", "estimate": 1, "lead": "ghost"});
    write_plan(raw);
    r = pb("list items");
    assert r.code == 1 and "ghost" in r.err[0], str(r.err);
    r = pb("check");
    assert r.code == 1
        and "the lead of 'f' is 'ghost', and there is no person named 'ghost'" in r.out;
}

test "a file that is no plan" {
    with open(plan_file(), "w") as f {
        f.write("{\"project\": ");
    }
    assert pb("check").code == 1;
    assert pb("ready").code == 1;
}

test "the plan file survives a round trip" {
    rocket();
    ok("wait paint spec --gap 1 --reason dry");
    before = open(plan_file()).read();
    ok("add-person dee");
    ok("join dee eng");
    ok("leave dee eng");
    raw: dict[str, any] = json.loads(open(plan_file()).read());
    people: list[any] = raw["people"];
    people.remove("dee");
    assert json.dumps(raw, indent=2) + "\n" == before;
}
