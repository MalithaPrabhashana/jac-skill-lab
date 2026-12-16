test "streaks count consecutive days up to today or yesterday" {
    days = ["2026-12-10", "2026-12-12", "2026-12-13", "2026-12-14", "2026-12-14"];
    assert streaks(days, "2026-12-14", "2026-12-13") == [3, 3];
    assert streaks(days, "2026-12-15", "2026-12-14") == [3, 3];
    assert streaks(days, "2026-12-17", "2026-12-16") == [0, 3];
    assert streaks([], "2026-12-17", "2026-12-16") == [0, 0];
}
