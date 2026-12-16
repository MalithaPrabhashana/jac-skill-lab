test "people, teams and membership" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_person("ann");
    plan.add_person("bob");
    plan.add_team("eng");
    plan.add_team("ops");
    plan.join("ann", "eng");
    plan.join("ann", "ops");
    plan.join("bob", "eng");
    assert [t.name for t in teams_of(plan.person("ann"))] == ["eng", "ops"];
    assert [p.name for p in members_of(plan.team("eng"))] == ["ann", "bob"];
    plan.leave("ann", "ops");
    assert [t.name for t in teams_of(plan.person("ann"))] == ["eng"];
    for bad in [
        lambda { plan.add_person("ann"); },
        lambda { plan.join("ann", "eng"); },
        lambda { plan.join("zed", "eng"); },
    ] {
        try {
            bad();
            assert False, "no error";
        } except PlanError {}
    }
}

test "the three kinds of item" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_person("cy");
    t = plan.add_task("build", 5);
    a = plan.add_approval("signoff", "cy");
    m = plan.add_milestone("launch");
    assert [it.kind() for it in plan.items()] == ["task", "approval", "milestone"];
    assert t.estimate == 5;
    ap = a.approver();
    assert ap is not None and ap.name == "cy";
    assert m.lead() is None and m.helpers() == [];
    try {
        plan.add_task("zero", 0);
        assert False, "a task of no days was allowed";
    } except PlanError {}
    try {
        plan.add_approval("x", "nobody");
        assert False, "an approval by nobody was allowed";
    } except PlanError {}
    assert plan.find_item("x") is None;
    try {
        plan.add_milestone("build");
        assert False, "a second item named build was allowed";
    } except PlanError {}
}

test "a milestone is never marked by hand, and is done when its waits are" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    plan.add_task("a", 1);
    plan.add_milestone("m");
    plan.add_milestone("n");
    link_wait(plan.item("m"), plan.item("a"), 0, "");
    link_wait(plan.item("n"), plan.item("m"), 0, "");
    try {
        plan.mark_done("m");
        assert False, "a milestone was marked";
    } except PlanError {}
    assert not is_done(plan.item("m")) and not is_done(plan.item("n"));
    assert plan.mark_done("a");
    assert not plan.mark_done("a");
    assert is_done(plan.item("m")) and is_done(plan.item("n"));
}

test "one lead at most, any number of helpers, nobody on a milestone" {
    plan = root ++> Plan(project="t", start="2027-01-04");
    for p in ["ann", "bob", "cy"] {
        plan.add_person(p);
    }
    plan.add_task("t", 2);
    plan.add_milestone("m");
    plan.add_approval("s", "ann");
    plan.assign("ann", "t", "lead");
    plan.assign("bob", "t", "helper");
    plan.assign("cy", "t", "helper");
    it = plan.item("t");
    lead = it.lead();
    assert lead is not None and lead.name == "ann";
    assert [h.name for h in it.helpers()] == ["bob", "cy"];
    try {
        plan.assign("bob", "t", "lead");
        assert False, "a second lead was allowed";
    } except PlanError {}
    try {
        plan.assign("ann", "m", "lead");
        assert False, "a milestone got a lead";
    } except PlanError {}
    try {
        plan.assign("ann", "s", "helper");
        assert False, "an approval got a helper";
    } except PlanError {}
    plan.assign("bob", "s", "approver");
    ap = plan.item("s").approver();
    assert ap is not None and ap.name == "bob";
    plan.unassign("ann", "t");
    assert plan.item("t").lead() is None;
    plan.assign("bob", "t", "lead");
    assert [h.name for h in plan.item("t").helpers()] == ["cy"];
}
