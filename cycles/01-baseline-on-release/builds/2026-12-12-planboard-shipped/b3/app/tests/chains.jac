def steps(reached: list[Reached]) -> list[tuple[str, int]];

def blocked_by(item: Item) -> list[tuple[str, int]];

def impact(item: Item) -> list[tuple[str, int]];

def unowned(item: Item) -> str;

test "blocked-by is nearest first, each item once, at its shortest distance" {
    assert blocked_by(house().item("Move")) == [
        ("Shell", 1),
        ("Dig", 1),
        ("Frame", 2),
        ("Wire", 2),
        ("Pour", 3),
    ];
}

test "blocked-by leaves out what is done" {
    plan = house();
    finish(plan.item("Dig"));
    assert blocked_by(plan.item("Pour")) == [];
    assert ("Dig", 1) not in blocked_by(plan.item("Move"));
}

test "impact goes forward, each item once" {
    plan = house();
    assert impact(plan.item("Dig")) == [
        ("Pour", 1),
        ("Wire", 1),
        ("Move", 1),
        ("Frame", 2),
        ("Shell", 2),
    ];
    assert impact(plan.item("Move")) == [];
}

test "many paths between two items list each item once" {
    plan = house();
    previous = plan.item("Move");
    for layer_at in range(40) {
        left = add_task(plan, f"left {layer_at}", 1);
        right = add_task(plan, f"right {layer_at}", 1);
        joined = add_task(plan, f"joined {layer_at}", 1);
        for side in [left, right] {
            wait_for(side, previous, 0, "");
            wait_for(joined, side, 0, "");
        }
        previous = joined;
    }
    found = blocked_by(previous);
    assert len(found) == 125 and len(set([name for (name, _) in found])) == 125;
}

test "ready is what waits for nothing open" {
    plan = house();
    assert [i.name for i in ready(plan)] == ["Dig"];
    finish(plan.item("Dig"));
    assert [i.name for i in ready(plan)] == ["Pour", "Wire"];
}

test "ready looks through a milestone that is done" {
    plan = house();
    for name in ["Dig", "Pour", "Wire", "Frame"] {
        finish(plan.item(name));
    }
    plan spawn Settle();
    assert [i.name for i in ready(plan)] == ["Move"];
}

test "unowned stops at the nearest item with no lead" {
    plan = house();
    ann = add_person(plan, "Ann");
    move = plan.item("Move");
    assert unowned(move) == "Dig";
    assign(ann, plan.item("Dig"), True);
    assert unowned(move) == "Frame";
    assign(ann, plan.item("Frame"), True);
    assign(ann, plan.item("Wire"), False);
    assert unowned(move) == "Wire";
    assign(ann, plan.item("Wire"), True);
    assert unowned(move) == "Pour";
    finish(plan.item("Pour"));
    assert unowned(move) == "";
}

test "unowned goes no further than the answer" {
    plan = house();
    w = plan.item("Move") spawn Unowned();
    assert steps(w.reports) == [("Shell", 1), ("Dig", 1)];
}

test "unowned passes through milestones and approvals" {
    plan = house();
    permit = add_approval(plan, "Permit", add_person(plan, "Bo"));
    gate = add_milestone(plan, "Gate");
    wait_for(permit, plan.item("Wire"), 0, "");
    wait_for(gate, permit, 0, "");
    assert unowned(gate) == "Wire";
}
