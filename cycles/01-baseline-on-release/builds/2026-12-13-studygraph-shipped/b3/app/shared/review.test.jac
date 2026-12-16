test "bands split weak, learning and strong" {
    assert [band(m) for m in [0.0, 0.39, 0.4, 0.74, 0.75, 1.0]] == [
        Band.WEAK,
        Band.WEAK,
        Band.LEARNING,
        Band.LEARNING,
        Band.STRONG,
        Band.STRONG,
    ];
}

test "right answers space out and raise mastery" {
    s = Schedule();
    gaps: list[float] = [];
    for i in range(4) {
        s = reviewed(s, 1.0, 1000.0);
        gaps.append(s.interval);
    }
    assert gaps == [1.0, 3.0, 7.5, 18.75], str(gaps);
    assert band(s.mastery) == Band.STRONG;
    assert s.due == 1000.0 + 18.75 * DAY;
}

test "a miss comes back tomorrow and starts the run again" {
    s = reviewed(Schedule(mastery=0.9, run=4, interval=20.0), 0.2, 0.0);
    assert s.run == 0 and s.due == DAY and s.mastery < 0.75;
}

test "the interval and the score are bounded" {
    s = reviewed(Schedule(mastery=1.0, run=9, interval=100.0), 7.0, 0.0);
    assert s.interval == LONGEST and s.mastery <= 1.0;
}

test "a streak holds until a whole day is missed" {
    assert streak({10, 9, 8, 5}, 10) == 3;
    assert streak({9, 8}, 10) == 2;
    assert streak({8}, 10) == 0;
    assert streak(set(), 10) == 0;
}

test "days turn at the student's midnight" {
    assert day_of(DAY - 60, 0) == 0 and day_of(DAY - 60, 60) == 1;
}
