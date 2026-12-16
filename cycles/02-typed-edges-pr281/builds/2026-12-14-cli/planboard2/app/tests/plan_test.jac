"""Tests of the plan: items, people and teams, their rules, and reading and writing the plan file."""

import json;
import os;

with entry {
    start_plan("Apollo", "2027-01-04");
    for who in ["ann", "bo", "cy"] {
        add_person(who);
    }
    add_team("eng");
}

test "items of each kind are added, and names are unique" {
    add_task("spec", 3, "Write the spec");
    add_approval("signoff", "cy");
    add_milestone("launch");
    assert [kind_of(it) for it in all_items()] == ["task", "approval", "milestone"];
    assert item_named("spec").title == "Write the spec";
    for attempt in [
        lambda { add_task("spec", 2); },
        lambda { add_milestone("signoff"); },
        lambda { add_person("ann"); },
        lambda { add_team("eng"); },
        lambda { add_task("zero", 0); },
        lambda { add_task("", 1); },
        lambda { add_approval("nobody", "zed"); },
    ] {
        try {
            attempt();
            assert False, "a bad addition was accepted";
        } except PlanError {}
    }
}

test "a person can be in several teams" {
    add_team("ops");
    assert join_team("ann", "eng");
    assert join_team("ann", "ops");
    assert not join_team("ann", "eng");
    assert [t.name for t in teams_of(person_named("ann"))] == ["eng", "ops"];
    assert [p.name for p in members_of(team_named("eng"))] == ["ann"];
}

test "a task has one lead at most and any number of helpers" {
    add_task("spec", 3);
    assign("spec", "ann", "lead");
    assign("spec", "bo", "helper");
    assign("spec", "cy", "helper");
    try {
        assign("spec", "bo", "lead");
        assert False, "a second lead was accepted";
    } except PlanError {}
    try {
        assign("spec", "ann", "helper");
        assert False, "the lead was made a helper too";
    } except PlanError {}
    it = item_named("spec");
    assert lead_of(it) is not None and lead_of(it).name == "ann";
    assert [p.name for p in people_on(it, "helper")] == ["bo", "cy"];
    unassign("spec", "ann");
    assign("spec", "bo", "lead");
    assert lead_of(it).name == "bo" and [p.name for p in people_on(it, "helper")] == ["cy"];
}

test "an approval has exactly one approver, and a milestone nobody" {
    add_approval("signoff", "cy");
    add_milestone("launch");
    assign("signoff", "bo", "approver");
    assert [p.name for p in people_on(item_named("signoff"), "approver")] == ["bo"];
    for (called, role) in [("signoff", "lead"), ("signoff", "helper"), ("launch", "lead")] {
        try {
            assign(called, "ann", role);
            assert False, f"{role} on {called} was accepted";
        } except PlanError {}
    }
}

test "tasks and approvals are marked done, milestones never by hand" {
    add_task("spec", 3);
    add_approval("signoff", "cy");
    add_milestone("launch");
    assert mark_done("spec");
    assert not mark_done("spec");
    assert mark_done("signoff");
    try {
        mark_done("launch");
        assert False, "a milestone was marked done";
    } except PlanError {}
}

test "a milestone is done when everything it waits for is, through other milestones" {
    add_task("a", 1);
    add_task("b", 1);
    add_milestone("m1");
    add_milestone("m2");
    add_milestone("top");
    add_wait("m1", "a");
    add_wait("m2", "a");
    add_wait("m2", "b");
    add_wait("top", "m1");
    add_wait("top", "m2");
    assert not is_done(item_named("top"));
    mark_done("a");
    assert is_done(item_named("m1")) and not is_done(item_named("top"));
    mark_done("b");
    assert is_done(item_named("top"));
}

test "a wait keeps its gap and reason, and saying it again changes them" {
    add_task("pour", 1);
    add_task("build", 2);
    assert add_wait("build", "pour", 2, "needs 2 days to cure");
    w = waits_on(item_named("build"))[0];
    assert (w.gap, w.reason) == (2, "needs 2 days to cure");
    assert not add_wait("build", "pour", 3, "longer");
    assert len(waits_on(item_named("build"))) == 1 and waits_on(item_named("build"))[0].gap == 3;
    assert [w.reason for w in waited_by(item_named("pour"))] == ["longer"];
    try {
        add_wait("pour", "pour");
        assert False, "an item waited for itself";
    } except PlanError as e {
        assert "loop" in str(e);
    }
}

test "the plan file is written and read back the same" {
    add_task("spec", 3, "Write it");
    add_approval("signoff", "cy");
    add_milestone("launch");
    add_wait("signoff", "spec", 1, "a day to read");
    add_wait("launch", "signoff");
    assign("spec", "ann", "lead");
    assign("spec", "bo", "helper");
    join_team("ann", "eng");
    add_holiday("2027-01-18");
    mark_done("spec");
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    save_plan(path);
    data: dict[str, any] = json.loads(open(path).read());
    assert data == plan_to_data();
    assert data["holidays"] == ["2027-01-18"];
    first: dict[str, any] = data["items"][0];
    assert first["lead"] == "ann" and first["helpers"] == ["bo"] and first["done"] == True;
    second: dict[str, any] = data["items"][1];
    assert second["approver"] == "cy";
    assert second["waits_for"] == [{"item": "spec", "gap": 1, "reason": "a day to read"}];
}

test "a hand-edited file is read with every problem named" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "edited.json");
    text = json.dumps({
        "project": "Edited",
        "start": "2027-01-04",
        "people": [{"name": "ann"}],
        "teams": [{"name": "eng", "members": ["ann", "zed"]}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 2, "lead": "ghost"},
            {"name": "b", "kind": "approval", "estimate": 3, "waits_for": ["a"]},
            {"name": "m", "kind": "milestone", "lead": "ann", "waits_for": [{"item": "nope"}]},
        ],
    });
    with open(path, "w") as fh {
        fh.write(text);
    }
    loaded = load_plan(path);
    broken = "\n".join(loaded.broken);
    rules = "\n".join(loaded.rules);
    assert "\"zed\", who is not a person" in broken, broken;
    assert "lead \"ghost\", who is not a person" in broken, broken;
    assert "waits for \"nope\", which is not an item" in broken, broken;
    assert "approval \"b\" has an estimate" in rules, rules;
    assert "approval \"b\" has no approver" in rules, rules;
    assert "milestone \"m\" has people on it" in rules, rules;
}

test "a file that is no plan is refused" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "junk.json");
    with open(path, "w") as fh {
        fh.write("{not json");
    }
    try {
        load_plan(path);
        assert False, "junk was read";
    } except PlanError as e {
        assert "not valid JSON" in str(e);
    }
}
