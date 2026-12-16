glob folder: str = os.environ.get("NEOJAC_TEST_DIR", ".");

test "a plan survives a save and a load" {
    path = os.path.join(folder, "plan.json");
    plan = new_plan(path, "Apollo", date(2027, 1, 4));
    plan.add_person("ann");
    plan.add_person("bob");
    plan.add_team("eng");
    plan.join("ann", "eng");
    plan.join("bob", "eng");
    plan.add_task("pour", 2);
    plan.add_approval("sign", "bob");
    plan.add_milestone("open");
    plan.assign("pour", "ann", "lead");
    plan.assign("pour", "bob", "helper");
    plan.add_wait("sign", "pour", 2, "needs 2 days to cure");
    plan.add_wait("open", "sign", 0, "");
    plan.add_holiday(date(2027, 1, 6));
    plan.mark_done("pour", True);
    save_plan(plan);
    back = load_plan(path);
    assert back.problems == [], str(back.problems);
    assert back.project == "Apollo" and back.start == date(2027, 1, 4);
    assert back.holidays == [date(2027, 1, 6)];
    assert [m.name for m in back.members_of(back.team("eng"))] == ["ann", "bob"];
    pour = back.item("pour");
    assert isinstance(pour, Task) and pour.estimate == 2 and pour.done;
    lead = back.lead_of(pour);
    assert lead is not None and lead.name == "ann";
    assert [h.name for h in back.helpers_of(pour)] == ["bob"];
    sign = back.item("sign");
    approver = back.approver_of(sign);
    assert isinstance(sign, Approval) and approver is not None and approver.name == "bob";
    link = back.wait_edge(sign, pour);
    assert link is not None and link.gap == 2 and link.reason == "needs 2 days to cure";
    assert isinstance(back.item("open"), Milestone);
    assert back.to_data() == plan.to_data();
}

test "names are used once, whatever they name" {
    plan = new_plan("x.json", "X", date(2027, 1, 4));
    plan.add_person("ann");
    for attempt in ["team", "task", "person"] {
        try {
            if attempt == "team" {
                plan.add_team("ann");
            } elif attempt == "task" {
                plan.add_task("ann", 1);
            } else {
                plan.add_person("ann");
            }
            assert False, f"a {attempt} took a used name";
        } except PlanError {}
    }
}

test "the kinds keep their rules" {
    plan = new_plan("x.json", "X", date(2027, 1, 4));
    plan.add_person("ann");
    plan.add_person("bob");
    plan.add_task("t", 3);
    plan.add_approval("a", "ann");
    plan.add_milestone("m");
    assert plan.item("a").days() == 1 and plan.item("m").days() == 0;
    plan.assign("t", "ann", "lead");
    for (item_name, who, role) in [
        ("t", "bob", "lead"),
        ("m", "ann", "lead"),
        ("m", "ann", "helper"),
        ("a", "bob", "lead"),
        ("t", "bob", "approver"),
    ] {
        try {
            plan.assign(item_name, who, role);
            assert False, f"{who} became {role} of {item_name}";
        } except PlanError {}
    }
    plan.assign("a", "bob", "approver");
    approver = plan.approver_of(plan.item("a"));
    assert approver is not None and approver.name == "bob";
    try {
        plan.mark_done("m", True);
        assert False, "a milestone was marked by hand";
    } except PlanError {}
    try {
        plan.unassign("a", "bob");
        assert False, "an approval lost its only approver";
    } except PlanError {}
}

test "a hand-edited plan reports every problem it can see" {
    path = os.path.join(folder, "bad.json");
    with open(path, "w") as out {
        out.write(
            json.dumps({
                "project": "Bad",
                "start": "2027-13-01",
                "people": ["ann"],
                "teams": [{"name": "eng", "members": ["zed"]}],
                "items": [
                    {"name": "t", "kind": "task", "lead": "nobody"},
                    {"name": "a", "kind": "approval", "estimate": 2},
                    {"name": "m", "kind": "milestone", "lead": "ann", "done": True},
                    {"name": "x", "kind": "epic"},
                    {"name": "t", "kind": "task", "estimate": 1},
                ],
                "waits": [{"item": "t", "for": "ghost"}, {"item": "a", "for": "t", "gap": "2"}],
            }),
        );
    }
    plan = load_plan(path);
    text = "\n".join(plan.problems + plan.shape_problems());
    for expected in [
        "start '2027-13-01' is not a date",
        "team eng: no person named 'zed'",
        "item t: no person named 'nobody'",
        "kind should be task, approval or milestone",
        "the name 't' is used twice",
        "wait t -> ghost: no item named 'ghost'",
        "'gap' should be a whole number",
        "task t has no estimate",
        "approval a has no approver",
        "approval a has an estimate",
        "milestone m has people (lead ann)",
        "milestone m is marked done by hand",
    ] {
        assert expected in text, f"missing: {expected}\n{text}";
    }
}

test "a file that is not a plan is refused with a reason" {
    path = os.path.join(folder, "junk.json");
    with open(path, "w") as out {
        out.write("{not json");
    }
    for (name, expected) in [
        ("junk.json", "not valid JSON"),
        ("missing.json", "there is no plan"),
    ] {
        try {
            load_plan(os.path.join(folder, name));
            assert False, f"{name} loaded";
        } except PlanError as refused {
            assert expected in str(refused), str(refused);
        }
    }
}
