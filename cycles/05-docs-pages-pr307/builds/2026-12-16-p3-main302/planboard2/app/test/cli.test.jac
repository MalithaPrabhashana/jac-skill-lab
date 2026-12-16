def fresh(called: str) -> str {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], called);
    if os.path.exists(path) {
        os.remove(path);
    }
    return path;
}

def pb(path: str, words: list[str]) -> int {
    return run(["--file", path] + words);
}

def text_of(path: str) -> str {
    with open(path) as f {
        return f.read();
    }
}

def shed(called: str) -> str {
    path = fresh(called);
    assert pb(path, ["init", "Shed", "--start", "2027-01-04"]) == 0;
    for who in ["ann", "bob", "cy"] {
        assert pb(path, ["add-person", who]) == 0;
    }
    assert pb(path, ["add-task", "survey", "--estimate", "1"]) == 0;
    assert pb(path, ["add-approval", "permit", "--approver", "cy"]) == 0;
    assert pb(path, ["add-task", "slab", "--estimate", "2"]) == 0;
    assert pb(path, ["add-task", "walls", "--estimate", "3"]) == 0;
    assert pb(path, ["add-milestone", "finished"]) == 0;
    assert pb(path, ["wait", "permit", "survey"]) == 0;
    assert pb(path, ["wait", "slab", "permit"]) == 0;
    assert pb(path, ["wait", "walls", "slab", "--gap", "2", "--reason", "needs 2 days to cure"])
        == 0;
    assert pb(path, ["wait", "finished", "walls"]) == 0;
    return path;
}

def write_plan(called: str, doc: dict[str, any]) -> str {
    path = fresh(called);
    with open(path, "w") as f {
        f.write(json.dumps(doc));
    }
    return path;
}

test "help and a wrong command line" {
    assert run(["--help"]) == 0;
    assert run(["schedule", "--help"]) == 0;
    assert run([]) == 2;
    assert run(["frobnicate"]) == 2;
    path = shed("usage.json");
    assert pb(path, ["add-task", "x", "--estimate", "lots"]) == 2;
    assert pb(path, ["schedule", "--if", "walls"]) == 2;
    assert pb(path, ["schedule", "--if", "walls+x"]) == 2;
    assert pb(path, ["assign", "ann", "walls", "--as", "boss"]) == 2;
}

test "a wrong plan or name exits 1" {
    path = fresh("missing.json");
    assert pb(path, ["items"]) == 1;
    path = shed("names.json");
    assert pb(path, ["init", "Again", "--start", "2027-01-04"]) == 1;
    assert pb(path, ["show", "nothing"]) == 1;
    assert pb(path, ["add-person", "ann"]) == 1;
    assert pb(path, ["join", "ann", "noteam"]) == 1;
    assert pb(path, ["schedule", "--if", "nothing+2"]) == 1;
    assert pb(fresh("baddate.json"), ["init", "X", "--start", "2027-02-30"]) == 1;
}

test "the plan file keeps what the commands put in it" {
    path = shed("keep.json");
    assert pb(path, ["add-team", "crew"]) == 0;
    assert pb(path, ["join", "ann", "crew"]) == 0;
    assert pb(path, ["assign", "ann", "walls", "--as", "lead"]) == 0;
    assert pb(path, ["assign", "bob", "walls"]) == 0;
    assert pb(path, ["add-holiday", "2027-01-11"]) == 0;
    doc: dict[str, any] = json.loads(text_of(path));
    assert doc["project"] == "Shed" and doc["start"] == "2027-01-04";
    assert doc["holidays"] == ["2027-01-11"];
    assert doc["teams"] == [{"name": "crew", "members": ["ann"]}];
    walls = [i for i in doc["items"] if i["name"] == "walls"][0];
    assert walls["lead"] == "ann" and walls["helpers"] == ["bob"];
    assert walls["waits_for"] == [{"item": "slab", "gap": 2, "reason": "needs 2 days to cure"}];
    assert pb(path, ["check"]) == 0;
}

