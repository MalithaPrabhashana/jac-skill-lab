test "a right answer moves a concept one step on and a wrong one sends it back" {
    first = after_review(0.0, 0, 1.0);
    assert (first.box, first.days) == (1, 1);
    assert round(first.mastery, 2) == 0.4;
    assert after_review(0.9, 4, 0.2).days == 0;
    assert after_review(0.5, 2, 0.6).box == 2;
    assert after_review(1.0, 6, 1.0).days == 60;
}

test "three right answers in a row make a concept strong" {
    mastery = 0.0;
    for i in range(3) {
        mastery = after_review(mastery, i, 1.0).mastery;
    }
    assert level_of(mastery) == Level.STRONG;
    assert level_of(0.39) == Level.WEAK and level_of(0.4) == Level.LEARNING;
}
