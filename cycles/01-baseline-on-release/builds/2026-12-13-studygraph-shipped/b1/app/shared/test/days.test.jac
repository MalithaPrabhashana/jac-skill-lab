test "a streak runs back from today, or from yesterday while today is still open" {
    assert streak([8, 9, 10], 10) == 3;
    assert streak([8, 9, 9], 10) == 2;
    assert streak([7, 8], 10) == 0;
    assert streak([6, 7, 9, 10], 10) == 2;
    assert streak([], 10) == 0;
}

test "a day starts at the student's own midnight" {
    noon = 100 * 86400.0 + 43200;
    late = 100 * 86400.0 + 23 * 3600;
    assert day_number(noon, 0) == 100;
    assert day_number(late, -330) == 101;
    assert day_number(100 * 86400.0 + 3600, 480) == 99;
}
