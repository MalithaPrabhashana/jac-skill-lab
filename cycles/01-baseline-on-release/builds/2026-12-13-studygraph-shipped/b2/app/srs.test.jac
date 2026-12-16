test "right answers space out and wrong ones come straight back" {
    first = next_review(0.0, 0.0, 1.0, 1000.0);
    assert first.mastery == 0.5 and first.interval == 1.0 and first.due == 1000.0 + DAY;
    second = next_review(first.mastery, first.interval, 1.0, 0.0);
    assert second.mastery == 0.75 and second.interval == 3.0;
    third = next_review(second.mastery, second.interval, 0.9, 0.0);
    assert third.interval == 6.0;
    missed = next_review(third.mastery, third.interval, 0.2, 50.0);
    assert missed.interval == 0.0 and missed.due == 50.0 and missed.mastery < third.mastery;
    assert next_review(0.5, 6.0, 0.6, 0.0).interval == 1.0;
}

test "scores outside 0 to 1 are held to it" {
    assert next_review(0.0, 0.0, 7.0, 0.0).mastery == 0.5;
    assert next_review(0.5, 1.0, -3.0, 0.0).mastery == 0.25;
}

test "bands" {
    assert band_of(0.0) == Band.WEAK
        and band_of(0.4) == Band.LEARNING
        and band_of(0.75) == Band.STRONG;
}

test "a review is due on its day, in the student's own time" {
    evening = 20.0 * 3600;
    assert not is_due(evening + DAY, evening, 0);
    assert is_due(evening + DAY, evening + DAY / 2, 0);
    assert day_of(2.0 * 3600, -300) == -1;
}

test "a streak counts back from today, or from yesterday" {
    assert streak_of([5, 4, 3, 1], 5) == 3;
    assert streak_of([4, 3], 5) == 2;
    assert streak_of([3], 5) == 0;
    assert streak_of([], 5) == 0;
}
