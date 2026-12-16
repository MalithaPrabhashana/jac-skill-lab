test "working days skip weekends and holidays" {
    cal = Calendar(start=date(2027, 1, 2), holidays={date(2027, 1, 6)});
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(1) == date(2027, 1, 5);
    assert cal.day(2) == date(2027, 1, 7);
    assert cal.day(4) == date(2027, 1, 11);
    assert not cal.is_working(date(2027, 1, 9));
}

test "a start on a working day is day 0" {
    cal = Calendar(start=date(2027, 1, 4));
    assert cal.day(0) == date(2027, 1, 4);
    assert cal.day(5) == date(2027, 1, 11);
}

test "a slot of no length shows the day before it starts" {
    s = Slot(it=Item(name="m"), length=0, start=3, finish=3);
    assert s.shown_start() == 2 and s.shown_finish() == 2;
    t = Slot(it=Item(name="t"), length=2, start=3, finish=5);
    assert t.shown_start() == 3 and t.shown_finish() == 4;
}
