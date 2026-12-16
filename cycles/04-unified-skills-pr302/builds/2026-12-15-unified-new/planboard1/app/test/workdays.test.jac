import from datetime { date }

test "working days skip weekends" {
    cal = calendar_from("2027-01-01", []);
    assert cal.day(0) == date(2027, 1, 1);
    assert cal.day(1) == date(2027, 1, 4);
    assert cal.day(5) == date(2027, 1, 8);
    assert cal.day(6) == date(2027, 1, 11);
}

test "a start on a weekend begins on the Monday" {
    cal = calendar_from("2027-01-02", []);
    assert cal.day(0) == date(2027, 1, 4);
}

test "holidays are not working days, and a weekend holiday changes nothing" {
    cal = calendar_from("2027-01-04", ["2027-01-05", "2027-01-09"]);
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 6);
    assert cal.day(4) == date(2027, 1, 11);
}

test "days are shown with their weekday" {
    assert show_day(date(2027, 1, 4)) == "2027-01-04 Mon";
}
