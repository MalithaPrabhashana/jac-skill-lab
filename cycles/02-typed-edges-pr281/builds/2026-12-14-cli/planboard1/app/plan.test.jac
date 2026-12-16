def scratch(called: str) -> str {
    return os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), called);
}

def from_text(text: str) -> Plan {
    return read_plan(json.loads(text), "hand.json");
}

test "a saved plan loads back the same" {
    p = new_plan("Apollo", date(2027, 1, 4), scratch("plan.json"));
    ann = p.add_person("ann");
    bob = p.add_person("bob");
    eng = p.add_team("eng");
    p.join(ann, eng);
    p.join(bob, eng);
    a = p.add_task("a", 3);
    b = p.add_task("b", 2);
    ok = p.add_approval("ok", bob);
    m = p.add_milestone("m");
    p.assign(a, ann, "lead");
    p.assign(a, bob, "helper");
    p.add_wait(b, a, 2, "needs 2 days to cure");
    p.add_wait(ok, b, 0, "");
    p.add_wait(m, ok, 0, "");
    p.add_holiday(date(2027, 1, 6));
    p.mark_done(a);
    save_plan(p);
    q = load_plan(scratch("plan.json"));
    assert q.problems == [], str(q.problems);
    assert q.to_json() == p.to_json();
    e = wait_edge(q.item("b"), q.item("a"));
    assert e is not None and e.gap == 2 and e.reason == "needs 2 days to cure";
    assert [t.name for t in teams_of(q.person("ann"))] == ["eng"];
    assert role_on(q.person("bob"), q.item("a")) == "helper";
    assert role_on(q.person("bob"), q.item("ok")) == "approver";
    assert is_done(q.item("a")) and not is_done(q.item("m"));
}

test "a task has one lead at most and any number of helpers" {
    p = new_plan("t", date(2027, 1, 4), "unused.json");
    a = p.add_task("a", 1);
    ann = p.add_person("ann");
    bob = p.add_person("bob");
    cy = p.add_person("cy");
    p.assign(a, ann, "lead");
    p.assign(a, bob, "helper");
    p.assign(a, cy, "helper");
    try {
        p.assign(a, bob, "lead");
        assert False, "a second lead was taken";
    } except PlanError {}
    assert [h.name for h in helpers_of(a)] == ["bob", "cy"];
}

test "approvals and milestones refuse what they cannot have" {
    p = new_plan("t", date(2027, 1, 4), "unused.json");
    ann = p.add_person("ann");
    ok = p.add_approval("ok", ann);
    m = p.add_milestone("m");
    for (it, role) in [(ok, "lead"), (ok, "helper"), (m, "lead"), (m, "approver")] {
        try {
            p.assign(it, ann, role);
            assert False, f"{it.name} took a {role}";
        } except PlanError {}
    }
    try {
        p.mark_done(m);
        assert False, "a milestone was marked by hand";
    } except PlanError {}
    assert ok.duration() == 1 and m.duration() == 0;
}

test "a milestone is done once everything it waits for is done" {
    p = new_plan("t", date(2027, 1, 4), "unused.json");
    a = p.add_task("a", 1);
    b = p.add_task("b", 1);
    m = p.add_milestone("m");
    n = p.add_milestone("n");
    p.add_wait(m, a, 0, "");
    p.add_wait(m, b, 0, "");
    p.add_wait(n, m, 0, "");
    p.mark_done(a);
    assert not is_done(m) and not is_done(n);
    p.mark_done(b);
    assert is_done(m) and is_done(n);
}

test "a hand-edited plan's problems are all found" {
    p = from_text("""{"project": "x", "start": "2027-01-04", "people": ["ann", "ann"],
        "teams": [{"name": "eng", "members": ["zed"]}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 2, "lead": "ghost"},
            {"name": "ok", "kind": "approval", "approver": "ann", "estimate": 3},
            {"name": "nobody", "kind": "approval"},
            {"name": "m", "kind": "milestone", "lead": "ann", "done": true},
            {"name": "e", "kind": "epic"},
            {"name": "d", "kind": "task"}
        ],
        "waits": [{"item": "a", "waits_for": "q"}, {"item": "a", "waits_for": "a"}]}""");
    expected = [
        "person 'ann' is listed twice",
        "team 'eng': member \"zed\" is no person in the plan",
        "task 'a': lead \"ghost\" is no person in the plan",
        "approval 'ok' has an estimate; an approval always takes 1 working day",
        "approval 'nobody' has no approver",
        "milestone 'm' has a lead; a milestone has nobody assigned",
        "milestone 'm' is marked done; a milestone is done when everything it waits for is done",
        "item 'e': kind \"epic\" should be task, approval or milestone",
        "task 'd' has no estimate",
        "wait {\"item\": \"a\", \"waits_for\": \"q\"}: waits_for \"q\" is no item in the plan",
        "loop: 'a' waits for itself",
    ];
    assert p.problems == expected, "\n".join(p.problems);
}

test "a clean hand-written plan has no problems" {
    p = from_text("""{"project": "x", "start": "2027-01-04", "people": ["ann"],
        "items": [{"name": "a", "kind": "task", "estimate": 2, "lead": "ann"},
                  {"name": "m", "kind": "milestone"}],
        "waits": [{"item": "m", "waits_for": "a", "gap": 1}]}""");
    assert p.problems == [];
    assert [i.name for i in waits_for(p.item("m"))] == ["a"];
}

test "a file that is not a plan is refused" {
    for text in ["[1, 2]", "3", "\"plan\""] {
        try {
            from_text(text);
            assert False, f"{text} was read as a plan";
        } except PlanError {}
    }
    bad = scratch("bad.json");
    with open(bad, "w") as f {
        f.write("{not json");
    }
    try {
        load_plan(bad);
        assert False, "bad JSON was read";
    } except PlanError as e {
        assert "not valid JSON" in str(e);
    }
    try {
        load_plan(scratch("missing.json"));
        assert False, "a missing file was read";
    } except PlanError {}
}

test "dates are read only in the form YYYY-MM-DD" {
    assert parse_date("2027-01-04") == date(2027, 1, 4);
    assert parse_date("2027-02-30") is None;
    assert parse_date("20270104") is None;
    assert parse_date("4/1/2027") is None;
}
