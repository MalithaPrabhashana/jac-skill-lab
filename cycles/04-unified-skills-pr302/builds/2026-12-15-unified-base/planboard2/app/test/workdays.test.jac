test "working days skip weekends" {
    cal = calendar_of("2027-01-01", []);
    assert [shown(cal.day(n)) for n in range(4)] == [
        "Fri 2027-01-01",
        "Mon 2027-01-04",
        "Tue 2027-01-05",
        "Wed 2027-01-06",
    ];
}

test "a start on a weekend begins on the next working day" {
    cal = calendar_of("2027-01-02", []);
    assert shown(cal.day(0)) == "Mon 2027-01-04";
}

test "holidays are not working days" {
    cal = calendar_of("2027-01-04", ["2027-01-05", "2027-01-08"]);
    assert [shown(cal.day(n)) for n in range(4)] == [
        "Mon 2027-01-04",
        "Wed 2027-01-06",
        "Thu 2027-01-07",
        "Mon 2027-01-11",
    ];
    assert not cal.works_on(date(2027, 1, 9));
    assert not cal.works_on(date(2027, 1, 5));
    assert cal.works_on(date(2027, 1, 6));
}

test "a holiday on the start day moves the start" {
    cal = calendar_of("2027-01-04", ["2027-01-04"]);
    assert shown(cal.day(0)) == "Tue 2027-01-05";
}

test "far days are counted too" {
    cal = calendar_of("2027-01-04", []);
    assert shown(cal.day(260)) == "Mon 2028-01-03";
}
