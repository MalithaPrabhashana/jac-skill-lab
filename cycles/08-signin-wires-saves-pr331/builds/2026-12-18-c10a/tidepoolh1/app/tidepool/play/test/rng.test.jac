test "the same seed plays the same numbers" {
    a = Rng(seed=7);
    b = Rng(seed=7);
    for i in range(20) {
        assert a.unit() == b.unit();
    }
}

test "numbers stay between zero and one" {
    r = Rng();
    for i in range(500) {
        v = r.unit();
        assert 0.0 <= v < 1.0;
    }
}

test "between keeps to its range" {
    r = Rng();
    for i in range(200) {
        v = r.between(10.0, 20.0);
        assert 10.0 <= v <= 20.0;
    }
}
