test "the random source gives numbers from zero up to one" {
    rng = Rng();
    for i = 0 while i < 1000 with i += 1 {
        u = rng.unit();
        assert u >= 0.0 and u < 1.0;
    }
}

test "the same seed gives the same numbers" {
    a = Rng(state=7);
    b = Rng(state=7);
    assert a.span(0.0, 100.0) == b.span(0.0, 100.0);
}

test "each tide asks for more growth than the last" {
    for level = 1 while level < TIDE_COUNT with level += 1 {
        assert goal_size(level + 1) > goal_size(level);
    }
}

test "food falls faster and more jellyfish swim in each tide" {
    for level = 1 while level < TIDE_COUNT with level += 1 {
        assert food_speed(level + 1) > food_speed(level);
        assert jelly_count(level + 1) > jelly_count(level);
    }
}
