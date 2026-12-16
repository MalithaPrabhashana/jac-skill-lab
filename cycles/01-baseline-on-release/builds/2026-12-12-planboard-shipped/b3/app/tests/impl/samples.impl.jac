impl house -> Plan {
    plan = new_plan("House", parse_day("2026-01-05"));
    for (name, days) in [("Dig", 3), ("Pour", 2), ("Wire", 1), ("Frame", 5), ("Move", 1)] {
        add_task(plan, name, days);
    }
    add_milestone(plan, "Shell");
    for (name, other, gap) in [
        ("Pour", "Dig", 0),
        ("Wire", "Dig", 0),
        ("Frame", "Pour", 2),
        ("Shell", "Frame", 0),
        ("Shell", "Wire", 0),
        ("Move", "Shell", 0),
        ("Move", "Dig", 0),
    ] {
        wait_for(plan.item(name), plan.item(other), gap, "");
    }
    return plan;
}
