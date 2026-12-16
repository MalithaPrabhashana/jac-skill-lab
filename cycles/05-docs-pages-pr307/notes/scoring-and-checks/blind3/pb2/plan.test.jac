test "a plan written and read back is the same plan" {
    data: any = {
        "project": "Rocket",
        "start": "2027-01-04",
        "holidays": ["2027-01-06"],
        "people": ["ann", "bob"],
        "teams": [{"name": "eng", "members": ["ann", "bob"]}],
        "items": [
            {
                "name": "design",
                "kind": "task",
                "estimate": 3,
                "done": True,
                "lead": "ann",
                "helpers": ["bob"],
            },
            {"name": "ok", "kind": "approval", "done": False, "approver": "bob"},
            {"name": "launch", "kind": "milestone"},
        ],
        "waits": [
            {"item": "ok", "on": "design", "gap": 2, "reason": "cure"},
            {"item": "launch", "on": "ok"},
        ],
    };
    assert read_plan(data) == [];
    again = plan_data();
    assert again["project"] == "Rocket";
    assert again["items"][0]["lead"] == "ann";
    assert again["items"][0]["helpers"] == ["bob"];
    assert again["items"][1]["approver"] == "bob";
    assert again["waits"][0] == {"item": "ok", "on": "design", "gap": 2, "reason": "cure"};
    assert again["waits"][1] == {"item": "launch", "on": "ok"};
    assert again["holidays"] == ["2027-01-06"];
}

test "a milestone is done when everything it waits for is done" {
    new_plan("p", "2027-01-04");
    a = make_item("task", "a", 1);
    b = make_item("task", "b", 1);
    m = make_item("milestone", "m", None);
    top = make_item("milestone", "top", None);
    m +>:Waits:+> a;
    m +>:Waits:+> b;
    top +>:Waits:+> m;
    top +>:Waits:+> a;
    assert not is_done(m);
    a.done = True;
    assert not is_done(top);
    b.done = True;
    assert is_done(m) and is_done(top);
}

test "a milestone in a loop is never done and the question ends" {
    new_plan("p", "2027-01-04");
    m = make_item("milestone", "m", None);
    n = make_item("milestone", "n", None);
    m +>:Waits:+> n;
    n +>:Waits:+> m;
    assert not is_done(m);
}

test "reading a plan collects the names that do not exist" {
    data: any = {
        "project": "p",
        "start": "2027-01-04",
        "people": ["ann", "ann"],
        "teams": [{"name": "eng", "members": ["zed"]}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 1, "lead": "nobody"},
            {"name": "b", "kind": "chore"},
        ],
        "waits": [{"item": "a", "on": "ghost"}],
    };
    problems = read_plan(data);
    assert "person 'ann' is listed twice" in problems;
    assert "team 'eng': member 'zed' is not a person in the plan" in problems;
    assert "item 'a': lead 'nobody' is not a person in the plan" in problems;
    assert "item 'b' has no kind it can be: task, approval or milestone" in problems;
    assert "item 'a' waits on 'ghost', which is not in the plan" in problems;
}

test "a date that is no date is refused" {
    try {
        parse_day("2027-13-01");
        assert False, "no error";
    } except PlanError {}
}

test "a task has one lead at most and any number of helpers" {
    new_plan("p", "2027-01-04");
    t = make_item("task", "t", 2);
    ann = root ++> Person(name="ann");
    bob = root ++> Person(name="bob");
    cy = root ++> Person(name="cy");
    assign(t, ann, None);
    assign(t, bob, HELPER);
    assign(t, cy, HELPER);
    assert lead_of(t) is ann;
    assert assign(t, bob, LEAD) == "bob is lead on t, in place of ann";
    assert lead_of(t) is bob;
    assert [p.name for p in people_in(HELPER, t)] == ["cy"];
    assert [p.name for p in people_in(LEAD, t)] == ["bob"];
}

test "an approval has exactly one approver, and a milestone nobody" {
    new_plan("p", "2027-01-04");
    ok = make_item("approval", "ok", None);
    m = make_item("milestone", "m", None);
    ann = root ++> Person(name="ann");
    bob = root ++> Person(name="bob");
    assign(ok, ann, None);
    assign(ok, bob, None);
    assert [p.name for p in people_in(APPROVER, ok)] == ["bob"];
    for (it, role) in [(ok, HELPER), (m, LEAD)] {
        try {
            assign(it, ann, role);
            assert False, "no error";
        } except PlanError {}
    }
    try {
        unassign(ok, bob);
        assert False, "no error";
    } except PlanError {}
}

test "a wait keeps its gap and reason, and saying it again changes them" {
    new_plan("p", "2027-01-04");
    a = make_item("task", "a", 1);
    b = make_item("task", "b", 1);
    add_wait(b, a, 2, "cure");
    w = waits_on(b)[0];
    assert target_of(w) is a and source_of(w) is b;
    assert (w.gap, w.reason) == (2, "cure");
    add_wait(b, a, 0, "");
    assert len(waits_on(b)) == 1 and waits_on(b)[0].gap == 0;
    assert [source_of(x).name for x in waited_by(a)] == ["b"];
}

test "an item cannot wait for itself" {
    new_plan("p", "2027-01-04");
    a = make_item("task", "a", 1);
    try {
        add_wait(a, a, 0, "");
        assert False, "no error";
    } except PlanError as e {
        assert "a -> a" in str(e);
    }
}

test "reading a plan again replaces the one in the graph" {
    data: any = {
        "project": "p",
        "start": "2027-01-04",
        "people": ["ann"],
        "items": [{"name": "a", "kind": "task", "estimate": 1}],
    };
    read_plan(data);
    read_plan(data);
    assert len(all_items()) == 1 and len(all_people()) == 1;
    assert len([root --> [?:Project]]) == 1;
}
