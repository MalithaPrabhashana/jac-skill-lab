test "a plan that keeps the rules has no problems" {
    new_plan("p", "2027-01-04");
    ann = root ++> Person(name="ann");
    a = make_item("task", "a", 2);
    ok = make_item("approval", "ok", None);
    m = make_item("milestone", "m", None);
    assign(a, ann, LEAD);
    assign(ok, ann, None);
    add_wait(ok, a, 0, "");
    add_wait(m, ok, 0, "");
    assert rule_problems() == [];
}

test "check finds approvals with no approver or with an estimate, and milestones with people" {
    new_plan("p", "2027-01-04");
    ann = root ++> Person(name="ann");
    ok = make_item("approval", "ok", 3);
    m = make_item("milestone", "m", None);
    t = make_item("task", "t", None);
    ann +>:Works(role=LEAD):+> m;
    problems = rule_problems();
    assert "approval 'ok' has no approver" in problems;
    assert "approval 'ok' has an estimate; an approval always takes 1 working day" in problems;
    assert "milestone 'm' has people on it: ann (lead); a milestone has nobody" in problems;
    assert "task 't' has no estimate" in problems;
    assert len(problems) == 4, f"{problems}";
}

test "check names every loop, however long" {
    new_plan("p", "2027-01-04");
    made: dict[str, Item] = {};
    for name in ["a", "b", "c", "d", "e"] {
        made[name] = make_item("task", name, 1);
    }
    made["a"] +>:Waits:+> made["b"];
    made["b"] +>:Waits:+> made["c"];
    made["c"] +>:Waits:+> made["d"];
    made["d"] +>:Waits:+> made["a"];
    made["e"] +>:Waits:+> made["e"];
    assert sorted(loop_problems()) == [
        "loop: a -> b -> c -> d -> a (each waits for the next)",
        "loop: e -> e (each waits for the next)",
    ];
}
