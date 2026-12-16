test "an empty garden says how to start" {
    assert "add-bed" in show_beds([]);
    assert show_water([]) == "nothing needs water today";
    assert show_harvest([]) == "nothing is ready to harvest";
    assert show_affected("basil", []) == "removing basil affects nothing else";
}

test "beds list their plantings under them" {
    beds = [
        BedView(
            name="bed 1",
            room=4,
            used=2,
            plantings=[
                PlantingView(
                    bed="bed 1", plant="tomato", count=2, planted="2026-05-01", watered="2026-05-03"
                ),
            ],
        ),
    ];
    assert show_beds(beds)
        == "bed 1: 2 of 4 planted\n  2 tomato, planted 2026-05-01, watered 2026-05-03";
}

test "watering says how late, in days" {
    due = [
        WaterDue(
            bed="b",
            plant="basil",
            count=1,
            last_watered="2026-05-01",
            due="2026-05-03",
            days_late=0,
        ),
        WaterDue(
            bed="b",
            plant="onion",
            count=1,
            last_watered="2026-05-01",
            due="2026-05-05",
            days_late=1,
        ),
        WaterDue(
            bed="b", plant="kale", count=2, last_watered="2026-05-01", due="2026-05-04", days_late=2
        ),
    ];
    lines = show_water(due).split("\n");
    assert lines[0].endswith("due today");
    assert lines[1].endswith(", 1 day late");
    assert lines[2].endswith(", 2 days late");
}
