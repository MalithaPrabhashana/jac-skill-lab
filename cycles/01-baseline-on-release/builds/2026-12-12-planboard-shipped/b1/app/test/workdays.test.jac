test "weekends and holidays are skipped" {
    calendar = Calendar(start=date(2026, 1, 8), holidays={date(2026, 1, 12)});
    assert [calendar.day(n).day for n in range(4)] == [8, 9, 13, 14];
}

test "a start nobody works on moves to the next working day" {
    assert Calendar(start=date(2026, 1, 3), holidays={date(2026, 1, 5)}).day(0) == date(2026, 1, 6);
}
