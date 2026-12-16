def dates(planned: Schedule) -> dict[str, tuple[str, str]];

def longest(planned: Schedule) -> list[str];

glob house: list[str] = [
    "Dig 3",
    "Pour 1 < Dig",
    "Frame 5 < Pour+2",
    "Paint 2",
    "Shell milestone < Frame Paint",
    "Inspect approval < Shell",
    "Move 1 < Inspect+1",
];

test "dates follow estimates, gaps and weekends" {
    planned = make_schedule(sketch(house));
    assert dates(planned) == {
        "Paint": ("2026-01-05", "2026-01-06"),
        "Dig": ("2026-01-05", "2026-01-07"),
        "Pour": ("2026-01-08", "2026-01-08"),
        "Frame": ("2026-01-13", "2026-01-19"),
        "Shell": ("2026-01-19", "2026-01-19"),
        "Inspect": ("2026-01-20", "2026-01-20"),
        "Move": ("2026-01-22", "2026-01-22"),
    };
    assert str(planned.finish_day()) == "2026-01-22";
}

test "holidays are skipped, and a start on one moves on" {
    planned = make_schedule(
        sketch(["A 2", "B 1 < A+1"], start="2026-01-03", holidays=["2026-01-05", "2026-01-08"])
    );
    assert dates(planned) == {"A": ("2026-01-06", "2026-01-07"), "B": ("2026-01-12", "2026-01-12")};
}

test "the longest chain has no room, and the rest says how much it has" {
    planned = make_schedule(sketch(house));
    assert longest(planned) == ["Dig", "Pour", "Frame", "Shell", "Inspect", "Move"];
    assert [slot.room for slot in planned.slots if slot.item.name == "Paint"] == [9];
}

test "two chains of one length are both marked" {
    planned = make_schedule(sketch(["A 3", "B 1", "C 1 < B+1", "D 1 < A C"]));
    assert sorted(longest(planned)) == ["A", "B", "C", "D"];
}

test "a gap after a milestone counts from the day it is reached" {
    planned = make_schedule(sketch(["A 1", "M milestone < A+2", "B 1 < M+1"]));
    assert dates(planned)["M"] == ("2026-01-07", "2026-01-07");
    assert dates(planned)["B"] == ("2026-01-09", "2026-01-09");
}

test "a slip inside the room moves nothing, and one past it moves the rest" {
    plan = sketch(house);
    before = make_schedule(plan).finish;
    assert make_schedule(plan, plan.item("Paint"), 9).finish == before;
    late = make_schedule(plan, plan.item("Paint"), 12);
    assert late.finish == before + 3;
    assert longest(late) == ["Paint", "Shell", "Inspect", "Move"];
    assert make_schedule(plan, plan.item("Pour"), 2).finish == before + 2;
    assert make_schedule(plan).finish == before;
}

test "done items are not listed, and what follows keeps its place" {
    plan = sketch(house);
    finish_items(plan, "Dig", "Pour");
    planned = make_schedule(plan);
    assert "Dig" not in dates(planned);
    assert dates(planned)["Frame"] == ("2026-01-13", "2026-01-19");
    try {
        make_schedule(plan, plan.item("Dig"), 1);
        assert False, "a done item slipped";
    } except PlanError {}
}

test "an item done early is not held back by what it waited for" {
    plan = sketch(["A 5", "B 1 < A", "C 1 < B"]);
    finish_items(plan, "B");
    assert dates(make_schedule(plan))["C"] == ("2026-01-06", "2026-01-06");
}

test "nothing open leaves nothing to schedule" {
    plan = sketch(["A 1"]);
    finish_items(plan, "A");
    assert make_schedule(plan).slots == [];
}

test "a schedule past the last date there is says so" {
    planned = make_schedule(sketch(["A 10"], start="9999-12-28"));
    try {
        planned.finish_day();
        assert False, "there is no such day";
    } except PlanError {}
}
