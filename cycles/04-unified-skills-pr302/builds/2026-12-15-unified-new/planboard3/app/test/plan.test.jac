def scratch(name: str) -> str {
    return os.path.join(os.environ.get("NEOJAC_TEST_DIR", "."), name);
}

def write_text(path: str, text: str) {
    with open(path, "w") as f {
        f.write(text);
    }
}

test "a plan survives being saved and loaded" {
    path = scratch("round.json");
    new_plan("trip", "2026-02-02");
    project().holidays = ["2026-02-16"];
    ann = root ++> Person(name="ann");
    bo = root ++> Person(name="bo");
    eng = root ++> Team(name="eng");
    eng +>:Member:+> ann;
    eng +>:Member:+> bo;
    t = root ++> Task(name="pack", estimate=2);
    a = root ++> Approval(name="ok");
    m = root ++> Milestone(name="go");
    add_role(ann, t, "lead");
    add_role(bo, t, "helper");
    add_role(bo, a, "approver");
    add_wait(a, t, 1, "sleep on it");
    add_wait(m, a, 0, "");
    t.done = True;
    save(path);
    proj = load(path);
    assert problems == [];
    assert proj.name == "trip" and proj.start == "2026-02-02" and proj.holidays == ["2026-02-16"];
    assert [it.name for it in items()] == ["pack", "ok", "go"];
    assert [kind_of(it) for it in items()] == ["task", "approval", "milestone"];
    pack = find_item("pack");
    assert pack.done and pack.estimate == 2;
    lead = lead_of(pack);
    assert lead is not None and lead.name == "ann";
    assert [p.name for p in people_in(pack, "helper")] == ["bo"];
    okay = find_item("ok");
    w = waits(okay)[0];
    assert edge_target(w).name == "pack" and w.gap == 1 and w.reason == "sleep on it";
    assert [p.name for p in members_of(find_team("eng"))] == ["ann", "bo"];
    assert [t.name for t in teams_of(find_person("bo"))] == ["eng"];
    assert not is_done(find_item("go"));
}

test "loading a hand-edited plan notes every name that does not exist" {
    path = scratch("names.json");
    write_text(
        path,
        '{"project": "p", "start": "2026-01-05", "people": ["ann"], "teams": [{"name": "t", "members": ["ann", "ghost"]}], "items": [{"name": "a", "kind": "task", "estimate": 1, "lead": "zed", "waits_for": [{"item": "nowhere"}]}, {"name": "b", "kind": "approval", "approver": "nobody"}]}'
    );
    load(path);
    assert "team 't' lists member 'ghost', who is not a person in the plan" in problems;
    assert "item 'a' has lead 'zed', who is not a person in the plan" in problems;
    assert "item 'a' waits for 'nowhere', which is not an item in the plan" in problems;
    assert "item 'b' has approver 'nobody', who is not a person in the plan" in problems;
    assert lossy;
    try {
        save(path);
        assert False, "a plan that would lose names was written";
    } except PlanError {}
}

test "structure problems name approvals and milestones that break the rules" {
    new_plan("p", "2026-01-05");
    ann = root ++> Person(name="ann");
    a1 = root ++> Approval(name="a1");
    a2 = root ++> Approval(name="a2", estimate=2);
    add_role(ann, a2, "approver");
    m = root ++> Milestone(name="m", done=True);
    add_role(ann, m, "lead");
    root ++> Task(name="t");
    found = structure_problems();
    assert "approval 'a1' has no approver" in found;
    assert "approval 'a2' has an estimate; an approval always takes 1 working day" in found;
    assert "milestone 'm' has people on it (ann); a milestone has nobody assigned" in found;
    assert "task 't' has no estimate" in found;
    assert len(found) == 5, f"got {found}";
}

test "a file that is not a plan is refused" {
    path = scratch("junk.json");
    write_text(path, "{not json");
    try {
        load(path);
        assert False, "junk was loaded";
    } except PlanError as e {
        assert "is not valid JSON" in str(e);
    }
    try {
        load(scratch("missing.json"));
        assert False, "a missing file was loaded";
    } except PlanError as e {
        assert "there is no plan" in str(e);
    }
}
