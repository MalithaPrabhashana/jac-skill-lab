test "working days skip weekends and holidays, from the first working day on or after the start" {
    cal = Calendar(start=date(2027, 1, 2), holidays={date(2027, 1, 6)});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7);
    assert cal.day(4) == date(2027, 1, 11);
    assert not cal.is_workday(date(2027, 1, 9));
    assert cal.label(cal.day(0)) == "Mon 2027-01-04";
}

test "a finish is the last working day of the span, or the day before for no time" {
    cal = Calendar(start=date(2027, 1, 4));
    assert cal.finish_of(0, 5) == date(2027, 1, 8);
    assert cal.finish_of(5, 5) == date(2027, 1, 8);
    assert cal.finish_of(0, 0) == date(2027, 1, 4);
}
