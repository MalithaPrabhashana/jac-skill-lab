glob GOOD: str = """
{"project": {"name": "Good", "start": "2027-01-04", "holidays": ["2027-01-06"]},
 "people": ["ann", "bob"],
 "teams": [{"name": "eng", "members": ["ann", "bob"]}, {"name": "qa", "members": ["ann"]}],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2, "done": true, "lead": "ann", "helpers": ["bob"], "waits_for": []},
  {"name": "e", "kind": "approval", "done": false, "approver": "bob", "waits_for": [{"item": "a", "gap": 2, "reason": "needs 2 days to cure"}]},
  {"name": "m", "kind": "milestone", "waits_for": [{"item": "e", "gap": 0, "reason": ""}]}
 ]}
""";

glob BAD: str = """
{"project": {"name": "Bad", "start": "2027-01-04"},
 "people": ["ann"],
 "teams": [{"name": "eng", "members": ["zed"]}],
 "items": [
  {"name": "t", "kind": "task", "estimate": 1, "lead": "ghost", "waits_for": [{"item": "nowhere"}]},
  {"name": "ap1", "kind": "approval"},
  {"name": "ap2", "kind": "approval", "approver": "ann", "estimate": 2},
  {"name": "ms", "kind": "milestone", "lead": "ann", "done": true},
  {"name": "x", "kind": "epic"}
 ]}
""";

test "a plan loads into the graph and saves back the same" {
    assert load_text(GOOD) == [];
    assert [p.name for p in people()] == ["ann", "bob"];
    assert [t.name for t in teams_of(find_person("ann"))] == ["eng", "qa"];
    a = find_item("a");
    assert isinstance(a, Task) and a.done and a.duration() == 2;
    assert approver_of(find_item("e")) == find_person("bob");
    link = wait_link(find_item("e"), a);
    assert link is not None and link.gap == 2 and link.reason == "needs 2 days to cure";
    doc = plan_document();
    assert doc == parse_document(GOOD, "GOOD"), f"got {doc}";
}

test "each kind takes its own time" {
    load_text(GOOD);
    assert find_item("e").duration() == 1;
    assert find_item("m").duration() == 0;
}

test "loading again replaces the plan, not adds to it" {
    load_text(GOOD);
    load_text(GOOD);
    assert len(items()) == 3 and len(people()) == 2;
}

test "every problem of a hand-edited plan is found" {
    problems = load_text(BAD);
    text = "\n".join(problems);
    for expected in [
        "team 'eng': no person named 'zed'",
        "lead 'ghost' is no person",
        "no item named 'nowhere'",
        "approval 'ap1' has no approver",
        "approval 'ap2' has an estimate",
        "milestone 'ms' has people",
        "milestone 'ms' is marked done by hand",
        "kind \"epic\" is not task, approval or milestone",
    ] {
        assert expected in text, f"missing: {expected}\n{text}";
    }
    assert len(problems) == 8, text;
}

test "names that are taken or empty are refused" {
    load_text(GOOD);
    for bad in ["ann", "", " pad"] {
        try {
            add_person(bad);
            assert False, f"added '{bad}'";
        } except PlanError {}
    }
}