test "who does what is kept to the rules" {
    path = shed("roles.json");
    assert pb(path, ["assign", "ann", "walls", "--as", "lead"]) == 0;
    assert pb(path, ["assign", "bob", "walls", "--as", "lead"]) == 1;
    assert pb(path, ["assign", "bob", "permit"]) == 1;
    assert pb(path, ["assign", "bob", "finished"]) == 1;
    assert pb(path, ["done", "finished"]) == 1;
    assert pb(path, ["done", "survey"]) == 0;
    assert pb(path, ["done", "survey"]) == 1;
    assert pb(path, ["done", "permit"]) == 0;
}

test "a wait that would make a loop is refused and the plan is left as it was" {
    path = shed("loop.json");
    before = text_of(path);
    assert pb(path, ["wait", "survey", "finished"]) == 1;
    assert pb(path, ["wait", "slab", "slab"]) == 1;
    assert pb(path, ["wait", "permit", "walls"]) == 1;
    assert text_of(path) == before;
    assert pb(path, ["wait", "finished", "survey"]) == 0;
}

test "every command answers on a hand-edited plan with loops" {
    doc: dict[str, any] = {
        "project": "Loops",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]},
            {"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]},
            {"name": "m", "kind": "milestone", "waits_for": ["n", "a"]},
            {"name": "n", "kind": "milestone", "waits_for": ["m"]},
        ],
    };
    path = write_plan("loops.json", doc);
    assert pb(path, ["check"]) == 1;
    for words in [
        ["items"],
        ["ready"],
        ["show", "m"],
        ["blocked-by", "a"],
        ["impact", "a"],
        ["unowned", "m"],
        ["person", "ann"],
        ["blocked-by", "m"],
    ] {
        assert pb(path, words) == 0, f"{words} failed";
    }
    assert pb(path, ["schedule"]) == 1;
    assert pb(path, ["schedule", "--if", "a+1"]) == 1;
    assert pb(path, ["add-person", "bob"]) == 1;
}

test "check finds every kind of problem in a hand-edited plan" {
    doc: dict[str, any] = {
        "project": "Broken",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "teams": [{"name": "eng", "members": ["ann", "zed"]}],
        "items": [
            {"name": "ok", "kind": "approval", "estimate": 2},
            {"name": "m", "kind": "milestone", "lead": "ann", "waits_for": [{"item": "ghost"}]},
            {
                "name": "t",
                "kind": "task",
                "estimate": 2,
                "lead": "nobody",
                "helpers": ["ann", "who"],
            },
            {"name": "s", "kind": "task", "estimate": 1, "waits_for": ["s"]},
            {"name": "p", "kind": "approval", "approver": "ann", "waits_for": ["q"]},
            {"name": "q", "kind": "task", "estimate": 1, "waits_for": ["p"]},
        ],
    };
    path = write_plan("broken.json", doc);
    problems = load(path);
    loops = [loop_text(l) for l in find_loops(all_items())];
    assert "approval ok has an estimate: an approval always takes 1 working day" in problems;
    assert "approval ok has no approver" in problems;
    assert "milestone m has people on it: a milestone has nobody assigned" in problems;
    assert "item m waits for \"ghost\", which does not exist" in problems;
    assert "team eng: member \"zed\" does not exist" in problems;
    assert "task t: lead \"nobody\" does not exist" in problems;
    assert "task t: helper \"who\" does not exist" in problems;
    assert len(problems) == 7, f"{problems}";
    assert loops == ["s waits for s", "p waits for q waits for p"];
    assert pb(path, ["check"]) == 1;
}

test "a file that is no plan is refused, not crashed on" {
    path = fresh("junk.json");
    with open(path, "w") as f {
        f.write("{not json");
    }
    assert pb(path, ["items"]) == 1;
    assert pb(path, ["check"]) == 1;
    with open(path, "w") as f {
        f.write("[1, 2]");
    }
    assert pb(path, ["check"]) == 1;
}

test "schedule and a slip from the command line" {
    path = shed("sched.json");
    assert pb(path, ["schedule"]) == 0;
    assert pb(path, ["schedule", "--if", "slab+2"]) == 0;
    assert pb(path, ["done", "survey"]) == 0;
    assert pb(path, ["schedule", "--if", "survey+1"]) == 1;
}
