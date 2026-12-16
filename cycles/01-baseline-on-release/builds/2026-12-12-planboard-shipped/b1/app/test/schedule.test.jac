def garage -> Plan {
    plan = Plan(project="Garage", start=date(2026, 1, 5), holidays={date(2026, 1, 7)});
    for (name, estimate) in [("Dig", 3), ("Pour", 2), ("Wire", 1), ("Paint", 2)] {
        plan.add_task(name, estimate);
    }
    plan.add_approval("Inspect", plan.add_person("Ann"));
    plan.add_milestone("Shell");
    for (item, other, gap) in [
        ("Pour", "Dig", 0),
        ("Inspect", "Pour", 2),
        ("Shell", "Inspect", 0),
        ("Wire", "Dig", 0),
        ("Shell", "Wire", 0),
        ("Paint", "Shell", 0),
    ] {
        plan.item(item) +>:Waits(gap=gap):+> plan.item(other);
    }
    return plan;
}

def dates(planned: Schedule) -> dict[str, str] {
    return {d.item.name: f"{d.start.day}-{d.finish.day}" for d in planned.items};
}

test "dates follow estimates, gaps, weekends and holidays" {
    planned = schedule(garage());
    assert dates(planned) == {
        "Dig": "5-8",
        "Wire": "9-9",
        "Pour": "9-12",
        "Inspect": "15-15",
        "Shell": "15-15",
        "Paint": "16-19",
    };
    assert planned.finish == date(2026, 1, 19);
}

test "the longest chain has no room and the rest says how much it has" {
    assert {d.item.name: d.room for d in schedule(garage()).items} == {
        "Dig": 0,
        "Wire": 4,
        "Pour": 0,
        "Inspect": 0,
        "Shell": 0,
        "Paint": 0,
    };
}

test "a delay moves the finish by what the room does not take up" {
    plan = garage();
    before = schedule(plan).length;
    for (name, extra, moved) in [
        ("Wire", 4, 0),
        ("Wire", 5, 1),
        ("Dig", 2, 2),
        ("Inspect", 1, 1),
        ("Shell", 3, 3),
    ] {
        assert schedule(plan, plan.item(name), extra).length - before == moved, name;
    }
    assert schedule(plan).length == before;
}

test "finished work keeps its days and its gap, and is not listed" {
    plan = garage();
    plan.item("Dig").mark_done();
    plan.item("Pour").mark_done();
    planned = schedule(plan);
    assert "Dig" not in dates(planned) and dates(planned)["Inspect"] == "15-15";
    assert planned.finish == date(2026, 1, 19);
}

test "work finished out of order does not wait for what is open" {
    plan = garage();
    plan.item("Inspect").mark_done();
    plan.item("Wire").mark_done();
    plan.settle();
    assert dates(schedule(plan))["Paint"] == "6-8";
}

test "a plan with nothing open has an empty schedule" {
    assert schedule(Plan(project="p", start=date(2026, 1, 5))).items == [];
}

test "a plan with a loop has no schedule, and the loop is named" {
    plan = garage();
    plan.item("Dig") +>:Waits:+> plan.item("Pour");
    try {
        schedule(plan);
        assert False, "no error";
    } except PlanError as e {
        assert "Dig waits for Pour waits for Dig" in str(e);
    }
}

test "a schedule past the last year is refused" {
    plan = garage();
    for extra in [999999999, 9223372036854775807] {
        try {
            schedule(plan, plan.item("Dig"), extra);
            assert False, "no error";
        } except PlanError as e {
            assert "9999" in str(e);
        }
    }
}
