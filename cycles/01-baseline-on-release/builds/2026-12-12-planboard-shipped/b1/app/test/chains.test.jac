import from datetime { date }

def build(tasks: str, waits: list[str], led: str = "") -> Plan {
    plan = Plan(project="p", start=date(2026, 1, 5));
    ann = plan.add_person("Ann");
    for name in tasks {
        plan.add_task(name, 1, ann if name in led else None);
    }
    for pair in waits {
        plan.item(pair[0]) +>:Waits:+> plan.item(pair[1]);
    }
    return plan;
}

def told(links: list[Link]) -> list[tuple[str, int]] {
    return [(link.item.name, link.steps) for link in links];
}

glob DIAMOND: list[str] = ["BA", "CA", "DB", "DC", "ED", "EA"];

test "blockers are nearest first, each once at its shortest distance" {
    plan = build("ABCDEF", DIAMOND);
    assert told(blockers(plan.item("E"))) == [("D", 1), ("A", 1), ("B", 2), ("C", 2)];
    assert blockers(plan.item("A")) == [];
}

test "impact goes forward, each item once" {
    plan = build("ABCDEF", DIAMOND);
    assert told(impact(plan.item("A"))) == [("B", 1), ("C", 1), ("E", 1), ("D", 2)];
    assert impact(plan.item("F")) == [];
}

test "what is done holds nothing up and does not move" {
    plan = build("ABC", ["BA", "CB"]);
    plan.item("B").mark_done();
    assert blockers(plan.item("C")) == [];
    assert impact(plan.item("A")) == [];
}

test "ready is what is open and waits only for what is done" {
    plan = build("ABCD", ["BA", "CB"]);
    assert [i.name for i in ready(plan)] == ["A", "D"];
    plan.item("A").mark_done();
    assert [i.name for i in ready(plan)] == ["B", "D"];
}

test "unowned stops at the nearest open task with no lead" {
    plan = build("ABCD", ["DC", "CB", "BA"], "C");
    found = unowned(plan.item("D"));
    assert found is not None and found.item.name == "B" and found.steps == 2;
    assert unowned(plan.item("A")) is None;
}

test "unowned passes over approvals and milestones" {
    plan = build("AB", []);
    plan.add_approval("ok", plan.add_person("Bob"));
    plan.add_milestone("m");
    for (a, b) in [("B", "m"), ("m", "ok"), ("ok", "A")] {
        plan.item(a) +>:Waits:+> plan.item(b);
    }
    found = unowned(plan.item("B"));
    assert found is not None and found.item.name == "A" and found.steps == 3;
}

test "chain questions end on a plan with a loop" {
    plan = build("ABCD", ["AB", "BC", "CA", "DC"], "ABC");
    assert told(blockers(plan.item("A"))) == [("B", 1), ("C", 2)];
    assert told(impact(plan.item("A"))) == [("C", 1), ("B", 2), ("D", 2)];
    assert unowned(plan.item("D")) is None;
    assert ready(plan) == [];
}
