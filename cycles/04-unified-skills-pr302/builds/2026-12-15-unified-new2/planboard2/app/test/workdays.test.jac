test "working days skip weekends and holidays" {
    cal = calendar_for("2027-01-02", ["2027-01-06", "2027-01-09"]);
    assert str(cal.day(0)) == "2027-01-04", "a Saturday start moves to Monday";
    assert str(cal.day(1)) == "2027-01-05";
    assert str(cal.day(2)) == "2027-01-07", "the Wednesday holiday is skipped";
    assert str(cal.day(4)) == "2027-01-11", "the weekend is skipped";
    assert show_date(cal.day(0)) == "Mon 2027-01-04";
}

test "dates must be written YYYY-MM-DD" {
    for bad in ["2027-02-30", "1/2/2027", "2027-1-2", ""] {
        try {
            parse_date(bad);
            assert False, f"accepted {bad}";
        } except ValueError {}
    }
}
