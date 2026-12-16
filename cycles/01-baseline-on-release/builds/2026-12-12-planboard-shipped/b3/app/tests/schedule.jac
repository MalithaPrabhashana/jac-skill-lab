def dates(planned: Schedule) -> dict[str, tuple[str, str]];

def longest(planned: Schedule) -> list[str];

test "items follow each other over weekends and gaps" {
    planned = schedule(house());
    assert dates(planned) == {
        "Dig": ("2026-01-05", "2026-01-07"),
        "Pour": ("2026-01-08", "2026-01-09"),
        "Wire": ("2026-01-08", "2026-01-08"),
        "Frame": ("2026-01-14", "2026-01-20"),
        "Shell": ("2026-01-20", "2026-01-20"),
        "Move": ("2026-01-21", "2026-01-21"),
    };
    assert str(planned.finish_day()) == "2026-01-21";
}

test "holidays and a start on a weekend are not worked" {
    plan = house();
    plan.start = parse_day("2026-01-03");
    add_holiday(plan, parse_day("2026-01-05"));
    add_holiday(plan, parse_day("2026-01-08"));
    found = dates(schedule(plan));
    assert found["Dig"] == ("2026-01-06", "2026-01-09");
    assert found["Pour"] == ("2026-01-12", "2026-01-13");
}

test "the longest chain has no room to slip, and the rest has some" {
    planned = schedule(house());
    assert longest(planned) == ["Dig", "Pour", "Frame", "Shell", "Move"];
    assert {s.item.name: s.slack for s in planned.slots}["Wire"] == 8;
}

test "two chains of one length are both marked" {
    plan = house();
    add_task(plan, "Other", 13);
    assert "Other" in longest(schedule(plan)) and "Move" in longest(schedule(plan));
}

test "a delay within the room to slip moves nothing, and one day more moves one day" {
    plan = house();
    wire = plan.item("Wire");
    assert schedule(plan, wire, 8).finish == schedule(plan).finish;
    assert schedule(plan, wire, 9).finish == schedule(plan).finish + 1;
    assert schedule(plan, plan.item("Dig"), 4).finish == schedule(plan).finish + 4;
}

test "what is done takes no time and leaves the schedule" {
    plan = house();
    finish(plan.item("Dig"));
    planned = schedule(plan);
    assert "Dig" not in dates(planned);
    assert dates(planned)["Pour"] == ("2026-01-05", "2026-01-06");
}

test "a gap into and out of a milestone is kept" {
    plan = house();
    gate = add_milestone(plan, "Gate");
    late = add_task(plan, "Late", 1);
    wait_for(gate, plan.item("Dig"), 1, "");
    wait_for(late, gate, 1, "");
    found = dates(schedule(plan));
    assert found["Gate"] == ("2026-01-08", "2026-01-08");
    assert found["Late"] == ("2026-01-12", "2026-01-12");
}

test "a schedule past the calendar is refused" {
    plan = house();
    for name in ["Long", "Longer"] {
        add_task(plan, name, 9000000000000000000);
    }
    for chained in [False, True] {
        if chained {
            wait_for(plan.item("Longer"), plan.item("Long"), 0, "");
        }
        try {
            schedule(plan).finish_day();
            assert False, "no error";
        } except PlanError as e {
            assert "9999" in str(e);
        }
    }
}
