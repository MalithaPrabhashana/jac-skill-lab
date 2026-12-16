test "working days skip weekends" {
    cal = make_calendar("2026-01-08", []);
    got = [str(cal.day(i)) for i in range(5)];
    assert got == [
        "2026-01-08",
        "2026-01-09",
        "2026-01-12",
        "2026-01-13",
        "2026-01-14",
    ], f"got {got}";
}

test "a start on a weekend begins on the Monday" {
    cal = make_calendar("2026-01-10", []);
    assert str(cal.day(0)) == "2026-01-12";
}

test "holidays are not working days" {
    cal = make_calendar("2026-01-05", ["2026-01-06", "2026-01-10", "2026-01-12"]);
    got = [str(cal.day(i)) for i in range(5)];
    assert got == [
        "2026-01-05",
        "2026-01-07",
        "2026-01-08",
        "2026-01-09",
        "2026-01-13",
    ], f"got {got}";
}

test "a holiday on the start day moves day 0" {
    cal = make_calendar("2026-01-05", ["2026-01-05"]);
    assert str(cal.day(0)) == "2026-01-06";
    assert show_date(cal.day(0)) == "Tue 2026-01-06";
}
