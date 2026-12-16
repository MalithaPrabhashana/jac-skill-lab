def names(found: list[Step]) -> list[tuple[str, int]] {
    return [(s.item.name, s.away) for s in found];
}

def house -> Plan {
    plan = Plan(project="house", start="2027-01-04");
    ann = plan.add_person("ann");
    survey = plan.add_task("survey", 2);
    design = plan.add_task("design", 3);
    permit = plan.add_approval("permit");
    frame = plan.add_task("frame", 5);
    wire = plan.add_task("wire", 2);
    plumb = plan.add_task("plumb", 3);
    shell = plan.add_milestone("shell");
    drywall = plan.add_task("drywall", 4);
    handover = plan.add_milestone("handover");
    design.wait_for(survey);
    permit.wait_for(design);
    frame.wait_for(permit);
    wire.wait_for(frame);
    plumb.wait_for(frame);
    shell.wait_for(wire);
    shell.wait_for(plumb);
    drywall.wait_for(shell, 1, "let it settle");
    handover.wait_for(drywall);
    handover.wait_for(wire);
    survey.set_lead(ann);
    frame.set_lead(ann);
    permit.set_approver(ann);
    return plan;
}

test "blocked-by goes all the way back, nearest first, each item once" {
    plan = house();
    assert names(blockers(plan.item("handover"))) == [
        ("drywall", 1),
        ("wire", 1),
        ("frame", 2),
        ("shell", 2),
        ("permit", 3),
        ("plumb", 3),
        ("design", 4),
        ("survey", 5),
    ];
    assert names(blockers(plan.item("survey"))) == [];
}

test "blocked-by takes the shortest number of steps when paths differ" {
    plan = house();
    found = blockers(plan.item("handover"));
    assert len(found) == len(set([s.item.name for s in found]));
    assert ("frame", 2) in names(found);
}

test "impact goes all the way forward, each item once" {
    plan = house();
    assert names(dependents(plan.item("frame"))) == [
        ("plumb", 1),
        ("wire", 1),
        ("handover", 2),
        ("shell", 2),
        ("drywall", 3),
    ];
    assert names(dependents(plan.item("handover"))) == [];
}

test "many items waiting on one are each listed once" {
    plan = Plan(project="fan", start="2027-01-04");
    root_task = plan.add_task("base", 1);
    end = plan.add_milestone("end");
    for i in range(20) {
        middle = plan.add_task(f"t{i:02d}", 1);
        middle.wait_for(root_task);
        end.wait_for(middle);
    }
    after = dependents(root_task);
    assert len(after) == 21;
    assert after[-1].item.name == "end" and after[-1].away == 2;
    before = blockers(end);
    assert len(before) == 21;
    assert before[-1].item.name == "base" and before[-1].away == 2;
}

test "ready lists open items whose waits are all done" {
    plan = house();
    assert [i.name for i in ready_items(plan)] == ["survey"];
    plan.item("survey").done = True;
    assert [i.name for i in ready_items(plan)] == ["design"];
    plan.item("design").done = True;
    plan.item("permit").done = True;
    plan.item("frame").done = True;
    assert [i.name for i in ready_items(plan)] == ["wire", "plumb"];
}

test "a milestone is done when everything it waits for is done" {
    plan = house();
    shell = plan.item("shell");
    assert not shell.finished();
    for called in ["survey", "design", "permit", "frame", "wire", "plumb"] {
        plan.item(called).done = True;
    }
    assert shell.finished();
    assert [i.name for i in ready_items(plan)] == ["drywall"];
}

test "unowned finds the nearest open item with no lead, and stops there" {
    plan = house();
    found = nearest_unowned(plan.item("handover"));
    assert found is not None;
    assert found.item.name == "drywall" and found.away == 1;
    plan.item("drywall").done = True;
    plan.item("wire").done = True;
    found = nearest_unowned(plan.item("handover"));
    assert found is not None;
    assert found.item.name == "plumb", "milestones and done items are passed over";
}

test "unowned passes items that have a lead and says when there is none" {
    plan = house();
    found = nearest_unowned(plan.item("frame"));
    assert found is not None and found.item.name == "design" and found.away == 2;
    plan.item("design").done = True;
    assert nearest_unowned(plan.item("frame")) is None;
    assert nearest_unowned(plan.item("survey")) is None;
}

test "an approval with no approver counts as unowned" {
    plan = Plan(project="p", start="2027-01-04");
    sign = plan.add_approval("sign");
    ship = plan.add_task("ship", 1);
    ship.wait_for(sign);
    found = nearest_unowned(ship);
    assert found is not None and found.item.name == "sign";
}

test "chains finish on a plan with a loop" {
    plan = Plan(project="loop", start="2027-01-04");
    a = plan.add_task("a", 1);
    b = plan.add_task("b", 1);
    c = plan.add_milestone("c");
    a.wait_for(b);
    b.wait_for(c);
    c.wait_for(a);
    assert names(blockers(a)) == [("b", 1), ("c", 2)];
    assert names(dependents(a)) == [("c", 1), ("b", 2)];
    assert not c.finished();
    assert [i.name for i in ready_items(plan)] == [];
    found = nearest_unowned(a);
    assert found is not None and found.item.name == "b";
}

def ring -> Plan {
    plan = Plan(project="ring", start="2027-01-04");
    a = plan.add_task("a", 1);
    b = plan.add_task("b", 1);
    c = plan.add_task("c", 1);
    d = plan.add_task("d", 1);
    b.wait_for(a);
    c.wait_for(b);
    d.wait_for(c);
    return plan;
}

test "a wait that closes a loop is found and named" {
    plan = ring();
    a = plan.item("a");
    d = plan.item("d");
    cycle = loop_through(a, d);
    assert [i.name for i in cycle] == ["a", "d", "c", "b", "a"];
    assert loop_text(cycle)
        == "a waits for d, which waits for c, which waits for b, which waits for a";
    assert loop_through(d, a) == [], "d already waits for a, so waiting again is no loop";
    assert loop_text(loop_through(a, a)) == "a waits for itself";
}

test "loops finds each loop once, by its shortest way round" {
    plan = ring();
    assert loops(plan) == [];
    plan.item("a").wait_for(plan.item("d"));
    plan.item("b").wait_for(plan.item("d"));
    other = plan.add_task("x", 1);
    other.wait_for(other);
    found = loops(plan);
    assert len(found) == 2;
    assert [i.name for i in found[0]] == ["a", "d", "c", "b", "a"];
    assert loop_text(found[1]) == "x waits for itself";
}

test "two loops that share an item are one tangle, named once" {
    plan = Plan(project="p", start="2027-01-04");
    a = plan.add_task("a", 1);
    b = plan.add_task("b", 1);
    c = plan.add_task("c", 1);
    a.wait_for(b);
    b.wait_for(a);
    b.wait_for(c);
    c.wait_for(b);
    assert len(loops(plan)) == 1;
}
