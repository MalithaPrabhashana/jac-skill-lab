import os;

def refused(change: Callable[[], None]) -> str;

def reread(plan: Plan) -> Plan;

test "a plan comes back from its file as it was" {
    plan = house();
    ann = add_person(plan, "Ann");
    join(ann, add_team(plan, "Core"));
    assign(ann, plan.item("Dig"), True);
    assign(add_person(plan, "Bo"), plan.item("Dig"), False);
    add_approval(plan, "Permit", ann);
    wait_for(plan.item("Frame"), plan.item("Pour"), 2, "needs 2 days to cure");
    finish(plan.item("Dig"));
    first = reread(plan);
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    with open(path) as f {
        before = f.read();
    }
    reread(first);
    with open(path) as f {
        assert f.read() == before;
    }
    assert "needs 2 days to cure" in before;
    assert first.item("Dig").done and not first.item("Pour").done;
}

test "a milestone is done when everything it waits for is done" {
    plan = house();
    for name in ["Dig", "Pour", "Wire"] {
        finish(plan.item(name));
    }
    assert not reread(plan).item("Shell").done;
    finish(plan.item("Frame"));
    assert reread(plan).item("Shell").done;
}

test "a milestone is never marked by hand" {
    plan = house();
    assert "never marked by hand" in refused(lambda { finish(plan.item("Shell")); });
}

test "milestones behind milestones settle in turn" {
    plan = house();
    last = add_milestone(plan, "Last");
    wait_for(last, plan.item("Shell"), 0, "");
    for name in ["Dig", "Pour", "Wire", "Frame"] {
        finish(plan.item(name));
    }
    assert reread(plan).item("Last").done;
}

test "a task has one lead, and any number of helpers" {
    plan = house();
    dig = plan.item("Dig");
    (ann, bo, cy) = (add_person(plan, "Ann"), add_person(plan, "Bo"), add_person(plan, "Cy"));
    assign(ann, dig, True);
    assert "led by 'Ann'" in refused(lambda { assign(bo, dig, True); });
    assign(bo, dig, False);
    assign(cy, dig, False);
    assign(ann, dig, False);
    assign(bo, dig, True);
    assert dig.unowned() == False;
}

test "only a task has a lead" {
    plan = house();
    ann = add_person(plan, "Ann");
    permit = add_approval(plan, "Permit", ann);
    assert "only a task" in refused(lambda { assign(ann, permit, True); });
    assert "only a task" in refused(lambda { assign(ann, plan.item("Shell"), False); });
}

test "a name is used once, and is one line" {
    plan = house();
    assert "already" in refused(lambda { add_task(plan, "Dig", 1); });
    assert "already" in refused(lambda { add_milestone(plan, "Dig"); });
    assert "is not a name" in refused(lambda { add_person(plan, "a\nb"); });
    assert "no item named" in refused(lambda { plan.item("Roof"); });
}
