test "a first perfect answer makes the concept learning, due tomorrow" {
    r = next_review(0.0, 0, 0, 0, 1.0, "2026-12-14");
    assert r.mastery == 0.7;
    assert r.streak == 1;
    assert r.due == "2026-12-15";
}

test "a second good answer waits three days and becomes strong" {
    r = next_review(0.7, 1, 1, 1, 1.0, "2026-12-15");
    assert r.interval == 3;
    assert r.due == "2026-12-18";
    assert r.mastery >= 0.75;
}

test "a wrong answer resets the streak and brings the concept back tomorrow" {
    r = next_review(0.9, 5, 4, 20, 0.2, "2026-12-14");
    assert r.streak == 0;
    assert r.interval == 1;
    assert r.mastery < 0.9;
}

test "intervals grow and are capped at sixty days" {
    r = next_review(0.95, 8, 6, 50, 1.0, "2026-12-14");
    assert r.interval == 60;
}

test "due concepts come first, weakest first, then the soonest due" {
    items = [
        SrsItem(mastery=0.9, reviews=3, due="2027-01-10"),
        SrsItem(mastery=0.5, reviews=2, due="2026-12-01"),
        SrsItem(mastery=0.0, reviews=0, due=""),
        SrsItem(mastery=0.3, reviews=1, due="2026-12-20"),
    ];
    assert pick_order(items, "2026-12-14", 2) == [2, 1];
    assert pick_order(items, "2026-12-14", 10) == [2, 1, 3, 0];
}
